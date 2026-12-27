---
title: "Reading data: from a file to a table"
subtitle: Real data comes in files
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Between 2007 and 2009, the ecologist Kristen Gorman and her team at Palmer Station, in Antarctica, measured 344 penguins of three species on three islands. For each one they wrote down the species, the island, the length and the depth of the bill, the length of the flipper, the body mass, the sex and the year. That data is public, and anyone can download it. Nobody is going to type in 344 rows by hand: they come in a file.

:::{admonition} The data for this chapter
:class: note
We use the file [`penguins.csv`](https://r.antonychanes.com/en/datos/penguins.csv): the penguin data from Palmer Station, as published by the *palmerpenguins* package (Horst, Hill and Gorman). It is in the public domain (CC0 license). Download it and save it in a folder called `data` inside the folder where you work with R. In the book's lab it is already available under that same name.
:::

## The question

So far, we have written all the data inside the program. How do you get a table from a file into an R data frame? And how do you check that it has arrived whole, with each column of the right type?

## The idea

The most common format for sharing tables is **CSV** (*comma-separated values*). A CSV is a plain text file: each line is a row, and within each line the columns are separated by commas. The first line usually has the names of the columns.

`read.csv()` reads a CSV and returns a data frame. But reading is only half the job. The other half is **looking** at what has arrived: how many rows and columns there are, what type each one is and how much data is missing.

:::{important} The path to the file
`read.csv("data/penguins.csv")` looks for the file starting from R's **working directory**: inside it, in the subfolder `data`. `getwd()` tells you what the working directory is. If R can't find the file, it stops with the error “cannot open the connection” and the warning “No such file or directory”.
:::

## Building it

### 1 · From file to table

This is the key program of the chapter. First it looks at the file just as it is, text, and then it reads it as a table.

:::{tip} Predict
The file has 345 lines. How many rows will the data frame have? What type will the `species` column be?
:::

```{code-cell} r
first_lines <- readLines("data/penguins.csv", n = 3)
penguins <- read.csv("data/penguins.csv")
dim(penguins)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"From file to table","etiqueta":"read.csv","idea":"first_lines holds the first three lines of the file, just as they are: text with commas and quotes. read.csv() cuts each line at the commas, uses the first one for the names of the columns and decides the type of each column."},"archivo":"datos/trazas/12-reading-data-1.json"}
```

`readLines()` reads lines of text without interpreting them: `first_lines` is a vector of three strings, with the commas and the quotes from the file. The first line is the names of the columns; the others, the data for each penguin.

`read.csv()` does the real work: it cuts each line at the commas, uses the first one for the names and decides the type of each column by looking at its contents. The result has **344 rows**, one fewer than the lines in the file, because the first line is the header, and **8 columns**. In memory you see only the first rows of the table, with a count of the rest at the end.

`species` arrives as `character`, not as a factor. Since R 4.0, `read.csv()` leaves text as text. If a column is a category, you convert it yourself: `penguins$species <- factor(penguins$species)` (chapter 6).

### 2 · Looking at what has arrived

Before you analyze anything, look at the table. These five functions answer almost every question:

```{code-cell} r
penguins <- read.csv("data/penguins.csv")
str(penguins)
summary(penguins$body_mass_g)
colSums(is.na(penguins))
table(penguins$island)
```

- `str()` gives one line per column, with its type and its first values. The measurements are `num` or `int`, and the species, the island and the sex, `chr`.
- `summary()` summarizes a numeric column. The mass goes from 2700 to 6300 grams, with a mean of 4202, and there are 2 `NA` values.
- `colSums(is.na(penguins))` counts the missing data in each column. `is.na()` gives a table of `TRUE` and `FALSE`, and `colSums()` adds up each column (chapter 8). There are 2 missing values in each measurement and 11 in the sex.
- `table()` counts the categories: 168 penguins on Biscoe, 124 on Dream and 52 on Torgersen.

Almost every real table has missing data. That is why, when you calculate, you have to decide what to do with it: `mean(penguins$body_mass_g)` gives `NA`, and with `na.rm = TRUE` it gives `4201.754`.

### 3 · European-style CSV files

In Spain, and in much of Europe, the comma is the decimal separator. That is why Excel, when it is set to Spanish, saves CSV files with a **semicolon** between columns and a **comma** in the decimals. To read them there is `read.csv2()`, which uses that convention:

```{code-cell} r
grades <- read.csv2(text = "name;grade\nMarta;7,5\nPau;4,25")
str(grades)
mean(grades$grade)
```

Here the CSV is written inside the program itself, with `text =`, so that you can see all of it. `\n` is the line break. `read.csv2()` cuts at the semicolons and understands `7,5` as the number 7.5: the mean is `5.875`. With `read.csv()` and `sep = ";"`, the grade would arrive as text, `"7,5"`, and you couldn't calculate with it.

Other useful options of `read.csv()`:

- `sep` and `dec`: the column separator and the decimal separator, for any other combination;
- `na.strings`: how missing data is marked, if not with `NA` (for example, `na.strings = c("", "-")`);
- `fileEncoding = "latin1"`: for old files whose accents come out wrong (chapter 10).

### 4 · Preparing the data with a pipe

Often, after reading, you have to do several steps in a row: remove the rows with no data, keep some of them, choose columns. Written one inside another, they read backward. The **pipe** `|>` writes them in the order in which they happen: `x |> f(y)` means `f(x, y)`, and what comes out of each step goes in as the first argument of the next one.

```{code-cell} r
penguins <- read.csv("data/penguins.csv")
large <- penguins |>
  subset(!is.na(body_mass_g)) |>
  subset(body_mass_g >= 5500) |>
  subset(select = c(species, island, body_mass_g))
nrow(large)
table(large$species)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A pipe, stage by stage","etiqueta":"|>","idea":"The table goes in on the left and passes through three stages. At each one you see what comes out: first 342 rows are left, then only the penguins of 5500 grams or more, and at the end, three columns."},"archivo":"datos/trazas/12-reading-data-2.json"}
```

You read the pipe from top to bottom, like a recipe: take `penguins`, remove the rows without a mass (342 are left), keep the ones of 5500 grams or more (33 are left) and choose three columns. `subset()` filters rows with a condition and, with `select`, chooses columns. The 33 penguins of 5.5 kilos or more are all gentoos.

Without a pipe, the same thing is written `subset(subset(subset(penguins, !is.na(body_mass_g)), body_mass_g >= 5500), select = c(species, island, body_mass_g))`, and you have to read it from the inside out. In the next chapter, the pipe will be the natural way of working with dplyr.

### 5 · Saving the results

`write.csv()` goes the opposite way: it saves a data frame as a CSV.

```r
write.csv(large, "data/large.csv", row.names = FALSE)
```

With `row.names = FALSE`, the names of the rows, which you almost never need, are not saved. `write.csv2()` saves it in the European style, ready to open in Excel when it is set to Spanish. And to save any R object exactly as it is, with its factors and its types, there is `saveRDS(object, "file.rds")`, which you get back with `readRDS()`.

::::{div}
:class: afondo
### 6 · Reading like a professional

**readr.** The readr package, from the tidyverse, has its own function, `read_csv()`, with an underscore. It is faster with large files, it returns a **tibble** (chapter 9) and it reports the type it has chosen for each column.

```{code-cell} r
library(readr)
penguins <- read_csv("data/penguins.csv", show_col_types = FALSE)
class(penguins)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A tibble","etiqueta":"in depth · readr","idea":"read_csv() gives the same table, but as a tibble: a data frame with some modern habits. Look at the types of the columns: readr reads all the numbers as numeric."},"archivo":"datos/trazas/12-reading-data-3.json"}
```

`class(penguins)` gives `"spec_tbl_df" "tbl_df" "tbl" "data.frame"`: it is a tibble and, underneath, a data frame. Without `show_col_types = FALSE`, `read_csv()` shows the type of each column as it reads. If you set the types with `col_types` and something doesn't fit, such as text in a column of numbers, it leaves an `NA` there and makes a note of it: `problems(penguins)` tells you in which rows.

**The working directory.** Changing folders with `setwd()` inside a program ties it to your computer: on another one, the path doesn't exist. The professional way is to work in an RStudio **project**, which sets the working directory to the project's folder, and to use relative paths, such as `data/penguins.csv`. That way the program works on any computer that has the same folder.

**Other formats.** For Excel there is the readxl package (`read_excel()`), and for huge files, `fread()` from the data.table package or the arrow package, which read millions of rows in seconds. `read.csv()` also reads straight from the internet if you give it a web address instead of a path.
::::

:::{admonition} The same idea in three languages
:class: seealso
| | R | Python (pandas) | Julia (CSV and DataFrames) |
|---|---|---|---|
| Read a CSV | `read.csv("f.csv")` | `pd.read_csv("f.csv")` | `CSV.read("f.csv", DataFrame)` |
| European-style CSV | `read.csv2("f.csv")` | `pd.read_csv("f.csv", sep=";", decimal=",")` | `CSV.read("f.csv", DataFrame; delim=';', decimal=',')` |
| Save | `write.csv(df, "f.csv")` | `df.to_csv("f.csv")` | `CSV.write("f.csv", df)` |

All three read the CSV into a table of columns, each with its type. What changes is the name of the options for the separator and the decimals.
:::

## Connections

- There is a huge amount of public data in CSV. In Spain, for example: the government's open data portal, the statistics offices INE and Idescat (Catalonia's), or Barcelona's Open Data. After this chapter, you can download it and open it in R.
- Counting the `NA` values in each column is the first step of **data cleaning**, which will come back in tidyr.
- The pipe `|>` is the backbone of part III: dplyr, tidyr and ggplot2 are designed to be chained with it.

