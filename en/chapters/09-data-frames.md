---
title: "Data frames: the data table"
subtitle: Rows that are cases, columns that are variables
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

The school office's spreadsheet has one row per student and one column per piece of data: the name, the group, the final grade. Each column has its type (the names are text, the grades are numbers), but they all have the same number of boxes, because each row is a person. With that sheet you can filter for the students who passed, sort them from the highest grade to the lowest and calculate the mean of each group.

## The question

A matrix can't mix types: when we added a text column to it, all the grades turned into text. A list does accept different types, but it knows nothing about rows. Is there a structure with the best of both: columns of different types, and rows you can choose as in a matrix?

## The idea

A **data frame** is R's data table. On the inside it is a **list of columns**, and each column is a vector (or a factor) with its own type. The only condition is that all the columns have the same length, which is the number of rows. Each row is a case (a student) and each column is a variable (their grade).

Since it is a list, you get a column with `$`: `students$grade`. Since it has rows and columns, it also accepts the two indices of a matrix: `students[2, "grade"]`.

:::{important} A row is a case; a column is a variable
This way of organizing data is called **tidy data**. Almost all data analysis with R, from charts to models, assumes that the data has this shape.
:::

## Building it

### 1 · Creating a data frame and looking at it

`data.frame()` takes the columns with their names, just like `list()`:

```{code-cell} r
students <- data.frame(
  name = c("Marta", "Pau", "Sara", "Joan"),
  group = factor(c("A", "B", "A", "B")),
  grade = c(7.2, 4.1, 9.5, 5.8)
)
students
str(students)
summary(students)
```

R shows the table with the name of each row on the left (for now, `1`, `2`, `3` and `4`). `str()` gives one line per column with its type: `chr` for the name, `Factor w/ 2 levels` for the group and `num` for the grade. `summary()` summarizes each column according to its type: the levels with their counts for the factor, and the minimum, the mean, the median and the maximum for the numbers. The mean of the class is `6.650`.

Other functions for looking at a table: `nrow()` and `ncol()` give the number of rows and of columns, `names()` gives the names of the columns, and `head()` shows the first rows, which is very useful when the table has thousands.

### 2 · Working with a table

:::{tip} Predict
After we filter for the students who passed, what names will the rows of `passing` have: `1 2 3`, or the ones they had in `students`? Which row will come first in `ranking`?
:::

```{code-cell} r
students <- data.frame(
  name = c("Marta", "Pau", "Sara", "Joan"),
  group = factor(c("A", "B", "A", "B")),
  grade = c(7.2, 4.1, 9.5, 5.8)
)
students$passed <- students$grade >= 5
passing <- students[students$passed, ]
ranking <- students[order(students$grade, decreasing = TRUE), ]
mean(students$grade)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Three operations with a table","etiqueta":"data frame","idea":"Each column has its type below its name. First the table gains a logical column; then a filter keeps three rows, and order() puts the rows in a new order. Look at the names of the rows: they travel with them."},"archivo":"datos/trazas/09-data-frames-1.json"}
```

This is the key program of the chapter. In four lines it does the three basic operations with a table:

- **Adding a column.** `students$passed <- students$grade >= 5` creates a logical column from another one. It is the vectorization from chapter 2, applied to a whole column.
- **Filtering rows.** `students[students$passed, ]` is a logical filter from chapter 3, placed in the slot for the rows. The slot for the columns is left empty: all of them. Marta, Sara and Joan are left.
- **Sorting rows.** `order()` gives the positions of the rows in the order you ask for; placed in the slot for the rows, they put the table in a new order. Sara comes first, with her 9.5.

The rows **keep their original names**: in `passing` they are called `1`, `3` and `4`, and in `ranking`, `3`, `1`, `4` and `2`. That way you always know which row of the original table each one comes from.

To choose rows and columns at the same time, you fill both slots: `students[students$group == "A", c("name", "grade")]` gives the name and the grade of Marta and Sara. And to remove a column, as in a list: `students$passed <- NULL`.

### 3 · Summarizing by group

A very common question is “what is the mean of each group?”. Underneath, there are three steps: **split** the table by group, **calculate** on each piece and **combine** the results. This program does them by hand, with a loop over the levels of the group:

```{code-cell} r
students <- data.frame(
  name = c("Marta", "Pau", "Sara", "Joan"),
  group = factor(c("A", "B", "A", "B")),
  grade = c(7.2, 4.1, 9.5, 5.8)
)
averages <- numeric(nlevels(students$group))
names(averages) <- levels(students$group)
for (g in levels(students$group)) {
  averages[g] <- mean(students$grade[students$group == g])
}
averages
tapply(students$grade, students$group, mean)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The mean of each group","etiqueta":"split · calculate · combine","idea":"On each pass, g is a group. The filter students$group == g keeps the grades of that group, mean() summarizes them in one number, and the result is stored in averages[g], by its name.","columnas":["g","students$grade[students$group == g]","averages[g]"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/09-data-frames-2.json"}
```

On the pass for group A, the filter keeps 7.2 and 9.5, and their mean is 8.35. On the one for B, it keeps 4.1 and 5.8, which give 4.95. `tapply(students$grade, students$group, mean)` does the three steps in one line and gives the same: `A 8.35` and `B 4.95`.

Two other ways of summarizing by group:

