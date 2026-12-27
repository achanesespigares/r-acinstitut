---
title: "tidyr: the shape of a table"
subtitle: The same data, long or wide
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

There are two ways to write down the grades of a class. In a list, with one line per student and term: “Marta, 1st, 7”, “Marta, 2nd, 8.5”… Or in a grid, with one row per student and one column per term. The numbers are exactly the same. The list is convenient for adding grades and for calculating; the grid, for reading at a glance. Going from one shape to the other means copying numbers carefully.

## The question

At the end of the previous chapter, the table `summary_table` had one row for each combination of species and sex: six rows. For a report, the natural thing is one row per species, with one column for the females and another for the males. And the other way around: a lot of data comes with one column per year, when analyzing it calls for a single `year` column. How do you change the shape of a table without touching its data?

## The idea

A table can be in **long** format (more rows, few columns) or **wide** format (fewer rows, more columns) without a single piece of data changing. The **tidyr** package has two functions for going from one shape to the other:

- `pivot_wider()` **widens**: the values of a column become the names of new columns;
- `pivot_longer()` **lengthens**: several columns are gathered into two, one with the old names and another with the values.

To analyze with dplyr and draw with ggplot2, the right shape is that of **tidy data**, which follows three rules:

:::{important} The three rules of tidy data
1. Each **variable** has its own column.
2. Each **observation** has its own row.
3. Each **value** has its own cell.

A table with columns `2007`, `2008` and `2009` breaks the first rule: the year is a variable, and it is spread over the names of three columns.
:::

## Building it

### 1 · From long to wide: `pivot_wider()`

This is the key program of the chapter. It repeats the pipe from the previous chapter and adds two stages to it: widening the table and calculating the difference between males and females.

:::{tip} Predict
After `pivot_wider()`, how many rows and how many columns will the table have? What will the new columns be called?
:::

```{code-cell} r
library(dplyr)
library(tidyr)
penguins <- read.csv("data/penguins.csv")
wide <- penguins |>
  filter(!is.na(sex)) |>
  group_by(species, sex) |>
  summarise(average = mean(body_mass_g), .groups = "drop") |>
  pivot_wider(names_from = sex, values_from = average) |>
  mutate(difference = male - female)
wide
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"From long to wide","etiqueta":"pivot_wider","idea":"Look at the table before and after pivot_wider(): it goes from 6 rows and 3 columns to 3 rows and 3 columns. The values of sex (female, male) become the names of columns, and the means are placed below them."},"archivo":"datos/trazas/14-tidyr-1.json"}
```

The `summarise()` stage returns the long table: 6 rows, one per species and sex, with the columns `species`, `sex` and `average`. `pivot_wider()` widens it with two arguments:

- `names_from = sex`: the values of `sex`, `female` and `male`, become the **names** of new columns;
- `values_from = average`: the values of `average` end up in those columns.

That leaves **3 rows and 3 columns**: `species`, `female` and `male`. Now comparing is a subtraction between two columns, and `mutate()` calculates the difference: on average, the males weigh 674.7 grams more in Adelies, 411.8 in chinstraps and 805.1 in gentoos. In the long table, that subtraction would have taken quite a bit more work.

### 2 · From wide to long: `pivot_longer()`

Now the opposite way. The table `by_year` counts the penguins of each species measured each year, with one column per year, which is how a lot of public data comes.

```{code-cell} r
library(dplyr)
library(tidyr)
penguins <- read.csv("data/penguins.csv")
by_year <- penguins |>
  count(species, year) |>
  pivot_wider(names_from = year, values_from = n)
long <- by_year |>
  pivot_longer(cols = -species, names_to = "year", values_to = "n")
nrow(long)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"From wide to long","etiqueta":"pivot_longer","idea":"by_year has one column per year: the year is hidden in the names of the columns. pivot_longer() takes it out into a column of its own, year, and the counts into another, n. From 3 rows it goes to 9."},"archivo":"datos/trazas/14-tidyr-2.json"}
```

`by_year` has 3 rows and 4 columns: `species`, `2007`, `2008` and `2009`. It is easy to read, but it breaks the first rule. `pivot_longer()` fixes it with three arguments:

- `cols = -species`: the columns that are gathered, in this case all of them except `species`;
- `names_to = "year"`: the name of the new column that receives the old names (`2007`, `2008`, `2009`);
- `values_to = "n"`: the name of the new column that receives the values.

`long` has **9 rows**, one per species and year, and it is now tidy: each variable, species, year and count, in its own column. One detail: the `year` column comes out as text, because it came from the names of columns. With `names_transform = as.integer` inside `pivot_longer()`, it is converted into a number along the way.

The two functions are inverses: `pivot_longer()` undoes what `pivot_wider()` did, and the other way around. No data is lost or made up along the way.

### 3 · Missing data

`NA` values are a matter of shape too: do you remove them, fill them in or replace them with something else? tidyr has a tool for each case:

```{code-cell} r
library(dplyr)
library(tidyr)
penguins <- read.csv("data/penguins.csv")
penguins |> drop_na(sex) |> nrow()
penguins |> mutate(sex = replace_na(sex, "unknown")) |> count(sex)
penguins |> count(island, species) |> pivot_wider(names_from = species, values_from = n, values_fill = 0)
```

- `drop_na(sex)` removes the rows with no recorded sex: 333 are left. Without arguments, `drop_na()` removes the rows with an `NA` in any column.
- `replace_na()` replaces the `NA` values with a value: the 11 penguins with no recorded sex now have `"unknown"`, next to 165 females and 168 males.
- When you widen, the combinations that don't exist come out as `NA`: there are no gentoos on Dream. `values_fill = 0` fills them with 0, which is right for a count: on Dream, **zero** gentoos were counted.

