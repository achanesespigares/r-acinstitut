---
title: "Functional programming: functions that work with functions"
subtitle: Applying, filtering and accumulating without writing loops
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In mathematics there are functions that work with functions. The derivative receives a function, $f(x) = x^2$, and returns another one, $f'(x) = 2x$. Composition receives two functions, $f$ and $g$, and returns a third, $f \circ g$, which applies first $g$ and then $f$. And an instruction such as “square each of these numbers” separates two things: what is done (squaring) and what it is done to (each number).

## The question

In the previous chapter, functions behaved like any other value: they were stored in variables, returned from other functions and passed as arguments. If a function is a value, can you store it in a list? Can you apply a function to each element of a list without writing a loop? Can you combine functions to make new ones?

## The idea

In R, functions are **first-class citizens**: values like numbers or strings. A function that receives or returns other functions is a **higher-order function**. With them you can write three patterns that replace most loops:

- **applying** a function to each element and collecting the results: `map()` from the purrr package, or `lapply()` and `sapply()` in base R;
- **filtering**, keeping the elements that meet a condition: `Filter()`, or `keep()` and `discard()` in purrr;
- **accumulating**, combining the elements two at a time until only one is left: `Reduce()`, or `reduce()` in purrr.

Often, the function you pass is so short that it doesn't deserve a name. An **anonymous function** is written on the spot: `function(x) x + 10` or, since R 4.1, the shorter `\(x) x + 10`.

:::{important} The loop, hidden
A `for` loop that applies something to each element always repeats the same things: prepare a vector for the results, go through the indices, calculate and store. `map()` takes care of all that and leaves in sight only what changes from one program to another: **what** is done with each element.

```r
result <- numeric(length(numbers))
for (i in seq_along(numbers)) {
  result[i] <- square(numbers[[i]])
}
```

is the same as `result <- map_dbl(numbers, square)`.
:::

## Building it

### 1 · Applying a function to each element

This is the key program of the chapter. `map()` receives a list and a function, and calls the function with each element.

:::{tip} Predict
`map(numbers, square)` calls `square()` with each number. What do you think it returns: a vector of numbers or a list?
:::

```{code-cell} r
library(purrr)
square <- function(x) x^2
numbers <- list(1, 2, 3)
map(numbers, square)
map_dbl(numbers, square)
map_dbl(numbers, \(x) x + 10)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"One call per element","etiqueta":"map · map_dbl","idea":"map() doesn't calculate anything: it calls the function you give it, once per element, and collects what it returns. Look at the frames: square(x = 1), square(x = 2), square(x = 3). With the anonymous function, the same thing."},"archivo":"datos/trazas/20-functional-programming-1.json"}
```

- `map(numbers, square)` calls `square()` three times: with `x = 1`, with `x = 2` and with `x = 3`. Each call opens its frame, returns its result and disappears. `map()` collects them in a **list**: `map()` always returns a list, because each result could be of a different type.
- `map_dbl()` does the same, but it promises that each result is a single number (*double*) and joins them in a **vector**: `1 4 9`. There is one version per type: `map_chr()` for strings, `map_lgl()` for logical values and `map_int()` for integers.
- `map_dbl(numbers, \(x) x + 10)` uses an **anonymous function**: it has no name, it is written where it is used and it disappears afterward. The viewer calls it *anonymous*. It gives `11 12 13`.

Careful: to square a vector of numbers you don't need `map()`, because `x^2` already works with vectors (chapter 2). `map()` is for what doesn't work with vectors: lists, tables, models and functions that only know how to work with one element at a time.

### 2 · A table is a list of columns

A data frame is a list of columns, all of the same length (chapter 9). That is why you can use `map()` to go through the columns of a table.

```{code-cell} r
library(purrr)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
map_chr(penguins, class)
measurements <- penguins[3:6]
map_dbl(measurements, mean)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Going through the columns","etiqueta":"map_chr · map_dbl","idea":"map_chr() applies class() to each column of penguins and joins the eight strings. map_dbl() applies mean() to each of the four measurements. The result has the names of the columns."},"archivo":"datos/trazas/20-functional-programming-2.json"}
```

