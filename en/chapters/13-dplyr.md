---
title: "dplyr: verbs for tables"
subtitle: Filter, select, create, sort, group and summarize
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In a professional kitchen, each cook knows how to do one thing: one peels, another chops, another sautés, another plates. None of them makes the whole dish but, working as a chain, each one takes what the previous one hands over and passes their part on to the next. With half a dozen moves done well, you can make any recipe on the menu.

## The question

At the end of the previous chapter, a question was left: what is the mean mass of the penguins of each species, with males and females separate, from highest to lowest? You can answer it with `subset()`, `tapply()` and `order()`, but each question means combining them in a different way. Is there a small vocabulary of operations with tables that fit into a pipe, like the moves in the kitchen?

## The idea

The **dplyr** package brings together the basic moves of working with tables in six **verbs**:

| Verb | What it does | Example |
|---|---|---|
| `filter()` | keeps the rows that meet a condition | `filter(species == "Gentoo")` |
| `select()` | chooses columns | `select(species, sex)` |
| `mutate()` | creates or changes columns | `mutate(mass_kg = body_mass_g / 1000)` |
| `arrange()` | sorts the rows | `arrange(desc(mass_kg))` |
| `summarise()` | summarizes many rows in one | `summarise(average = mean(mass_kg))` |
| `group_by()` | groups the rows, so that what follows is done group by group | `group_by(species)` |

All six follow the same rules. They take a table as their first argument and return another table, so they fit into a pipe. Also, inside them you name the columns without `$`: in `filter(penguins, species == "Gentoo")`, R looks for `species` among the columns of the table.

:::{important} A pipe is a sentence
With dplyr, an analysis reads like a sentence: “take the penguins, keep the ones that have their sex written down, group them by species and sex, summarize the mean mass and sort from highest to lowest”. Each verb is one move, and the pipe `|>` chains them in the same order in which you say them.
:::

## Building it

### 1 · Rows and columns: `filter()` and `select()`

```{code-cell} r
library(dplyr)
penguins <- read.csv("data/penguins.csv")
penguins |>
  filter(species == "Chinstrap") |>
  select(species, island, sex, body_mass_g) |>
  head(3)
```

`filter()` keeps the 68 rows of the chinstrap species, and `select()`, four columns. `head(3)` shows the first three: all from the island of Dream. When dplyr is loaded, R also gives a message (“Attaching package: 'dplyr'”): it tells you that some dplyr functions hide other R functions with the same name, such as `filter()`. That is normal.

`filter()` accepts several conditions separated by commas, and they all have to be met: `filter(species == "Gentoo", body_mass_g > 6000)` gives the two gentoos of more than 6 kilos. `select()` accepts ranges and helpers: `select(species, ends_with("_mm"))` chooses the species and the three columns whose name ends in `_mm`.

### 2 · Creating and sorting: `mutate()` and `arrange()`

```{code-cell} r
library(dplyr)
penguins <- read.csv("data/penguins.csv")
penguins |>
  mutate(mass_kg = body_mass_g / 1000) |>
  arrange(desc(mass_kg)) |>
  select(species, sex, mass_kg) |>
  head(3)
```

`mutate()` creates the column `mass_kg` from another one, like `penguins$mass_kg <- ...` in chapter 9, but inside the pipe. `arrange()` sorts from lowest to highest; with `desc()`, from highest to lowest. The three heaviest penguins are male gentoos: 6.30, 6.05 and 6.00 kilos.

Everything you already know works inside `mutate()`, such as the decisions from chapter 4. `case_when()` is dplyr's nested `ifelse()`, and it is easier to read:

```r
penguins |>
  mutate(size = case_when(
    body_mass_g >= 5000 ~ "large",
    body_mass_g >= 3500 ~ "medium",
    body_mass_g <  3500 ~ "small"
  )) |>
  count(size)
```

Each line says “condition `~` value”, and the first one that is met wins. Out come 67 large penguins, 204 medium ones, 71 small ones and 2 `NA`: the two whose mass isn't written down don't meet any condition.

