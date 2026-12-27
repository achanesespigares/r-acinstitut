---
title: "Indexing and filters: choosing boxes"
subtitle: Asking a vector only for what you care about
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

The teacher from the previous chapter has already given the whole class half a point more. Now she wants to write to the students who are still failing. In the spreadsheet she doesn't run her finger down the column: she sets a filter, picks “less than 5”, and the sheet shows her only those rows.

## The question

With vectors we can work with all the boxes at once. But often only some of them matter: the third grade, all of them except the first, Marta's grade or the failing grades. How do you ask R for part of a vector?

## The idea

In square brackets, after the name of the vector, you write **which boxes you want**: `grades[...]`. R understands three ways of saying it:

- with **positions**, counting from 1: `grades[3]` is the third box, and a negative number takes boxes away instead of picking them;
- with **names**, if the boxes have them: `grades["Marta"]`;
- with a **logical** vector, a `TRUE` for each box you want and a `FALSE` for each one you don't: `grades[grades < 5]`. This is a **filter**.

:::{important} What comes out of the brackets is another vector
Whether you ask for one box or twenty, `grades[...]` returns a new vector with the boxes you chose, in the order in which you asked for them. The original vector doesn't change.
:::

## Building it

### 1 · Indexing by position

A number in brackets is a position. A vector of numbers is several positions, in any order you like, and they can be repeated. A negative number does the opposite: it **takes away** that box and returns all the others.

```{code-cell} r
grades <- c(4.2, 7, 3.5, 8, 5)
grades[3]
grades[c(1, 3)]
grades[2:4]
grades[-1]
grades[-c(1, 2)]
grades[c(1, 1, 2)]
```

`grades[3]` gives `3.5`, and `grades[c(1, 3)]` gives `4.2 3.5`. `grades[2:4]` gives boxes 2 to 4: `7.0 3.5 8.0`. `grades[-1]` gives all of them except the first, `7.0 3.5 8.0 5.0`, and `grades[-c(1, 2)]` all of them except the first two, `3.5 8.0 5.0`. Asking for a box twice repeats it: `grades[c(1, 1, 2)]` gives `4.2 4.2 7.0`.

What you can't do is mix positive and negative positions. `grades[c(-1, 2)]` gives an error: “only 0's may be mixed with negative subscripts”. R doesn't know whether you are asking it to pick or to take away.

There is no shortcut for the last box: `grades[length(grades)]` gives `5`, because `length(grades)` is 5.

### 2 · Indexing by name

The boxes of a vector can have names. You set them with `names()`, and from then on R shows each name above its value.

```{code-cell} r
grades <- c(4.2, 7, 3.5, 8, 5)
names(grades) <- c("Ana", "Luis", "Marta", "Pau", "Sara")
grades
grades["Marta"]
grades[c("Ana", "Pau")]
```

`grades["Marta"]` gives `3.5` with its name above it, and `grades[c("Ana", "Pau")]` gives `4.2 8.0`. A name is clearer than a position: `grades["Marta"]` makes sense without counting boxes, and it still works if you change the order of the vector.

### 3 · Logical filters

This is where the two chapters meet. A comparison such as `grades < 5` gives a logical vector, with a `TRUE` or a `FALSE` per box (chapter 2). And a logical vector in brackets picks the boxes that have `TRUE`. That is why `grades[grades < 5]` reads “the grades that are less than 5”.

:::{tip} Predict
`grades` is `4.2 7 3.5 8 5`. How many grades does `grades[grades >= 5]` give? Does the 5 get in?
:::

This is the star program of the chapter. It does by hand, with a loop, what R does on the inside in `grades[grades >= 5]`: first it builds the vector of `TRUE` and `FALSE`, box by box, and then it uses it to choose.