- `map_chr(penguins, class)` applies `class()` to each of the eight columns: `species`, `island` and `sex` are `"character"`; the bill measurements, `"numeric"`; the flipper, the mass and the year, `"integer"`. The result keeps the names of the columns.
- `penguins[3:6]` keeps the four measurements, and `map_dbl(measurements, mean)` calculates the mean of each one: 43.99 mm of bill length, 17.16 mm of depth, 200.97 mm of flipper and 4207.06 g of mass.

`mean` is passed **without parentheses**. With parentheses, `mean()`, the function would be called at that moment; without them, you hand over the function itself, so that `map_dbl()` can call it when the time comes. It is the difference between giving someone a recipe and giving them the dish already cooked.

### 3 · Filtering and accumulating

The other two patterns: keeping some elements and combining them all into one.

```{code-cell} r
grades <- c(4.5, 7, 9.2, 5)
Filter(\(x) x >= 5, grades)
v <- c(3, -1, 4, -1, 5)
Reduce(\(a, b) a + b, v)
Reduce(\(a, b) a + b, v, accumulate = TRUE)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Filter and Reduce","etiqueta":"filter · accumulate","idea":"Filter() asks the anonymous function about each grade and keeps the ones that get TRUE. Reduce() calls its function with two values: the running total and the next element. Watch how a carries the sum of what has come out so far."},"archivo":"datos/trazas/20-functional-programming-3.json"}
```

- `Filter(\(x) x >= 5, grades)` calls the anonymous function with each grade. The function answers `TRUE` or `FALSE`, and `Filter()` keeps the ones that say `TRUE`: `7 9.2 5`. A function that answers yes or no is called a **predicate**.
- `Reduce(\(a, b) a + b, v)` combines the elements two at a time. First it calls the function with the first two, `a = 3` and `b = -1`, which give 2; then, with that result and the next element, `a = 2` and `b = 4`, which give 6; and so on to the end: **10**. `a` carries what has been accumulated and `b` is the new element.
- With `accumulate = TRUE`, `Reduce()` also returns the steps in between: `3 2 6 5 10`. It is the cumulative sum, the one `cumsum()` calculates (chapter 17).

Many operations that combine things can be written with `Reduce()`: `` Reduce(`*`, 1:5) `` is the factorial of 5, and `Reduce(intersect, list_of_vectors)` gives the elements that all the vectors have in common. Operators are functions, and in backticks they can be passed like any other: `` `+` ``, `` `*` ``.

### 4 · Functions in lists, functions that make functions

If functions are values, they can be stored in a list. And a function can receive two functions and return a new one, like the composition $f \circ g$.

```{code-cell} r
library(purrr)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
summaries <- list(average = mean, median = median, maximum = max)
map_dbl(summaries, \(f) f(penguins$body_mass_g))
compose_two <- function(f, g) {
  composed <- function(x) {
    f(g(x))
  }
  composed
}
rounded_mean <- compose_two(round, mean)
rounded_mean(penguins$body_mass_g)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Functions as data","etiqueta":"lists of functions · composition","idea":"summaries is a list of three functions. The anonymous function receives each one as f and applies it to the mass. Then compose_two() receives round and mean and returns composed, which remembers them in its environment: it applies first mean and then round."},"archivo":"datos/trazas/20-functional-programming-4.json"}
```

- `summaries` is a list with three **functions**, each with its name. `map_dbl()` goes through the list and passes each function to the anonymous one as `f`; the anonymous one applies it to the mass. Out come the mean, 4207.1 g; the median, 4050 g; and the maximum, 6300 g. It is the reverse of the usual: the data is fixed, and what changes is the function.
- `compose_two(round, mean)` is composition: it opens a frame with `f = round` and `g = mean`, defines `composed` and returns it. As in the previous chapter, `composed` remembers that environment.
- `rounded_mean(...)` calls `composed`: it doesn't find `f` or `g` in its frame, looks for them in the remembered environment and calculates `round(mean(x))`: **4207**.

