---
title: "Matrices and arrays: data in rows and columns"
subtitle: A vector that knows it is a rectangle
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

The homeroom teacher has the grades of the class in a spreadsheet: one row per student and one column per term. To find out how the second term went, she selects that column and calculates the mean. To find out how a student is doing, she does the same with their row. The rows and the columns are not decoration: they are the way to ask questions.

## The question

In the previous chapter we stored the class as a list of records. To calculate the mean of the second term, we had to go into each record, one by one. But this data is all numbers, and it forms a perfect rectangle. Can R understand it as rows and columns, and answer questions by rows or by columns without loops?

## The idea

A **matrix** is a vector with **dimensions**: the number of rows and the number of columns. Like a vector, it stores a single type of data. You create it with `matrix()`, and you point to each box with two indices, first the row and then the column:

- `grades[2, 3]` is the box in row 2 and column 3;
- `grades[2, ]`, with the column left empty, is the whole of row 2;
- `grades[, 3]`, with the row left empty, is the whole of column 3.

An **array** is the same thing with more dimensions. One with three dimensions is a stack of matrices of the same size, one on top of another, like the sheets of a spreadsheet file.

:::{important} R fills by columns
`matrix(1:6, nrow = 2)` places the numbers from top to bottom and from left to right: it fills column 1 first, then column 2. That is the order in which R stores the values in memory. If your data comes by rows, add `byrow = TRUE`.
:::

## Building it

### 1 · Creating a matrix

```{code-cell} r
matrix(1:6, nrow = 2)
matrix(1:6, nrow = 2, byrow = TRUE)
grades <- matrix(c(7, 4, 9, 8.5, 5.5, 9.5, 6, 3, 10), nrow = 3,
                 dimnames = list(c("Marta", "Pau", "Sara"), c("1st", "2nd", "3rd")))
grades
dim(grades)
```

The first matrix has `1 3 5` in the top row and `2 4 6` in the bottom one: it was filled by columns. With `byrow = TRUE`, the rows are `1 2 3` and `4 5 6`.

In `grades`, the nine numbers go by columns: first the three grades for the 1st term, then those for the 2nd and finally those for the 3rd. `dimnames` gives names to the rows and the columns, and R uses them when it shows the matrix. `dim(grades)` gives `3 3`: three rows and three columns.

### 2 · Choosing rows, columns and boxes

The brackets of a matrix have two slots, separated by a comma. Everything from chapter 3 works in each slot: positions, names and logical filters.

```{code-cell} r
grades <- matrix(c(7, 4, 9, 8.5, 5.5, 9.5, 6, 3, 10), nrow = 3,
                 dimnames = list(c("Marta", "Pau", "Sara"), c("1st", "2nd", "3rd")))
grades[2, 3]
grades["Pau", ]
grades[, "2nd"]
grades[grades < 5]
```

`grades[2, 3]` gives `3`, Pau's grade in the 3rd term. `grades["Pau", ]` gives his whole row, `4.0 5.5 3.0`, and `grades[, "2nd"]` gives the column for the second term, `8.5 5.5 9.5`, each grade with its student's name.

A logical filter without a comma treats the matrix as the vector it is on the inside: `grades[grades < 5]` gives `4 3`, the two failing grades, in the order in which R stores the boxes, by columns.

### 3 · The mean of each term, step by step

This is the key program of the chapter. It calculates the mean of each column by hand with two loops, one inside the other: the outer one goes through the columns, and the inner one through the rows of each column. `seq_len(n)` gives the numbers from 1 to `n`, like `seq_along()`, but you give it a number, not a vector.

:::{tip} Predict
In what order does the program visit the nine boxes: row by row or column by column? How many times does the line `total <- total + grades[i, j]` run?
:::

```{code-cell} r
grades <- matrix(c(7, 4, 9, 8.5, 5.5, 9.5, 6, 3, 10), nrow = 3,
                 dimnames = list(c("Marta", "Pau", "Sara"), c("1st", "2nd", "3rd")))
averages <- numeric(ncol(grades))
for (j in seq_len(ncol(grades))) {
  total <- 0
  for (i in seq_len(nrow(grades))) {
    total <- total + grades[i, j]
  }
  averages[j] <- total / nrow(grades)
}
averages
colMeans(grades)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Column by column","etiqueta":"matrix · double loop","idea":"The marked box is grades[i, j]. The outer loop fixes column j; the inner one goes down its rows, adding. When each column is done, its mean goes to averages[j].","foco":"grades","puntero":["i","j"]},"archivo":"datos/trazas/08-matrices-1.json"}
```

The program goes through the matrix **column by column**: for each `j`, the inner loop goes down the three rows. The sum runs 3 × 3 = **9 times**, once per box. At the end, `averages` is `6.666667 7.833333 6.333333`, the same as `colMeans(grades)`, which does all this in one line and also keeps the names of the columns.

### 4 · Calculating with matrices

The operations for vectors work on matrices box by box: `grades + 0.5` raises all nine grades by half a point. There are also functions that work by rows or by columns:

```{code-cell} r
grades <- matrix(c(7, 4, 9, 8.5, 5.5, 9.5, 6, 3, 10), nrow = 3,
                 dimnames = list(c("Marta", "Pau", "Sara"), c("1st", "2nd", "3rd")))
rowMeans(grades)
apply(grades, 2, max)
t(grades)
```

- `rowMeans()` and `colMeans()` give the mean of each row and of each column, and `rowSums()` and `colSums()` give the sums. `rowMeans(grades)` gives each student's mean: `7.166667 4.166667 9.500000`.
- `apply(matrix, margin, function)` applies any function to each row (margin 1) or to each column (margin 2). `apply(grades, 2, max)` gives the highest grade in each term: `9.0 9.5 10.0`.
- `t()` transposes the matrix: the rows become columns.

