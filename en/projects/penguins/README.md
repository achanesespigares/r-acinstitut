# Project 1 · Males and females

A complete analysis with R, from the raw data to a report, from the book
*Mirar y ver · R · how your code thinks* (AC Institut).

The question: do the males and the females of each penguin species weigh the same?

## What is in the folder

- `data/penguins_raw.csv`: the original data from Palmer Station (Gorman, Williams and Fraser, 2014; palmerpenguins package, CC0 license), just as it was published.
- `data/penguins.csv`: the clean table, the one `analysis.R` writes.
- `R/clean.R`: the function `clean_penguins()`, which goes from the raw data to the clean table.
- `R/sex_difference.R`: the function `sex_difference()`, which compares the males and the females of a species.
- `tests/`: the tests for the two functions (testthat).
- `report.qmd`: the Quarto report, with one parameter, the species.
- `analysis.R`: the whole analysis at once: it cleans, tests and generates one report for each species.

## How to use it

Open R in this folder (or the project in RStudio) and run `source("analysis.R")`.
You need the packages dplyr, ggplot2, testthat and quarto, and the program Quarto.