## What is still missing

The data is now inside R. Next come the questions: what is the mean mass of each species, with males and females separate, from highest to lowest? With what we know, you can answer by mixing `subset()`, `tapply()` and `order()`, but each question calls for a different recipe. You need a small vocabulary of verbs for tables that fit into a pipe: filter, sort, create columns, group and summarize. That is [**dplyr**](13-dplyr.md).

## Exercises

1. **Lines and rows.** `length(readLines("data/penguins.csv"))` gives 345, and `nrow(penguins)` gives 344. Why don't they match?

2. **By species.** Write a line that counts how many penguins there are of each species.

3. **The missing sex.** How many penguins don't have their sex written down?

4. **The mean mass.** Calculate the mean mass of all the penguins, without letting the `NA` values stop you.

5. **European-style grades.** Read the data with `read.csv2(text = "name;grade\nMarta;7,5\nPau;4,25")` and calculate the mean grade. What type would the `grade` column have if you read it with `read.csv(text = ...)` and `sep = ";"`?

6. **With a pipe.** Rewrite `head(subset(penguins, island == "Dream"), 2)` with `|>`.

:::{div}
:class: afondo
7. **Which class?** What does `class(read_csv("data/penguins.csv", show_col_types = FALSE))` give?

8. **The lost file.** What happens with `read.csv("penguins.csv")` if the file is inside the folder `data`? How do you fix it without moving the file?
:::

## Answers

1. Because the first line of the file is the header, with the names of the columns: it isn't a penguin.
2. `table(penguins$species)`, which gives Adelie 152, Chinstrap 68 and Gentoo 124.
3. `sum(is.na(penguins$sex))`, which gives `11`.
4. `mean(penguins$body_mass_g, na.rm = TRUE)`, which gives `4201.754`.
5. The mean is `5.875`. With `read.csv()` and `sep = ";"`, the column would arrive as `character` (`"7,5"`), because `read.csv()` expects a decimal point.
6. `penguins |> subset(island == "Dream") |> head(2)`.

:::{div}
:class: afondo
7. `"spec_tbl_df" "tbl_df" "tbl" "data.frame"`: a tibble, which is also a data frame.
8. R doesn't find the file: it gives the error “cannot open the connection” and the warning “No such file or directory”. You fix it by giving the path from the working directory: `read.csv("data/penguins.csv")`.
:::
