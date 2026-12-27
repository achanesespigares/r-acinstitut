---
title: "Project 1 · Males and females"
subtitle: An analysis from start to finish, from the raw data to the report
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Since chapter 12 we have been working with `penguins.csv`, a clean, tidy table: short column names, one row for each penguin, the sex written as “male” or “female”. But the data wasn't born like that. Kristen Gorman and her team measured it between 2007 and 2009 at Palmer Station, in Antarctica, and published it in a huge sheet with seventeen columns, names such as `Culmen Length (mm)` and empty cells. Someone had to clean it. In this project we do it ourselves, and we go on to the end: a question, an answer and a report that writes itself.

## The question

Do the males and the females of each species weigh the same? And if they don't, how much more do some weigh than the others, and is it a real difference or the result of chance? To answer, we have to put together almost the whole book: reading data, cleaning it, checking that the cleaning is right, summarizing, drawing, running a statistical test and presenting the result.

## The plan

A real analysis is organized in a **project folder**, with a place for each thing:

```text
penguins/
├─ data/
│  ├─ penguins_raw.csv      the data just as it was published
│  └─ penguins.csv          the clean table (the analysis writes it)
├─ R/
│  ├─ clean.R               clean_penguins()
│  └─ sex_difference.R      sex_difference()
├─ tests/                   the tests for the two functions
├─ report.qmd               the report, with one parameter: the species
└─ analysis.R               everything at once
```

And we move forward in six stages, each with what we learned in one chapter: **look** at the raw data (chapter 12), **clean** it with dplyr (chapter 13), **check** the cleaning with tests (chapter 24), **explore** with summaries and charts (chapters 13 and 15), **answer** with a statistical test (chapter 18) and **present** it in a Quarto report (chapter 25).

:::{important} Raw data is not to be touched
The original file is never edited, either by hand or from R. All the cleaning is written in code, which reads the raw file and writes a new one. That way anyone can repeat the analysis from the beginning, check each decision and, if an error turns up, fix it and generate everything again.
:::