- `aggregate(grade ~ group, data = students, FUN = mean)` returns the result as another table, with one row per group. The formula `grade ~ group` reads “the grade by group”.
- `table(students$group, students$passed)` counts how many there are of each combination. In group A, the 2 students pass; in B, 1 out of 2.

::::{div}
:class: afondo
### 4 · A data frame is a list

`is.list(students)` gives `TRUE`, and `length(students)` gives the number of **columns**, not of rows. That is why everything about lists works with the columns: `students[[3]]` is the vector of grades, and `students[3]`, with single brackets, is another data frame with just that column.

**The column that loses its shape.** With two slots, the same thing happens as in matrices: `students[, 3]` returns a vector, not a table, because only one column is left. With `students[, 3, drop = FALSE]`, or with `students[3]`, it is still a data frame.

**Columns of the same length.** `data.frame(a = 1:3, b = 1:2)` gives an error: “arguments imply differing number of rows: 3, 2”. But `data.frame(a = 1:4, b = 1:2)` works, and silently: 4 is a multiple of 2, so `b` is recycled into `1 2 1 2`, as in chapter 2.

**`subset()`.** To filter rows and choose columns without repeating the name of the table, there is `subset(students, grade >= 5, select = c(name, grade))`. Inside `subset()`, `grade` refers to the column of `students`. It is convenient for working in the console. In part III, dplyr will take this idea much further.

:::{tip} To find out more
In part III you will meet the **tibble**, the modern version of the data frame, used by dplyr and the other tidyverse packages. On the inside it is a data frame with a few changes: it doesn't name the rows, it only recycles single values, and it shows the table in a more compact way.
:::
::::

:::{admonition} The same idea in three languages
:class: seealso
| | R | Python (pandas) | Julia (DataFrames) |
|---|---|---|---|
| Create | `data.frame(name = n, grade = x)` | `pd.DataFrame({"name": n, "grade": x})` | `DataFrame(name = n, grade = x)` |
| One column | `df$grade` | `df["grade"]` | `df.grade` |
| Filter rows | `df[df$grade >= 5, ]` | `df[df["grade"] >= 5]` | `df[df.grade .>= 5, :]` |

R has the data frame built in, from its origins in statistics. Python has it in the pandas package, which was inspired by R, and Julia in the DataFrames package. The idea is the same in all three: a table of columns, each with its own type.
:::

## Connections

- Part III begins by reading tables from files: `read.csv()` returns a data frame.
- **dplyr** turns the operations of this chapter into verbs: `mutate()` adds columns, `filter()` filters rows, `arrange()` sorts, and `group_by()` with `summarise()` summarizes by group.
- **ggplot2** draws from a data frame: each column can go to an axis, a color or a size.

## What is still missing

In a real table, the column of names is almost never clean: `"marta"`, `"MARTA"` and `"Marta "` (with a space at the end) are the same person, but `==` says they aren't. And sometimes you need more than comparing: the students whose name starts with M, or the last name that comes before the comma. For that you have to know how to work inside a string: [**strings**](10-strings.md).

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   df <- data.frame(x = 1:3, y = c("a", "b", "c"))
   nrow(df)
   df$y[2]
   ```

2. **Your movies.** Create a data frame with three movies you like and three columns: `title`, `year` and `rating` (from 1 to 10). Look at it with `str()`.

3. **Group A.** With the chapter's `students` table, write a line that gives the names of the students in group A.

4. **The final grade.** Add to `students` a column `final` with the grade plus half a point, without going over 10. Hint: `pmin(x, 10)` keeps, box by box, the smaller of the two.

5. **In alphabetical order.** Write a line that gives the names of the class in alphabetical order.

6. **The mean of each group.** Calculate the mean of each group with `tapply()` and with `aggregate()`. How do the two results differ?

:::{div}
:class: afondo
7. **A list in disguise.** With a freshly created `students` table, what do `length(students)`, `class(students[[3]])` and `class(students[3])` give?

8. **Uneven columns.** What happens with `data.frame(a = 1:3, b = 1:2)`? And with `data.frame(a = 1:4, b = 1:2)`?
:::

## Answers

1. `3`, because there are three rows. And `"b"`: `df$y` is a text vector, and `[2]` is its second element.
2. For example, `data.frame(title = c("Coco", "Up", "Wall-E"), year = c(2017, 2009, 2008), rating = c(9, 8, 8.5))`. `str()` gives `chr` for the title and `num` for the other two columns.
3. `students$name[students$group == "A"]`, which gives `"Marta" "Sara"`.
4. `students$final <- pmin(students$grade + 0.5, 10)`, which gives `7.7 4.6 10.0 6.3`: Sara's 9.5 doesn't go over 10.
5. `students$name[order(students$name)]` or `students[order(students$name), "name"]`, which give `"Joan" "Marta" "Pau" "Sara"`.
6. Both give A 8.35 and B 4.95. `tapply()` returns a vector with names; `aggregate()` returns a data frame with one column `group` and another `grade`.

:::{div}
:class: afondo
7. `3`, the number of columns. `"numeric"`, because `students[[3]]` is the vector of grades. And `"data.frame"`, because single brackets return another table with that column.
8. The first gives the error “arguments imply differing number of rows: 3, 2”. The second works: `b` is recycled into `1 2 1 2` because 4 is a multiple of 2.
:::
