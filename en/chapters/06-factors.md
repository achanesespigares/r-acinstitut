---
title: "Factors: categories with a closed list"
subtitle: When text is really a category
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

The school is ordering T-shirts for the field trip. Each student writes down their size on a sheet: S, M, L or XL. To place the order, someone has to count how many there are of each, list them from smallest to largest and check that nobody has written a size that doesn't exist. The store's order form already has the four boxes printed on it: you can only check one of them.

## The question

At the end of the previous chapter, `sort()` put the results in alphabetical order: `"excellent" "fail" "pass"`. To R they were just separate words. How do you tell it that those words are **categories**, with a closed list of possible values and an order of their own?

## The idea

A **factor** is a vector of categories. You create it with `factor()`, and its **levels** are the closed list of possible categories, in the order you choose. Anything that isn't on that list can't get in.

On the inside, a factor doesn't store the words. It stores **a whole number in each box**: the position of its category in the list of levels. The label you see is looked up in that list every time R displays the factor.

:::{important} A factor is two things
A vector of whole numbers, one per box, and the list of levels that translates each number into its label. If the list is `fail, pass, excellent`, a 2 in a box means “pass”.
:::

## Building it

### 1 · Creating a factor and choosing its levels

If you don't say anything, `factor()` takes as its levels the different values it finds, in alphabetical order. With the `levels` argument, you choose which ones they are and in what order.

```{code-cell} r
words <- c("pass", "fail", "pass", "excellent", "pass")
factor(words)
f <- factor(words, levels = c("fail", "pass", "excellent"))
f
sort(f)
table(f)
```

R shows a factor without quotes and with one more line, `Levels:`, which gives the list of levels. With the default levels you get `excellent fail pass`, the usual alphabetical order. With the levels you chose, `sort(f)` does go from worst to best: `fail pass pass pass excellent`. And `table(f)` counts how many there are of each level, in that same order: 1 fail, 3 passes and 1 excellent.

### 2 · A factor on the inside

This is the key program of the chapter. It builds by hand the numbers R stores inside a factor, and then checks that `factor()` stores the same ones.

:::{tip} Predict
With the list of levels `fail, pass, excellent`, what number does R store in the box for `"excellent"`? And in the ones for `"pass"`?
:::

```{code-cell} r
words <- c("pass", "fail", "pass", "excellent")
categories <- c("fail", "pass", "excellent")
codes <- integer(length(words))
for (i in seq_along(words)) {
  codes[i] <- which(categories == words[i])
}
f <- factor(words, levels = categories)
as.integer(f)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"What a factor stores","etiqueta":"factor · on the inside","idea":"The pointer goes along codes. On each pass, which() looks for the category in the list of levels and writes down its position. At the end, the factor f stores those same numbers: the small one in each box.","foco":"codes","puntero":"i","columnas":["i","words[i]","codes[i]"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/06-factors-1.json"}
```

`which(categories == words[i])` gives the position of each category in the list: `"pass"` is at 2, `"fail"` at 1 and `"excellent"` at 3. So `codes` ends up as `2 1 2 3`. When `f` is created, the viewer draws each label with its small number above it and, below, the numbered list of levels: they are the same `2 1 2 3`, as `as.integer(f)` confirms.

That is why factors take up little space: each label is written just once, in the list of levels, even if it is repeated thousands of times in the data.

### 3 · A closed list

What isn't among the levels can't get into the factor. An unknown value becomes `NA`:

- when you **create** the factor, without a warning;
- when you **change** a box, with a warning.

```{code-cell} r
categories <- c("fail", "pass", "excellent")
g <- factor(c("pass", "fail", "excelent"), levels = categories)
g[2] <- "good"
g
table(g)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"What isn't on the list","etiqueta":"levels · closed list","idea":"“excelent”, with a single l, is not a level: it goes in as NA, without a warning. When “good” is stored in box 2, R gives a warning and puts NA there too. The NA boxes have no number."},"archivo":"datos/trazas/06-factors-2.json"}
```

The typo `"excelent"` goes in as `NA` without a word. When you store `"good"`, which isn't a level either, R gives a warning: “invalid factor level, NA generated”. At the end, `g` is `pass <NA> <NA>`, and `table(g)` counts 0 fails, 1 pass and 0 excellents. `NA` values aren't counted. And the empty levels do appear, with a 0: for a T-shirt order, knowing that nobody has asked for an XL is information too.

That closed list is an advantage: typing errors come to light as `NA` instead of sneaking in as a new category.

### 4 · Categories with an order

Sizes and grades in words have a natural order; colors or means of transportation don't. With `ordered = TRUE`, the order of the levels comes to mean “less than”, and the factor can be compared.

```{code-cell} r
words <- c("pass", "fail", "pass", "excellent", "pass")
o <- factor(words, levels = c("fail", "pass", "excellent"), ordered = TRUE)
o
o >= "pass"
max(o)
```

An ordered factor shows its levels with the `<` sign: `fail < pass < excellent`. `o >= "pass"` gives `TRUE FALSE TRUE TRUE TRUE`, and `max(o)` gives `excellent`. With a factor that has no order, the same comparison gives five `NA` values and the warning “‘>=’ not meaningful for factors”: R doesn't make up an order you haven't given it.

### 5 · From numbers to categories: `cut()`

In chapter 4 we turned grades into words with two nested `ifelse()` calls. `cut()` does it in one go: it splits the number line into intervals and returns a factor with one label per interval.