You can download the whole folder: [penguins.zip](https://r.antonychanes.com/en/datos/proyectos/penguins.zip). The programs in this chapter are run from it.

## Building it

### 1 · Looking at the raw data

Before you change anything, you have to know what there is. The file has column names with spaces and parentheses; `check.names = FALSE` tells `read.csv()` to leave them just as they are, instead of turning them into `Culmen.Length..mm.`.

:::{tip} Predict
The column `Sex` has 344 cells: 165 say `FEMALE` and 168, `MALE`. What is in the other 11? And how do you think they show up in `table()`?
:::

```{code-cell} r
raw_data <- read.csv("data/penguins_raw.csv", check.names = FALSE)
dim(raw_data)
raw_data$Species[c(1, 153, 277)]
table(raw_data$Sex)
raw_data$`Date Egg`[1:3]
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Look before you touch","etiqueta":"raw data","idea":"344 penguins and 17 columns. The species come with their name in English and in Latin, the sex in capital letters and the full date of the first egg. And 11 cells in the Sex column are empty: read.csv() reads them as empty strings, \"\", not as NA."},"archivo":"datos/trazas/28-penguin-project-1.json"}
```

Four things that will have to be fixed:

- **The column names**, with spaces and with units in parentheses. In the code you have to write them between backticks: `` raw_data$`Date Egg` ``.
- **The species**, with their long name: “Adelie Penguin (Pygoscelis adeliae)”. We want “Adelie”, “Chinstrap” and “Gentoo”.
- **The sex**, in capital letters and with 11 empty cells. `table()` counts them in a column with no name: `read.csv()` reads an empty cell in a text column as `""`, an empty string, not as `NA`. It is a detail that is better discovered now than halfway through the analysis.
- **The date** of the first egg, when all we are interested in is the year.

There are also columns that we aren't going to use: the ID of each penguin, the isotopes in the blood, the field comments. They stay in the raw file, in case another analysis needs them.

### 2 · Cleaning

The cleaning is a pipeline with three steps: change the column names with `rename()`, create the new columns with `mutate()` and keep the ones we are interested in, in order, with `select()`.

```{code-cell} r
library(dplyr)
raw_data <- read.csv("data/penguins_raw.csv", check.names = FALSE)
penguins <- raw_data |>
  rename(island = Island, bill_length_mm = `Culmen Length (mm)`,
         bill_depth_mm = `Culmen Depth (mm)`, flipper_length_mm = `Flipper Length (mm)`,
         body_mass_g = `Body Mass (g)`) |>
  mutate(species = case_when(startsWith(Species, "Adelie") ~ "Adelie",
                             startsWith(Species, "Chinstrap") ~ "Chinstrap",
                             startsWith(Species, "Gentoo") ~ "Gentoo"),
         sex = case_when(Sex == "MALE" ~ "male", Sex == "FEMALE" ~ "female"),
         year = as.integer(substr(`Date Egg`, 1, 4))) |>
  select(species, island, bill_length_mm, bill_depth_mm, flipper_length_mm,
         body_mass_g, sex, year)
all.equal(penguins, read.csv("data/penguins.csv"))
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"From 17 columns to 8","etiqueta":"cleaning","idea":"The raw table goes into the pipeline and comes out clean: rename() changes five names, mutate() creates species, sex and year, and select() keeps eight columns. At the end, all.equal() compares it with the book's table: they are the same."},"archivo":"datos/trazas/28-penguin-project-2.json"}
```

- `case_when()` works case by case: if the name of the species starts with “Adelie”, “Adelie”; if it starts with “Chinstrap”, “Chinstrap”; if with “Gentoo”, “Gentoo”. For the sex, the same. The empty cells don't match any case, and `case_when()` gives them `NA`: the problem from the previous section fixes itself.
- `substr(`` `Date Egg` ``, 1, 4)` takes the first four characters of the date, the year, and `as.integer()` turns it into a number.
- `all.equal()` compares the result with `penguins.csv`, the table we have been using since chapter 12, and answers `TRUE`. And they aren't just alike: saved with `write.csv()`, our table is identical, byte for byte, to the one in the book. Now we know where it came from.

That pipeline, put inside a function, is `clean_penguins()`, in `R/clean.R`: it receives the raw table and returns the clean one. A function can be tested, and it can be used again if new data arrives one day from another season.

### 3 · Checking the cleaning

The clean table matching the one in the book is an excellent check, but we only have it because someone had already cleaned it before. In a new project there is nothing to compare with: you have to say what the result has to be like. Those are the tests from chapter 24, in `tests/test-clean.R`:

```r
test_that("clean_penguins keeps the rows and renames the categories", {
  raw_data <- read.csv("../data/penguins_raw.csv", check.names = FALSE)
  clean <- clean_penguins(raw_data)
  expect_equal(nrow(clean), nrow(raw_data))
  expect_setequal(unique(clean$species), c("Adelie", "Chinstrap", "Gentoo"))
  expect_setequal(unique(clean$sex), c("male", "female", NA))
  expect_true(all(clean$year %in% 2007:2009))
})
```

Each check watches out for a typical cleaning error: losing rows along the way, leaving a species without its short name (it would come out as `NA`), a strange category turning up in the sex column or an impossible year. `expect_setequal()` compares sets: the order and the repetitions don't matter. The tests live in the folder `tests/`, which is why the paths start with `../`; `testthat::test_dir("tests")` runs them all, and with the ones for `sex_difference()` they give `[ FAIL 0 | WARN 0 | SKIP 0 | PASS 8 ]`.

### 4 · Exploring

With the clean table, the first look: the mean mass of each species and sex, and a chart.

```{code-cell} r
library(dplyr)
library(ggplot2)
penguins <- read.csv("data/penguins.csv")
with_sex <- filter(penguins, !is.na(sex))
with_sex |>
  group_by(species, sex) |>
  summarise(mass = mean(body_mass_g), n = n(), .groups = "drop")
ggplot(with_sex, aes(species, body_mass_g, fill = sex)) +
  geom_boxplot() +
  labs(x = NULL, y = "Mass (g)", fill = "Sex")
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Six means and a chart","etiqueta":"exploring","idea":"The pipeline groups by species and sex and calculates six means. The chart puts, for each species, the box for the females and the one for the males side by side: in all three, the one for the males is higher up."},"archivo":"datos/trazas/28-penguin-project-3.json"}
```

We take out the 11 penguins with no recorded sex, because they can't be used to compare males and females. In all three species, the males weigh more: about 4043 g against 3369 g for the Adelies, 3939 g against 3527 g for the chinstraps and 5485 g against 4680 g for the gentoos. The chart confirms it, and shows something else: the boxes for males and females don't overlap, only the whiskers do.

### 5 · Answering

The means say that there is a difference in these penguins. The statistical question is whether that difference could be due to chance, to which penguins happened to be measured. The t-test from chapter 18 answers it. We write it as a function, `sex_difference()`, to use it with each species:

```{code-cell} r
sex_difference <- function(data, sp) {
  d <- data[data$species == sp & !is.na(data$sex) & !is.na(data$body_mass_g), ]
  if (nrow(d) == 0) stop("there are no penguins of the species ", sp)
  means <- tapply(d$body_mass_g, d$sex, mean)
  test <- t.test(body_mass_g ~ sex, data = d)
  list(species = sp,
       males = unname(means["male"]),
       females = unname(means["female"]),
       difference = unname(means["male"] - means["female"]),
       p = test$p.value)
}
penguins <- read.csv("data/penguins.csv")
adelie <- sex_difference(penguins, "Adelie")
adelie$difference
adelie$p < 0.001
sex_difference(penguins, "Emperor")
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"One function for each species","etiqueta":"t-test","idea":"sex_difference() filters the species, calculates the two means with tapply(), runs the t-test and returns it all in a list. With “Emperor” it doesn't find any penguins and stops with a clear error, as in chapter 24."},"archivo":"datos/trazas/28-penguin-project-4.json"}
```

- The function returns a **named list**: the two means, the difference and the p-value. That way the report can use each piece of data separately.
- For the Adelies, the difference is 674.7 g, and the p-value is less than 0.001: with the variability there is, a difference like that would be extremely rare if males and females weighed the same on average. For the chinstraps, 411.8 g, with a p-value of 0.000002; for the gentoos, 805.1 g, and an even smaller p-value.
- With a species that isn't in the data, the function stops with a clear message, instead of returning empty means. That is the other test in `tests/test-difference.R`.

The answer to the question: **yes, males weigh more than females in all three species**, between about 400 and 800 g, and the difference isn't explained by chance.

### 6 · Presenting it

The last step is a Quarto report with one parameter, the species, like the one in chapter 25. It uses the two pieces of the project: it reads the clean table and calls `sex_difference()`, which it brings in from `R/` with `source()`.

```{literalinclude} ../datos/proyectos/penguins/report.qmd
:language: markdown
```

```{anywidget} ../widgets/informe.mjs
{"config":{"titulo":"A report for each species","etiqueta":"report","idea":"The report is run from the project folder: it loads the function with source(), reads the clean table and writes the figures for the species in the parameter. Change the species with the buttons.","qmd":"datos/proyectos/penguins/report.qmd","carpeta":"datos/proyectos/penguins","parametros":{"species":["Adelie","Chinstrap","Gentoo"]}},"archivo":"datos/informes/28-penguin-project-1.json"}
```

And `analysis.R` chains it all together: it cleans the data and writes the clean table, runs the tests and generates the three reports, one for each species, with the loop from chapter 25. A single command, `source("analysis.R")`, repeats the whole project from the raw data.

::::{div}
:class: afondo
### 7 · Making sure the project works tomorrow

**The paths.** All the paths in the project are relative to its folder: `data/penguins.csv`, not `C:/Users/ana/Desktop/…`. That way it works on any computer. In RStudio, a **project** (an `.Rproj` file in the folder) opens R directly in it. The here package helps when there are subfolders: `here::here("data", "penguins.csv")` builds the path from the root of the project, wherever the code is run from.

**The versions of the packages.** Two years from now, dplyr will have changed, and perhaps something in the analysis will no longer work the same way. The renv package stores the exact versions of the packages the project uses in a file, `renv.lock`: `renv::init()` creates it, `renv::snapshot()` updates it and, on another computer, `renv::restore()` installs exactly those versions. And `sessionInfo()` writes the version of R and of each loaded package: it is a good idea to put it at the end of the report.

**The history.** With Git, every change to the project is saved, with who made it and why, and you can go back. If you also upload it to GitHub, the whole project can be shared and reviewed.

**When the analysis grows.** If the cleaning takes a long time, or there are many reports, the targets package runs only the parts that have changed since the last time, as Shiny does with its reactive graph (chapter 27), but with the steps of an analysis.

**What we leave out.** The raw data has columns that we haven't used: the nitrogen and carbon isotopes in the blood, which say what each penguin ate, or whether the nest ended up with two eggs. There are questions there for other projects.
::::

:::{admonition} The same idea in three languages
:class: seealso
The cleaning, on a small scale (species, island, mass and sex), in R with dplyr and in Python with pandas:

```r
raw_data |>
  rename(island = Island, body_mass_g = `Body Mass (g)`) |>
  mutate(species = word(Species, 1),
         sex = case_when(Sex == "MALE" ~ "male", Sex == "FEMALE" ~ "female"))
```

```python
(raw_data
  .rename(columns={"Island": "island", "Body Mass (g)": "body_mass_g"})
  .assign(species=lambda d: d["Species"].str.split().str[0],
          sex=lambda d: d["Sex"].map({"MALE": "male", "FEMALE": "female"})))
```

In R, `word(Species, 1)` (from the stringr package) takes the first word; pandas needs two steps, splitting the text and keeping the first piece. `case_when()` changes the sex, like `map()` with a dictionary. Both versions chain steps together: `|>` in R, methods with a dot in pandas. In Julia, the DataFramesMeta package gives a syntax similar to dplyr, with `@rename`, `@transform` and `@chain`. The structure of the project (data, code, tests, report) is the same in all three languages.
:::

## Connections

- **Reading** (chapter 12): `read.csv()` with `check.names = FALSE`, and the detail of the empty cells that arrive as `""`.
- **Cleaning** (chapters 10 and 13): `rename()`, `mutate()`, `case_when()`, `select()` and `substr()`, chained together in a pipeline.
- **Functions and tests** (chapters 5 and 24): `clean_penguins()` and `sex_difference()`, with their tests and with a clear error if they are used the wrong way.
- **Exploring and answering** (chapters 13, 15 and 18): `group_by()` and `summarise()`, a box plot and a t-test.
- **Presenting it** (chapter 25): a report with parameters that is generated for each species.

## What is still missing

This project answers a question and presents the answer. The result is a report: something you read. But often what you have to hand over isn't an answer, but a **tool** for others to use: the teacher in chapters 25 and 27 doesn't want a report about her class's grades, she wants each student to be able to calculate their own. How do you build a tool like that, from start to finish, with everything we know? That is the [second project](29-classroom-project.md).

## Exercises

1. **Another empty cell.** The column `Body Mass (g)` has empty cells too. Why do those arrive as `NA` and not as `""`? Hint: what type is that column?

2. **Another column.** Add a column `full_nest` to the cleaning, with `TRUE` if `Clutch Completion` is `"Yes"` and `FALSE` if it is `"No"`. Write the line for `mutate()`.

3. **One more test.** Write a check for `test-clean.R` that makes sure that no body mass is negative or greater than 7000 g, without failing because of the `NA`s.

4. **The island.** Change the question: do the Adelies on the three islands weigh the same? What part of the project would you reuse just as it is and what would you have to change?

5. **Without parameters.** What would you have to change in `report.qmd` if you wanted a single report with the three species, instead of one for each species?

6. **From start to finish.** If the data for the 2010 season arrived tomorrow, in another file with the same format, what would you have to do to have the reports up to date?

:::{div}
:class: afondo
7. **Isotopes.** Clean the columns `Delta 15 N (o/oo)` and `Delta 13 C (o/oo)` too, with the names `delta_15n` and `delta_13c`. How many penguins don't have that data?

8. **Really reproducible.** A classmate downloads the project, runs `source("analysis.R")` and it fails with “there is no package called ‘quarto’”. What would you tell them? What would have prevented the problem?
:::

## Answers

1. Because `Body Mass (g)` is a numeric column: `read.csv()` reads the empty cells of a column of numbers as `NA`. Only in text columns do they stay as `""`.
2. `full_nest = ` `` `Clutch Completion` `` `== "Yes"`, inside `mutate()`. It gives `TRUE` with `"Yes"` and `FALSE` with `"No"`; and add `full_nest` to `select()`.
3. For example, `expect_true(all(clean$body_mass_g > 0 & clean$body_mass_g < 7000, na.rm = TRUE))`. The `na.rm = TRUE` makes `all()` ignore the two penguins with no mass data.
4. The cleaning and its tests can be used just as they are: the data is the same. What changes is the part that answers the question: instead of comparing two sexes with a t-test, you have to compare three islands, with a new function that filters the Adelies and compares the mass by island (for example, with a linear model `lm(body_mass_g ~ island)`, chapter 18). And the report, with the island instead of the sex.
5. Remove the parameter and, instead of one species, go through all three: for example, calculate `sex_difference()` for each species with `lapply()` or `map()` (chapter 20) and show a table with the three rows, and a chart with the three species, like the one in section 4.
6. Add the new file to `data/`, put the two raw files together in `analysis.R` (for example, with `rbind()` before cleaning), check whether the tests still pass (you would have to change the one for the years, `2007:2010`) and run `source("analysis.R")` again. Nothing is done by hand.

:::{div}
:class: afondo
7. In `rename()`: `delta_15n = ` `` `Delta 15 N (o/oo)` ``, `delta_13c = ` `` `Delta 13 C (o/oo)` ``, and the two columns in `select()`. There are 14 penguins with no nitrogen data, and 13 with no carbon data: `sum(is.na(penguins$delta_15n))` and `sum(is.na(penguins$delta_13c))`.
8. To install the package, `install.packages("quarto")`, and the program Quarto, if they don't have it. renv would have prevented it: with an `renv.lock` in the project, `renv::restore()` installs all the packages that are needed, in the right versions; and so would the project's `README.md`, which says what you need to run it.
:::