```{code-cell} r
grades <- c(4.2, 7, 3.5, 8, 5)
keep <- logical(length(grades))
for (i in seq_along(grades)) {
  keep[i] <- grades[i] >= 5
}
keep
grades[keep]
grades[grades >= 5]
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A filter, on the inside","etiqueta":"filter · on the inside","idea":"The pointer goes along keep. On each pass, one grade is compared with 5, and TRUE or FALSE is written down. At the end, grades[keep] is left with the boxes that have TRUE: the same thing grades[grades >= 5] gives in a single line.","foco":"keep","puntero":"i","columnas":["i","grades[i]","keep[i]"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/03-indexing-and-filters-1.json"}
```

`logical(length(grades))` creates a logical vector with 5 boxes, all `FALSE`, and the loop fills it in. At the end, `keep` is `FALSE TRUE FALSE TRUE TRUE` and `grades[keep]` gives `7 8 5`. The 5 gets in because the condition is `>=`.

Conditions are combined with `&` (and) and `|` (or), which also work box by box. And there are three functions that answer questions about a logical vector:

- `which()` says **in which positions** there is a `TRUE`;
- `any()` says whether there is **at least one** `TRUE`;
- `all()` says whether they are **all** `TRUE`.

```{code-cell} r
grades <- c(4.2, 7, 3.5, 8, 5)
grades[grades >= 5 & grades < 8]
which(grades < 5)
any(grades < 4)
all(grades >= 3.5)
```

`grades[grades >= 5 & grades < 8]` gives `7 5`: passing grades that don't reach 8. `which(grades < 5)` gives `1 3`, the positions of the failing grades. `any(grades < 4)` gives `TRUE`, because 3.5 is less than 4. And `all(grades >= 3.5)` gives `TRUE` too: no grade is below 3.5.

A filter can also **change** boxes. If you put the filter to the left of `<-`, the new value goes only to the chosen boxes: with `grades[grades < 5] <- 5`, anyone who had less than a 5 now has a 5, and the rest are left alone. The vector becomes `5 7 5 8 5`.

:::{div}
:class: afondo
### 4 · Boxes that don't exist and the `NA` values that sneak in

Asking for a box that doesn't exist gives no error: it gives `NA`, the missing value (chapter 1). With a `grades` of 5 boxes, `grades[10]` gives `NA`. And if you **store** something in a box that doesn't exist, R makes the vector longer and fills the gap with `NA`.

`NA` values also sneak into filters. If a grade is missing, `NA >= 5` is neither `TRUE` nor `FALSE`: it is `NA`, because R doesn't know what the grade is. And an `NA` in the brackets gives an `NA` box in the result.

```{code-cell} r
x <- c(1, 2, 3)
x[10]
x[6] <- 9
x
y <- c(4.2, NA, 7, 3.5)
y >= 5
y[y >= 5]
y[which(y >= 5)]
y[!is.na(y) & y >= 5]
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The gap is filled with NA","etiqueta":"in depth · NA","idea":"When something is stored in x[6] and the vector has 3 boxes, R makes it 6 boxes long and fills boxes 4 and 5 with NA. Then the NA in y goes through the filter y >= 5 and shows up in the result."},"archivo":"datos/trazas/03-indexing-and-filters-2.json"}
```

`x[10]` gives `NA`. After `x[6] <- 9`, `x` is `1 2 3 NA NA 9`. In the filter, `y >= 5` gives `FALSE NA TRUE FALSE`, and `y[y >= 5]` gives `NA 7`: the missing grade has sneaked in. There are two ways to avoid it:

- `which()` returns only the positions with `TRUE` and leaves the `NA` values out, so `y[which(y >= 5)]` gives `7`;
- `!is.na(y)` is `TRUE` where there is data, and combined with `&` it also gives `7`.

One last detail: a logical index shorter than the vector **is recycled**, as in chapter 2. `grades[c(TRUE, FALSE)]` doesn't give just the first grade: it gives boxes 1, 3 and 5, because `TRUE FALSE` is repeated until it covers the 5 boxes. Here R gives no warning, not even when the length is not a multiple.
:::