### 3 · Grouping and summarizing: the question of the chapter

This is the key program of the chapter. It answers the question from the beginning with a single pipe of four verbs.

:::{tip} Predict
How many rows will the final table have? Which species and sex will come first?
:::

```{code-cell} r
library(dplyr)
penguins <- read.csv("data/penguins.csv")
summary_table <- penguins |>
  filter(!is.na(sex)) |>
  group_by(species, sex) |>
  summarise(average = mean(body_mass_g), n = n(), .groups = "drop") |>
  arrange(desc(average))
summary_table
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Mean mass by species and sex","etiqueta":"group_by + summarise","idea":"Follow the table stage by stage: 344 rows, 333 with their sex written down, the same 333 in 6 groups, one row per group and, at the end, sorted. group_by() changes nothing you can see: it changes what the next verb does."},"archivo":"datos/trazas/13-dplyr-1.json"}
```

Stage by stage:

1. `filter(!is.na(sex))` removes the 11 penguins with no recorded sex: 333 are left.
2. `group_by(species, sex)` doesn't change any row. It marks the table as **grouped**: 3 species by 2 sexes make 6 groups. In memory, the label “grouped by species, sex · 6 groups” appears.
3. `summarise()` summarizes **each group** in one row: the mean mass and `n()`, the number of penguins in the group. Out come 6 rows. `.groups = "drop"` removes the grouping at the end.
4. `arrange(desc(average))` sorts from highest to lowest.

The result has **6 rows**. First come the male gentoos, with a mean of 5484.8 grams; then the female gentoos (4679.7), the male Adelies (4043.5), the male chinstraps (3939.0), the female chinstraps (3527.2) and the female Adelies (3368.8). In all three species, the males weigh more than the females.

It is the same “split, calculate, combine” as in chapter 9, but written like a sentence: `group_by()` splits, and `summarise()` calculates and combines.

### 4 · Counting

Counting how many rows there are of each category is so common that it has its own verb, `count()`, which is equivalent to `group_by()` followed by `summarise(n = n())`:

```{code-cell} r
library(dplyr)
penguins <- read.csv("data/penguins.csv")
penguins |> count(species)
penguins |> count(island, species)
```

The first line gives 152 Adelies, 68 chinstraps and 124 gentoos. The second counts the combinations of island and species: the Adelies live on all three islands, but the gentoos appear only on Biscoe and the chinstraps only on Dream. A table with five rows says it better than many words.

::::{div}
:class: afondo
### 5 · Beyond the six verbs

**Joining tables.** Often, the information is spread over two tables that share a column. `left_join()` joins them by that column: to each row of the first one, it adds the columns of the matching row in the second.

```{code-cell} r
library(dplyr)
penguins <- read.csv("data/penguins.csv")
species_names <- data.frame(
  species = c("Adelie", "Chinstrap", "Gentoo"),
  scientific = c("Pygoscelis adeliae", "Pygoscelis antarcticus", "Pygoscelis papua")
)
joined <- penguins |> left_join(species_names, by = "species")
joined |> count(scientific)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Two tables that are joined","etiqueta":"in depth · left_join","idea":"species_names has one row per species. left_join() looks up each penguin's species in that table and adds its scientific name. joined has the same 344 rows and one more column."},"archivo":"datos/trazas/13-dplyr-2.json"}
```

`joined` has the same 344 rows as `penguins` and one more column, `scientific`. The pipe on the last line counts by scientific name: 152, 68 and 124. If a species weren't in the second table, its scientific name would be `NA`. There are other joins (`inner_join()`, `full_join()`…), which differ in what they do with the rows that don't find a match.

**The same operation on many columns.** `across()` applies a function to several columns at once:

```r
penguins |>
  group_by(species) |>
  summarise(across(ends_with("_mm"), \(x) mean(x, na.rm = TRUE)))
```

It gives the mean of the three measurements in millimeters for each species. `\(x) mean(x, na.rm = TRUE)` is a function without a name, written in short form: `\(x)` is the same as `function(x)` (chapter 5).