In mathematics, the product of matrices is not done box by box. For the matrix product, R has its own operator, `%*%`. With `A <- matrix(c(1, 2, 3, 4), nrow = 2)`, `A * A` gives `1 9` and `4 16`, each box squared, while `A %*% A` gives the matrix product: `7 15` and `10 22`.

::::{div}
:class: afondo
### 5 · What lies beneath a matrix

**A matrix is a vector with an attribute.** If you give a vector dimensions, it becomes a matrix, without copying anything:

```r
v <- 1:6
dim(v) <- c(3, 2)    # now v is a matrix with 3 rows and 2 columns: 1 2 3 and 4 5 6 by columns
```

That is why a logical filter returns a vector, and why R fills by columns: it is the order of the boxes in memory. The box `[i, j]` is element `i + (j - 1) · rows` of the vector.

**Dimensions that get lost.** If your choice leaves a single row or a single column, R drops the dimensions and returns a vector: `dim(m[1, ])` gives `NULL`. That is almost always convenient, but inside a function it can break code that expects a matrix. With `drop = FALSE` they are kept: `dim(m[1, , drop = FALSE])` gives `1 3`.

**Three-dimensional arrays.** You create an array with `array()` and its vector of dimensions. One that is 2 × 3 × 2 is a stack of two 2 × 3 matrices, and each box has three indices: row, column and layer.

:::{tip} Predict
In `array(1:12, dim = c(2, 3, 2))`, which number ends up in box `[2, 3, 1]`?
:::

```{code-cell} r
a <- array(1:12, dim = c(2, 3, 2))
a[2, 3, 1]
a[2, 3, 2]
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Two layers","etiqueta":"in depth · array","idea":"The 12 numbers first fill the columns of layer 1 and then those of layer 2. Each box has three indices: row, column and layer."},"archivo":"datos/trazas/08-matrices-2.json"}
```

`a[2, 3, 1]` gives `6`, and `a[2, 3, 2]` gives `12`: the same position in the second layer. Arrays show up, for example, with grades by student, term and subject, or with color images, which have one layer per color (red, green and blue).
::::

:::{admonition} The same idea in three languages
:class: seealso
| | R | Python (NumPy) | Julia |
|---|---|---|---|
| Create | `matrix(1:6, nrow = 2)` | `np.array([[1, 3, 5], [2, 4, 6]])` | `[1 3 5; 2 4 6]` |
| The box in row 2 and column 3 | `m[2, 3]` | `m[1, 2]` | `m[2, 3]` |
| Matrix product | `A %*% B` | `A @ B` | `A * B` |

R and Julia store matrices by columns and count from 1. NumPy stores them by rows and counts from 0. Watch out for the product: in Julia, `*` between matrices is the matrix product, and to multiply box by box you write `.*`. In R it is the other way around: `*` is box by box, and the matrix product is `%*%`.
:::

## Connections

- R's **linear algebra** works with matrices: `solve()` solves systems of equations, and the regression models in part III are calculated internally with matrix products.
- A grayscale **image** is a matrix of numbers, one per pixel. With `apply()` and logical filters you can retouch images.
- `apply()` is the first of the family of functions that apply another function piece by piece. It will come back with functional programming in part IV.

## What is still missing

A matrix stores a single type of data. Try adding to `grades` a column with each student's group: `cbind(grades, c("A", "B", "A"))`. The grades turn into text, `"7"`, `"8.5"`, and you can no longer calculate any mean. A real data table has columns of different types: the name is text, the group is a category and the grades are numbers. You need a table where each column has its own type: the [**data frame**](09-data-frames.md).

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   m <- matrix(1:6, nrow = 2)
   m[2, 3]
   m[, 2]
   ```

2. **By rows.** What does `matrix(1:6, nrow = 2, byrow = TRUE)` look like? Write its two rows.

3. **Each student's mean.** With the chapter's `grades` matrix, calculate each student's mean in one line.

4. **Who failed?** Write a line that gives the names of the students who failed the 3rd term.

5. **Half a point in the 2nd.** Raise every student's grade by half a point in the 2nd term only, by changing the `grades` matrix.

6. **Two products.** With `A <- matrix(c(1, 2, 3, 4), nrow = 2)`, calculate `A * A` and `A %*% A` by hand, and check it in R.

:::{div}
:class: afondo
7. **A vector that folds.** What matrix do you get after `v <- 1:6` and `dim(v) <- c(3, 2)`?

8. **The row that loses its shape.** With `m <- matrix(1:6, nrow = 2)`, what do `dim(m[1, ])` and `dim(m[1, , drop = FALSE])` give?
:::

## Answers

1. `6`: row 2 of column 3. And `3 4`, column 2.
2. The first row is `1 2 3` and the second is `4 5 6`.
3. `rowMeans(grades)`, which gives Marta 7.166667, Pau 4.166667 and Sara 9.5.
4. `names(which(grades[, "3rd"] < 5))`, which gives `"Pau"`.
5. `grades[, "2nd"] <- grades[, "2nd"] + 0.5`. The column for the 2nd term becomes `9 6 10`.
6. `A` has the rows `1 3` and `2 4`. `A * A` gives the rows `1 9` and `4 16`. `A %*% A` gives the rows `7 15` and `10 22`: for example, the 7 is 1 · 1 + 3 · 2.

:::{div}
:class: afondo
7. A matrix with 3 rows and 2 columns, filled by columns: the rows are `1 4`, `2 5` and `3 6`.
8. `dim(m[1, ])` gives `NULL`, because the lone row becomes a vector. `dim(m[1, , drop = FALSE])` gives `1 3`: it is still a matrix, with one row and three columns.
:::