:::{admonition} The same idea in three languages
:class: seealso
The first box, the last one and all of them except the first:

| | R | Python | Julia |
|---|---|---|---|
| First | `x[1]` | `x[0]` | `x[1]` |
| Last | `x[length(x)]` | `x[-1]` | `x[end]` |
| All except the first | `x[-1]` | `x[1:]` | `x[2:end]` |

R and Julia count from 1, as people do. Python counts from 0: its position says how many boxes come **before**. Watch out for `x[-1]`, which means different things in R and in Python: in R it takes away the first box, and in Python it is the last one.
:::

## Connections

- Filters are the basis of almost all data analysis: in part III, `filter()` from dplyr does the same as `grades[grades >= 5]`, but with the rows of a table.
- `which()`, `any()` and `all()` come back in the next chapter, inside the conditions of `if`.
- The names of the boxes are the seed of **lists** and of the columns of a data frame, which you also ask for by name.

## What is still missing

A filter chooses boxes, but the program always does the same thing with them. What if you want the program to take different paths: to write “pass” or “fail” depending on the grade, or to repeat something until a condition is met? For that you need to [**decide and repeat**](04-deciding-and-repeating.md).

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   x <- c(10, 20, 30, 40, 50)
   x[c(2, 4)]
   x[-c(2, 4)]
   ```

2. **The last and the second to last.** With `x <- c(10, 20, 30, 40, 50)`, write a line that gives the last two boxes and still works if the length of `x` changes.

3. **The temperatures.** With `temps <- c(12, 15, 9, 18, 21, 7)`, write a line that gives the temperatures above the mean, and another one that says in which positions they are.

4. **By name.** With `ages <- c(Ana = 17, Luis = 18, Marta = 16)`, what do `ages["Luis"]` and `ages[ages >= 17]` give?

5. **Is there any?** With `grades <- c(4.2, 7, 3.5, 8, 5)`, what do `any(grades == 10)` and `all(grades > 3)` give?

6. **The floor.** With `grades <- c(4.2, 7, 3.5, 8, 5)`, write a line that gives a 4 to anyone with less than a 4 and leaves the rest as they are. What is `grades` afterward?

:::{div}
:class: afondo
7. **The short index.** Predict what the last two lines give and explain why the first of the two gives no warning.

   ```r
   x <- c(10, 20, 30, 40, 50)
   x[c(FALSE, TRUE)]
   x[8]
   ```

8. **The hidden NA.** With `y <- c(6, NA, 3, 9)`, what do `y[y > 5]` and `sum(y > 5)` give? Fix both so that the `NA` doesn't get in the way.
:::

## Answers

1. `20 40`, boxes 2 and 4. And `10 30 50`, all of them except those two.
2. `x[c(length(x) - 1, length(x))]`, which gives `40 50`. `x[(length(x) - 1):length(x)]` works too.
3. `temps[temps > mean(temps)]` gives `15 18 21`, because the mean is 13.67. `which(temps > mean(temps))` gives `2 4 5`.
4. `ages["Luis"]` gives `18` with the name `Luis` above it. `ages[ages >= 17]` gives Ana and Luis: `17 18`.
5. `FALSE`, because nobody has a 10. And `TRUE`, because the lowest grade is 3.5.
6. `grades[grades < 4] <- 4`. Only the 3.5 changes, and `grades` becomes `4.2 7.0 4.0 8.0 5.0`.

:::{div}
:class: afondo
7. `20 40`: `FALSE TRUE` is recycled into `FALSE TRUE FALSE TRUE FALSE` and picks the even boxes. With logical indices, R recycles without a warning even though 5 is not a multiple of 2. `x[8]` gives `NA`, because box 8 doesn't exist.
8. `y[y > 5]` gives `6 NA 9`, and `sum(y > 5)` gives `NA`. Fixed: `y[which(y > 5)]` gives `6 9`, and `sum(y > 5, na.rm = TRUE)` gives `2`.
:::