::::{div}
:class: afondo
### 4 · More tools for shaping data

**Joining and separating columns.** `unite()` joins several columns into one, and `separate_wider_delim()` does the opposite, cutting at a separator:

```r
places <- penguins |> unite("place", species, island, sep = "-")   # one column, place: "Adelie-Torgersen"…
places |> separate_wider_delim(place, delim = "-", names = c("species", "island"))   # and back to two
```

Separating is very common with real data, where one column holds two things stuck together: “Barcelona (Spain)”, “2024-Q3”, “García, Marta” (chapter 10).

**Completing the combinations.** `complete()` adds the rows of the combinations that are missing. `penguins |> count(island, species) |> complete(island, species, fill = list(n = 0))` goes from 5 rows to 9, with a 0 for each species that doesn't live on an island. That way, a bar chart shows the gaps too.

**Filling downward.** In spreadsheets made by hand, a value is written once and the rows below it are left empty, as if it were understood. `fill()` copies each value downward until the next one:

```{code-cell} r
library(tidyr)
readings <- data.frame(day = 1:4, temp = c(12, NA, NA, 15))
filled <- readings |> fill(temp)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Filling downward","etiqueta":"in depth · fill","idea":"Days 2 and 3 have no temperature. fill() copies the last known value, the 12, downward until it finds the next one."},"archivo":"datos/trazas/14-tidyr-3.json"}
```

`filled` has the temperature 12 on days 2 and 3. Use it only when the gaps mean “the same as above”: if the data is really missing, filling it in means making it up.
::::

:::{admonition} The same idea in three languages
:class: seealso
Widening the table of means by sex, in R with tidyr, in Python with pandas and in Julia with DataFrames:

```r
long |> pivot_wider(names_from = sex, values_from = average)
```

```python
long.pivot(index="species", columns="sex", values="average")
```

```julia
unstack(long, :species, :sex, :average)
```

And to lengthen, `pivot_longer()` in R, `melt()` in pandas and `stack()` in Julia. All three languages have the same pair of operations, under different names.
:::

## Connections

- **ggplot2**, in the next chapter, needs long data: to color by year, the year has to be one column, not three.
- The pivot tables in spreadsheets do a `pivot_wider()` with a summary inside. Now you know how to make them with code, and repeat them with new data without dragging anything again.
- A lot of public statistics, such as those from INE (Spain's statistics office) or Eurostat (the European Union's), come wide, with one column per year or per territory. `pivot_longer()` is almost always the first thing you do to them.

## What is still missing

The tables already say a lot: the males weigh more, the gentoos are the largest, each species lives on certain islands. But a table of numbers makes you read row by row, and there are questions that averages don't answer: does the mass grow with the length of the flipper? Are there odd penguins, far from the others? Do the three species separate or mix? To see the shape of the data at a glance you have to draw it: [**ggplot2**](15-ggplot2.md).

## Exercises

1. **Long or wide?** A table has the columns `student`, `term1`, `term2` and `term3`. Is it tidy? Which rule does it break?

2. **Widening.** With `penguins |> count(species, sex)`, write the pipe that gives one row per species and one column per sex. How many columns come out?

3. **Lengthening.** With the table `wide` from section 1, write the line that makes it long again, with the columns `species`, `sex` and `average`. Hint: leave out the `difference` column.

4. **The year as a number.** Repeat the `pivot_longer()` from section 2 with `names_transform = as.integer`. What type is the `year` column now?

5. **Sex not recorded.** How many penguins are left with `drop_na(sex)`? And with `drop_na()`, without arguments?

6. **Zeros where there are none.** Widen `penguins |> count(island, species)` with one column per species and zeros where there are no penguins. Which island has all three species?

:::{div}
:class: afondo
7. **Completing.** How many rows does `penguins |> count(island, species) |> complete(island, species, fill = list(n = 0))` have? Why?

8. **To fill or not to fill.** A sensor sends no data for two hours. Is it right to use `fill()` to fill that gap? And on a sheet where the date is written only in the first row of each day?
:::

## Answers

1. It isn't tidy. It breaks the first rule: the term is a variable, and it is spread over the names of three columns. If it were tidy, it would have the columns `student`, `term` and `grade`.
2. `penguins |> count(species, sex) |> pivot_wider(names_from = sex, values_from = n)`. Four columns come out: `species`, `female`, `male` and `NA`, the one for the penguins with no recorded sex. With `drop_na(sex)` before `count()`, there would be three.
3. `wide |> select(-difference) |> pivot_longer(cols = c(female, male), names_to = "sex", values_to = "average")`, which gives 6 rows. Without the `select()`, the difference would be repeated in the two rows of each species.
4. `integer`: the text `"2007"` becomes the number 2007.
5. 333 in both cases: the penguins with a missing measurement don't have their sex written down either.
6. `penguins |> count(island, species) |> pivot_wider(names_from = species, values_from = n, values_fill = 0)`. No island has all three: Biscoe has Adelies and gentoos, Dream has Adelies and chinstraps, and Torgersen only Adelies.

:::{div}
:class: afondo
7. 9 rows: 3 islands by 3 species. `complete()` adds the 4 combinations that weren't there, with `n` equal to 0.
8. For the sensor, no: the two hours are data that is really missing, and filling them in would be making up the temperature. For the sheet with the dates, yes: the gap means “the same date as above”.
:::