**Grouping without summarizing.** `group_by()` followed by `mutate()` calculates group by group, but keeps all the rows: `group_by(species) |> mutate(diff = body_mass_g - mean(body_mass_g, na.rm = TRUE))` compares each penguin with the mean of **its own** species. Afterward it's a good idea to use `ungroup()`, so that the verbs that follow work with the whole table again.
::::

:::{admonition} The same idea in three languages
:class: seealso
The mean mass by species and sex, in R with dplyr, in Python with pandas and in Julia with DataFrames:

```r
df |> group_by(species, sex) |> summarise(average = mean(mass))
```

```python
df.groupby(["species", "sex"]).agg(average=("mass", "mean"))
```

```julia
combine(groupby(df, [:species, :sex]), :mass => mean => :average)
```

All three languages split, calculate and combine. dplyr writes it with verbs chained by a pipe; pandas, with methods chained by dots; and Julia, with functions nested one inside another. dplyr's ideas come from SQL, the language of databases, where `filter()` is `WHERE`, `group_by()` is `GROUP BY` and `arrange()` is `ORDER BY`.
:::

## Connections

- **ggplot2**, two chapters ahead, draws from tables such as `summary_table`: each row, one bar.
- With the dbplyr package, the same verbs work on a **database** without downloading it: dplyr translates them into SQL.
- In part IV you will see what is behind `filter(species == "Gentoo")`: how R looks for `species` among the columns instead of among the variables. It is called **non-standard evaluation**.

## What is still missing

The table `summary_table` is in **long** format: one row for each combination of species and sex. For a report, the natural thing would be a **wide** table: one row per species, one column for the males and another for the females. And the other way around: a lot of public data comes wide, with one column per year, when you need it long to analyze it. Changing the shape of a table, without changing its data, is the job of [**tidyr**](14-tidyr.md).

## Exercises

1. **Biscoe.** How many penguins are there on the island of Biscoe? Write it with `filter()` and `nrow()`.

2. **The measurements.** Which columns are left after `select(species, ends_with("_mm"))`?

3. **Centimeters.** Add a column `flipper_length_cm` with the length of the flipper in centimeters.

4. **The heaviest one.** With `arrange()` and `head()`, find the heaviest penguin. What species, island and sex is it?

5. **Islands and species.** What does `penguins |> count(island, species)` give? Which species lives on all three islands?

6. **The bill by island.** Calculate the mean bill length on each island, without letting the `NA` values stop you.

:::{div}
:class: afondo
7. **The join.** After the `left_join()` in section 5, how many rows does `joined` have? And what if the table `species_names` had only the row for Adelie?

8. **All the means.** With `across()`, calculate the mean of the three `_mm` columns for each species. Which species has the longest bill?
:::

## Answers

1. `penguins |> filter(island == "Biscoe") |> nrow()`, which gives `168`.
2. `species`, `bill_length_mm`, `bill_depth_mm` and `flipper_length_mm`.
3. `penguins |> mutate(flipper_length_cm = flipper_length_mm / 10)`. The first penguin goes from 181 mm to 18.1 cm.
4. `penguins |> arrange(desc(body_mass_g)) |> head(1)`: a male gentoo from the island of Biscoe, at 6300 grams.
5. Five rows: Biscoe with 44 Adelies and 124 gentoos, Dream with 56 Adelies and 68 chinstraps, and Torgersen with 52 Adelies. The Adelie species lives on all three islands.
6. `penguins |> group_by(island) |> summarise(average = mean(bill_length_mm, na.rm = TRUE))`: Biscoe 45.26, Dream 44.17 and Torgersen 38.95 millimeters.

:::{div}
:class: afondo
7. 344, the same as `penguins`: `left_join()` keeps all the rows of the first table. If `species_names` had only Adelie, the result would still have 344 rows, but the chinstraps and the gentoos would have `NA` in `scientific`.
8. `penguins |> group_by(species) |> summarise(across(ends_with("_mm"), \(x) mean(x, na.rm = TRUE)))`. The chinstrap species has the longest bill, with a mean of 48.8 millimeters.
:::
