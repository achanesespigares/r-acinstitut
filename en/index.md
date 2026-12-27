---
title: Mirar y ver · R
subtitle: how your code thinks
---

A book for learning R by watching how each program thinks: line by line, with its memory in view. (*Mirar y ver* is Spanish for “to look and to see”.) It is the sibling of the collection's [Python book](https://python.antonychanes.com/en/), and it is made with the same method. Each idea starts from an everyday situation, is built with code and is checked by watching it run.

## One book, two routes

Like the IB programs, with their standard level and their higher level, this book has **two routes** that live side by side on the same pages.

- The **core route** is the one everyone follows: the idea with a worked example, the code shown step by step and the exercises. It works for class and for learning on your own.
- The **In depth** sections carry a black label. They tell how R works on the inside and how professionals work with it. You can skip them without losing the thread.

Choose your route here. The whole book remembers your choice, and you can change it whenever you like from any chapter.

```{anywidget} ./widgets/rutas.mjs
{}
```

## What is in it

The book is complete: five parts and two projects. Part I has five chapters: [R as a calculator](chapters/01-calculator.md), [Vectors: in R everything is a vector](chapters/02-vectors.md), [Indexing and filters](chapters/03-indexing-and-filters.md), [Deciding and repeating](chapters/04-deciding-and-repeating.md) and [Functions](chapters/05-functions.md). Part II is complete too: [Factors](chapters/06-factors.md), [Lists](chapters/07-lists.md), [Matrices and arrays](chapters/08-matrices.md), [Data frames](chapters/09-data-frames.md), [Strings](chapters/10-strings.md) and [Dates](chapters/11-dates.md). Part III, with real data about penguins in Antarctica, is complete too: [Reading data](chapters/12-reading-data.md), [dplyr](chapters/13-dplyr.md), [tidyr](chapters/14-tidyr.md), [ggplot2](chapters/15-ggplot2.md), [Distributions](chapters/16-distributions.md), [Simulation](chapters/17-simulation.md) and [Models](chapters/18-models.md). Part IV, R on the inside, is complete too: [Environments](chapters/19-environments.md), [Functional programming](chapters/20-functional-programming.md), [Objects](chapters/21-objects.md), [Metaprogramming](chapters/22-metaprogramming.md) and [Performance](chapters/23-performance.md). Part V, Working like a professional, is complete too: [Errors and testing](chapters/24-errors-and-testing.md), [Reports with Quarto](chapters/25-quarto-reports.md), [Packages](chapters/26-packages.md) and [Shiny](chapters/27-shiny.md). They all have their two routes and their viewers. There is also the [lab](chapters/lab.md), where you can write your own R and watch it run in the browser. And to finish, two projects that put together everything before them: [Males and females](chapters/28-penguin-project.md), an analysis from start to finish, from the raw data to the report, and [A tool for the classroom](chapters/29-classroom-project.md), a package with its app. The full plan:

| Part | Chapters |
|---|---|
| I · First steps with R | **R as a calculator** · **Vectors** · **Indexing and filters** · **Deciding and repeating** · **Functions** |
| II · Data structures | **Factors** · **Lists** · **Matrices and arrays** · **Data frames** · **Strings** · **Dates** |
| III · Data analysis | **Reading data** · **dplyr** · **tidyr** · **ggplot2** · **Distributions** · **Simulation** · **Models** |
| IV · R on the inside | **Environments** · **Functional programming** · **Objects** · **Metaprogramming** · **Performance** |
| V · Working like a professional | **Errors and testing** · **Reports with Quarto** · **Packages** · **Shiny** |
| Projects | **Males and females** · **A tool for the classroom** |

:::{note} How to cite this book
Chanes Espigares, A. (2026). *Mirar y ver · R · cómo piensa tu código* (version 0.1.0). AC Institut. [https://doi.org/10.5281/zenodo.25641575](https://zenodo.org/records/25641575)

That reference is for the original Spanish edition; you're reading its English translation. The version cited is stored on Zenodo and doesn't change. To recommend the book, use [https://doi.org/10.5281/zenodo.25641574](https://zenodo.org/records/25641574), which always leads to the latest one.
:::

:::{note} License
Text, diagrams, design and lab: [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.en) © Antonio Chanes Espigares. In addition, the example programs in the book and the lab may be freely copied, changed and shared for learning or teaching.
:::
