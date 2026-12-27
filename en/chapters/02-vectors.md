---
title: "Vectors: in R everything is a vector"
subtitle: The idea that makes R different
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A teacher has the exam grades in a column of her spreadsheet. (They run from zero to ten, as in Spain, and five is a passing grade.) She decides to give everybody an extra half point. She doesn't go student by student: she writes the formula in the first cell, drags it down to the bottom, and the whole column changes at once.

## The question

In almost every language, to add half a point to each grade you have to write a loop that visits them one by one. Can we work with the whole column, as in the spreadsheet, and let the computer take care of going box by box?

## The idea

In R, the basic piece is not the single number but the **vector**: a row of boxes numbered **from 1**, all of the same type. A single number is a vector of length 1. That is why R's operations work with whole vectors: `grades + 0.5` adds half a point to all the boxes at once. This is called **vectorizing**.

:::{important} One vector, one type
All the boxes of a vector have the same type: numbers, text or logical values. If you mix types, R converts them all to the most general one, without telling you.
:::

## Building it

### 1 · Creating vectors

The function `c()` (for *combine*) joins values into a vector. For sequences there are shortcuts: `:` counts by ones, `seq()` takes steps of any size and `rep()` repeats.

```{code-cell} r
grades <- c(4.2, 7, 3.5, 8)
1:5
seq(0, 1, by = 0.25)
rep(c("a", "b"), times = 2)
rep(c("a", "b"), each = 2)
length(grades)
```

`1:5` gives `1 2 3 4 5`, and `seq(0, 1, by = 0.25)` gives `0.00 0.25 0.50 0.75 1.00`. With `times`, `rep()` repeats the whole vector (`"a" "b" "a" "b"`); with `each`, it repeats each element (`"a" "a" "b" "b"`).

If you mix types, the most general one wins: `c(1, "a", TRUE)` gives three strings, `"1" "a" "TRUE"`. And `c(1, TRUE, FALSE)` gives three numbers, `1 1 0`, because `TRUE` is 1 and `FALSE` is 0.

### 2 · Vectorizing: calculating without writing loops

:::{tip} Predict
Before you run it: how many elements will `passed` have? What is in its boxes: numbers or something else?
:::

```{code-cell} r
grades <- c(4.2, 7, 3.5, 8)
raised <- grades + 0.5
passed <- raised >= 5
sum(passed)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Half a point for everyone","etiqueta":"vectorization","idea":"Each line works with the whole vector: the addition and the comparison are done box by box, without writing any loop."},"archivo":"datos/trazas/02-vectors-1.json"}
```

The comparison `raised >= 5` is vectorized too: it returns a **logical** vector, with a `TRUE` or a `FALSE` per box. And since `TRUE` counts as 1, `sum(passed)` counts how many passed. With `mean(passed)` you would get the proportion.

### 3 · Recycling

What happens if you add two vectors of different lengths? R doesn't complain: it **recycles** the short one, that is, it repeats it from the beginning until it is as long as the long one. `1:6 + c(10, 20)` gives `11 22 13 24 15 26`.

This is the key program of the chapter. It does by hand, with a loop, the same thing R does internally when it calculates `x + y`. The position in the short vector is given by `(i - 1) %% length(y) + 1`, which goes back to 1 every time `y` runs out (`%%` is the remainder of the division).

:::{tip} Predict
`x` has 5 elements and `y` has 2. Which element of `y` is added to `x[5]`? Will R be happy about it?
:::

```{code-cell} r
x <- c(10, 20, 30, 40, 50)
y <- c(1, 2)
z <- numeric(length(x))
for (i in seq_along(x)) {
  j <- (i - 1) %% length(y) + 1
  z[i] <- x[i] + y[j]
}
z
x + y
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"What R does when it adds two vectors","etiqueta":"recycling · on the inside","idea":"The pointer goes along z. On each pass, j says which box of y is next: 1, 2, 1, 2, 1. The short vector is recycled. At the end, x + y gives the same result, but with a warning.","foco":"z","puntero":"i","columnas":["i","j","x[i]","y[j]","z[i]"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/02-vectors-2.json"}
```