::::{div}
:class: afondo
### 5 · Split, apply, combine

A very common pattern in data analysis: **split** a table into groups, **apply** the same thing to each group and **combine** the results. With higher-order functions it fits in a pipe. For example, to fit one line per species (chapter 18) and keep the three slopes:

```{code-cell} r
library(purrr)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
slopes <- penguins |>
  split(~species) |>
  map(\(d) lm(body_mass_g ~ flipper_length_mm, data = d)) |>
  map_dbl(\(m) coef(m)[2])
slopes
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"One line per species","etiqueta":"in depth · split · map","idea":"split() divides the table into a list of three tables, one per species. map() fits a model to each one and returns a list of three models. map_dbl() takes the slope out of each model."},"archivo":"datos/trazas/20-functional-programming-5.json"}
```

`split(~species)` returns a list of three data frames, one per species; `map()` fits a model to each one and returns a list of three models; and `map_dbl()` takes out the slope of each model. Out come 32.7 g/mm in Adelies, 34.6 in chinstraps and 54.2 in gentoos: the three slopes of the interaction model in chapter 18, without a single loop.

**More versions of `map()`.** `map2(x, y, f)` goes through two lists at once and calls `f(x[[i]], y[[i]])`: `map2_dbl(c(1, 2, 3), c(10, 20, 30), \(a, b) a * b)` gives `10 40 90`. `pmap()` goes through as many lists as you need, and `imap()` also passes the name or the position of each element. `walk()` is like `map()` for functions that don't return anything useful, such as the ones that write files or draw.

**The problem with `sapply()`.** `sapply()` tries to simplify the result, and it can't always do it: it returns a vector, a matrix or a list depending on what comes out. With an empty list, `sapply(list(), length)` returns `list()`, not a vector. A program that expects numbers breaks later on, far from where the problem is. `vapply(x, f, numeric(1))` and `map_dbl()` promise the type and stop right there if the promise isn't kept: `vapply(1:3, \(x) "a", numeric(1))` says that the values must be of type `'double'`, but the result is of type `'character'`; and `map_dbl(list(1, "a"), \(x) x)` stops with `Can't coerce from a string to a double`.

**Pure functions.** A function that depends only on its arguments and changes nothing outside (no `<<-`, no writing files) is called **pure**. With pure functions, `map()` can share the work among several processors without the results getting mixed up: that is what packages such as furrr do, where you change `map()` to `future_map()` and touch nothing else.

**Base R and purrr.** The two families do the same things under different names: `lapply()` is `map()`, `vapply()` is `map_dbl()` and company, `Map()` is `map2()`, `Filter()` is `keep()`, and `Reduce()` is `reduce()`. purrr adds consistent names, guaranteed types and clearer error messages.
::::

:::{admonition} The same idea in three languages
:class: seealso
Applying, filtering and accumulating, in R, in Python and in Julia:

```r
map_dbl(1:5, \(x) x^2)          # 1 4 9 16 25
Filter(\(x) x > 0, c(3, -1, 4, -1, 5))
Reduce(`+`, c(3, -1, 4, -1, 5))
```

```python
list(map(lambda x: x**2, range(1, 6)))
list(filter(lambda x: x > 0, [3, -1, 4, -1, 5]))
reduce(lambda a, b: a + b, [3, -1, 4, -1, 5])   # from functools import reduce
```

```julia
map(x -> x^2, 1:5)
filter(x -> x > 0, [3, -1, 4, -1, 5])
reduce(+, [3, -1, 4, -1, 5])
```

All three languages have the same three patterns under almost the same names, and a short way of writing anonymous functions: `\(x)` in R, `lambda x:` in Python and `x ->` in Julia. In Python, a list comprehension is more common, `[x**2 for x in range(1, 6)]`; in Julia, the broadcasting dot, `(1:5) .^ 2`, which applies the operation to each element as R does with vectors.
:::

## Connections