```{code-cell} r
grades <- c(4.2, 7, 3.5, 9.1, 10, 5)
words <- cut(grades, breaks = c(0, 5, 9, 10),
             labels = c("fail", "pass", "excellent"),
             right = FALSE, include.lowest = TRUE)
words
table(words)
```

The cut points `0, 5, 9, 10` make three intervals. With `right = FALSE`, each interval includes its left end and not its right one: the 5 falls in “pass” and the 9 in “excellent”. Without `include.lowest = TRUE`, the 10, the right end of the last interval, would be left out and come out as `NA`. The result is `fail pass fail excellent excellent pass`, and `table()` counts 2 of each.

:::{div}
:class: afondo
### 6 · The traps of factors

**Numbers that are categories.** If a factor has numbers as labels, such as years, `as.numeric()` doesn't return the years: it returns the internal codes.

```{code-cell} r
years <- factor(c("2024", "2022", "2024"))
as.numeric(years)
as.numeric(as.character(years))
```

`as.numeric(years)` gives `2 1 2`, the positions in the list of levels `2022 2024`. To get the years back, you have to go through text first: `as.numeric(as.character(years))` gives `2024 2022 2024`.

**Renaming a level** is done in the list, not in the data. `levels(f)[levels(f) == "pass"] <- "ok"` changes the label of all the boxes at once, because they all store the same number and only its translation changes.

**Empty levels** stay on the list even when no box has them anymore. That is what makes `table()` count zeros, and it is almost always what you want. If it isn't, `droplevels()` removes them.

**A bit of history.** Until R 4.0, released in 2020, when R read a table of data, it turned any text column into a factor, without asking. Many old programs carry `stringsAsFactors = FALSE` to avoid it. Today text stays as text, and you create the factor on purpose when a column is a category.
:::

:::{admonition} The same idea in three languages
:class: seealso
Grades in words, as an ordered category:

| R | Python (pandas) | Julia (CategoricalArrays) |
|---|---|---|
| `factor(x, levels = cats, ordered = TRUE)` | `pd.Categorical(x, categories=cats, ordered=True)` | `categorical(x, levels=cats, ordered=true)` |

R has factors built in, because it was born for statistics, where categorical variables are everywhere. Python and Julia need a package: pandas in Python and CategoricalArrays in Julia. The idea is the same in all three: integer codes plus a list of categories.
:::

## Connections

- In part III, **ggplot2** draws the bars of a chart in the order of the levels. Changing the order of the levels is how you put a chart in order.
- Statistical **models** turn a factor into one indicator variable per category, except the first. That is why it matters that a category is a factor and not a loose number.
- The **forcats** package in part III brings together functions for reordering, grouping and renaming levels.

## What is still missing

All the vectors we have seen store a single type of data: numbers, text, logical values or categories. But a student's record mixes everything: their name is text, their grades are a vector of numbers, their result is a category, and “repeating the year” is a `TRUE` or a `FALSE`. A vector can't store all of that together without turning it into text. You need a container that accepts pieces of different types: [**lists**](07-lists.md).

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   sizes <- factor(c("M", "S", "L", "M"))
   levels(sizes)
   ```

2. **The T-shirt order.** Create the factor of the sizes in exercise 1 with the levels `S`, `M`, `L` and `XL`, in that order, and count how many there are of each with `table()`.

3. **How do you get to school?** With `t <- c("bus", "bike", "bus", "walk", "bus")`, what does `table(t)` give? Which line gives the name of the most common way?

4. **Sizes you can compare.** With `t3 <- factor(c("M", "S", "L", "XL", "S"), levels = c("S", "M", "L", "XL"), ordered = TRUE)`, what does `t3 >= "M"` give?

5. **Age groups.** With `cut()`, turn the ages `c(12, 17, 18, 40, 70)` into the categories `"minor"` (under 18), `"adult"` (from 18 to 64) and `"senior"` (65 or over).

6. **The capital letter.** What does `factor(c("yes", "no", "Yes"), levels = c("Yes", "no"))` give? Why?

:::{div}
:class: afondo
7. **The years.** With `years <- factor(c("2024", "2022", "2024"))`, what does `as.numeric(years)` give? Write the line that returns the real years.

8. **The empty level.** With `f <- factor(c("b", "a"), levels = c("a", "b", "c"))`, what does `table(f)` give? Which levels are left after `droplevels(f)`?
:::

## Answers

1. `"L" "M" "S"`: without `levels`, the levels go in alphabetical order.
2. `factor(c("M", "S", "L", "M"), levels = c("S", "M", "L", "XL"))`. `table()` gives S 1, M 2, L 1 and XL 0: the size nobody has asked for appears too.
3. `table(t)` gives `bike` 1, `bus` 3 and `walk` 1, in alphabetical order. `names(which.max(table(t)))` gives `"bus"`.
4. `TRUE FALSE TRUE TRUE FALSE`: M, L and XL are M or larger.
5. `cut(c(12, 17, 18, 40, 70), breaks = c(0, 18, 65, Inf), labels = c("minor", "adult", "senior"), right = FALSE)` gives `minor minor adult adult senior`. With `right = FALSE`, 18 is already an adult and 65 is already a senior.
6. `<NA> no Yes`. `"yes"`, with a lowercase y, is not one of the levels, so it goes in as `NA`, without a warning.

:::{div}
:class: afondo
7. `2 1 2`, the codes: the list of levels is `2022 2024`. You get the years back with `as.numeric(as.character(years))`, which gives `2024 2022 2024`.
8. `table(f)` gives a 1, b 1 and c 0. After `droplevels(f)`, the levels `a` and `b` are left.
:::