By the time we get to `x[5]`, `y` has to start another round and only has time for its first element. Since 5 is not a multiple of 2, R does the addition anyway, but it gives a **warning**: “longer object length is not a multiple of shorter object length”. A warning is not an error. The result is there, but it almost always means that something is not what you thought.

The most common recycling goes unnoticed: in `grades + 0.5`, the `0.5` is a vector of length 1 that is recycled until it covers all the grades.

:::{div}
:class: afondo
### 4 · Copy on modify

What happens in memory when you write `y <- x`? R doesn't copy the vector: `x` and `y` become two names for the **same** vector. The copy is made later, only if one of the two is modified. That way R saves memory, and each name behaves as if it had its own vector. This strategy is called **copy-on-modify**.

```{code-cell} r
x <- c(1, 2, 3)
y <- x
y[1] <- 99
x
y
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Two names, one vector… until one changes","etiqueta":"in depth · memory","idea":"After y <- x, both names see the same vector. When y[1] changes, R makes a copy for y, and x stays as it was."},"archivo":"datos/trazas/02-vectors-3.json"}
```

You can see the copy with `tracemem()`, which tells you every time R copies a vector:

```r
x <- c(1, 2, 3)
tracemem(x)    # "<0x556b2e7c1858>": the address of the vector in memory
y <- x         # nothing: y points to the same place
y[1] <- 99     # tracemem[0x556b2e7c1858 -> 0x556b2e7c17b8]: the copy is made here
```

The addresses change on every computer and in every session. What matters is that the copy appears on the last line, not on `y <- x`. This explains why growing a vector inside a loop is slow: each `z <- c(z, new)` creates a new vector and copies everything that came before. That is why, in the recycling program, `z` is created whole from the start, with `numeric(length(x))`.
:::

:::{admonition} The same idea in three languages
:class: seealso
Adding 1 to each element of `x`:

| R | Python | Julia |
|---|---|---|
| `x + 1` | `[v + 1 for v in x]` | `x .+ 1` |

R always vectorizes, without being asked. Python, with its lists, has to go through them (or use the NumPy library, which vectorizes like R). in Julia you ask for it explicitly, with the dot: `.+` means “add element by element”.
:::

## Connections

- Vectorizing leads to **filters**: `grades[grades >= 5]` picks the boxes that meet a condition. That is the [next chapter](03-indexing-and-filters.md).
- The logical vector that a comparison gives is what `sum()` and `mean()` use to count and to calculate proportions. You will use it all through the data analysis part.
- The columns of a **data frame** are vectors: everything in this chapter holds for each column of a table.

## What is still missing

You can now work with all the boxes at once. But what if you only want some of them: the passing grades, the third element or everything except the first? For that you need **indices**.

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   x <- c(2, 4, 6)
   x * c(1, 10, 100)
   ```

2. **Recycling by hand.** What does `1:6 * c(1, -1)` give? Is there a warning?

3. **Mixed types.** What do `c(1, "2", 3)` and `sum(c(TRUE, FALSE, TRUE, TRUE))` return?

4. **The VAT.** With `prices <- c(10, 25.5, 8)`, write a single line that gives the prices with 21% VAT, the sales tax in Spain.

5. **The proportion.** With `grades <- c(4.2, 7, 3.5, 8)`, calculate in one line what proportion of students passed (grade ≥ 5), without the extra half point.

:::{div}
:class: afondo
6. **Two names.** Predict what the last two lines print and explain at what moment the vector is copied.

   ```r
   a <- 1:3
   b <- a
   a[2] <- 10L
   a
   b
   ```
:::

## Answers

1. `2 40 600`. Both vectors have the same length: they are multiplied box by box.
2. `1 -2 3 -4 5 -6`. There is no warning, because 6 is a multiple of 2.
3. `"1" "2" "3"`: the text wins and the numbers become text. And `3`, because each `TRUE` counts as 1.
4. `prices * 1.21`, which gives `12.100 30.855 9.680`.
5. `mean(grades >= 5)`, which gives `0.5`: 2 out of 4 pass.

:::{div}
:class: afondo
6. `a` is `1 10 3` and `b` is `1 2 3`. After `b <- a`, both names see the same vector. The copy is made at `a[2] <- 10L`, when one of the two is modified, and from that moment on each has its own.
:::