- The split-apply-combine pattern is the same as `group_by()` and `summarise()` in **chapter 13**: dplyr does it for tables, and `map()` for anything, models included.
- The **closures** from chapter 19 are what lets you make functions such as `composed`: they remember what they need in their environment.
- **Performance**, at the end of this part: when a loop, a `map()` or an operation with vectors is faster, and how to measure it.
- In part V, pure functions are the easiest ones to **test**: with the same arguments, they always give the same result.

## What is still missing

In this chapter, `map_dbl(measurements, mean)` gave a vector with names, `split()` a list of tables, and `map()` a list of models. And each thing is printed in its own way: a data frame as a table, a factor with its levels, a model with its formula and its coefficients. The same happens with `summary()`: for a table it gives a summary of each column; for a model, the table of coefficients; for a factor, a count. It is the same function. How does `print()` or `summary()` know what to do with each thing? The answer lies in [**objects**](21-objects.md) and their classes.

## Exercises

1. **Do you need `map()`?** Compare `map_dbl(1:5, \(n) n^2)` with `(1:5)^2`. Do they give the same result? Which one would you use, and why? In what case would you have no choice but to use `map()`?

2. **Penguins by island.** What does `map_int(split(penguins, ~island), nrow)` do? What does it return?

3. **Passing and failing.** With `grades <- c(4.5, 7, 9.2, 5)`, use `keep()` and `discard()` from purrr to separate the passing grades from the failing ones.

4. **Reducing with operators.** What does `` Reduce(`+`, 1:5, accumulate = TRUE) `` return? And `` Reduce(`*`, 1:5) ``?

5. **What they have in common.** What does `Reduce(intersect, list(c(1, 2, 3, 4), c(2, 3, 4, 5), c(3, 4, 5, 6)))` return? Explain what `Reduce()` does at each step.

6. **A function, not its result.** What is the difference between `map_dbl(measurements, mean)` and `map_dbl(measurements, mean())`? What happens with the second one?

:::{div}
:class: afondo
7. **Guaranteed types.** What does `sapply(list(), length)` return? And `map_dbl(list(), length)`? Why is the second one safer inside a program?

8. **Two lists at once.** Use `map2_dbl()` to multiply `c(1, 2, 3)` and `c(10, 20, 30)` element by element. Would `*` have been enough?
:::

## Answers

1. They give the same result, `1 4 9 16 25`. `(1:5)^2` is better: it is shorter, clearer and much faster, because `^` already works with vectors. `map()` is essential when the function only knows how to work with one element at a time, or when the elements are lists, tables or models, as in section 5.
2. It divides the table into a list of three tables, one per island, and applies `nrow()` to each one. It returns a vector of integers with names: Biscoe 163, Dream 123 and Torgersen 47.
3. `keep(grades, \(x) x >= 5)` gives `7.0 9.2 5.0`, and `discard(grades, \(x) x >= 5)` gives `4.5`. `keep()` is purrr's `Filter()`, and `discard()` keeps the ones the predicate rejects.
4. `` Reduce(`+`, 1:5, accumulate = TRUE) `` gives `1 3 6 10 15`, the cumulative sum. `` Reduce(`*`, 1:5) `` gives 120, the product of 1 to 5: the factorial of 5.
5. `3 4`. First it finds the intersection of the first two vectors, `2 3 4`; then, that of this result with the third, `3 4`. They are the numbers that are in all three.
6. The first one passes the function `mean`, and `map_dbl()` calls it with each column. The second calls `mean()` at that moment, without arguments, and R stops before `map_dbl()` reaches the first column: `mean()` needs an argument `x`.

:::{div}
:class: afondo
7. `sapply(list(), length)` returns `list()`, an empty list, and `map_dbl(list(), length)` returns `numeric(0)`, an empty numeric vector. The second one always returns a vector of numbers, however many elements there are, so the code that comes after it never gets a list by surprise.
8. `map2_dbl(c(1, 2, 3), c(10, 20, 30), \(a, b) a * b)` gives `10 40 90`. Here `c(1, 2, 3) * c(10, 20, 30)` was enough, because `*` works with vectors. You need `map2()` when the function isn't vectorized.
:::
