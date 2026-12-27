---
title: "Lists: a container for everything"
subtitle: Pieces of different types, together and with names
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In the school office, each student has a folder. There is a bit of everything inside: a sheet with their name, the report card with the grades for the three terms, a paper that says whether they are repeating the year and, sometimes, another, smaller folder with their absence notes. Each thing is of a different type, but they all go together, and each has its label, so you can find it without emptying the folder.

## The question

A vector stores a single type of data. If you use `c()` to put together a name, some grades and a `FALSE`, R turns everything into text (chapter 2). How do you store a student's record, with its pieces of different types, without mixing them up?

## The idea

A **list** is a row of boxes like a vector, with one difference: **each box can hold anything**. A string, a vector of numbers, a factor, a function, and even another list. You create it with `list()`, and you normally give each element a name:

```r
student <- list(name = "Marta", grades = c(7, 8.5, 6), repeating = FALSE)
```

You get an element with `$` and its name, `student$grades`, or with double brackets, `student[["grades"]]`.

:::{important} One bracket or two
`student["grades"]`, with single brackets, returns **another list** with that element inside: it is the small folder with the report card in it. `student[["grades"]]`, with double brackets, returns **what is inside**: the report card itself, the vector of grades. To work with the contents you almost always want double brackets, or `$`.
:::

## Building it

### 1 · Creating a list and getting its pieces

```{code-cell} r
student <- list(name = "Marta", grades = c(7, 8.5, 6), repeating = FALSE)
str(student)
student$name
student[["grades"]]
student$grades[2]
```

`str()`, for *structure*, is the best way to look at a list. It gives one line per element, with its name, its type and its contents: `$ name     : chr "Marta"`, `$ grades   : num [1:3] 7 8.5 6` and `$ repeating: logi FALSE`.

`student$name` gives `"Marta"`, and `student[["grades"]]` gives the vector `7.0 8.5 6.0`. Since what comes out is a normal vector, it can take its own brackets: `student$grades[2]` is the second grade, `8.5`.

### 2 · Single brackets versus double

:::{tip} Predict
What type of data is `a`? And `b`? Which of the two could you pass to `mean()` to calculate the mean?
:::

```{code-cell} r
student <- list(name = "Marta", grades = c(7, 8.5, 6), repeating = FALSE)
a <- student["grades"]
b <- student[["grades"]]
student$grades[2] <- 9
student$group <- "1B"
student$repeating <- NULL
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The student's folder","etiqueta":"list · [ ] and [[ ]]","idea":"Each element of the list is a box with its name. a is a list with just one box inside; b is the vector of grades, without a box. Then the list changes one grade, gains one element and loses another."},"archivo":"datos/trazas/07-lists-1.json"}
```

In memory you can see the difference: `a` is a **list** with one element, `$grades`, and `b` is directly a `numeric` vector of length 3. That is why `mean(b)` gives 7.17, while `mean(a)` gives `NA` and a warning: “argument is not numeric or logical: returning NA”. You have given `mean()` a folder, not the grades.

The last three lines show how to change a list:

- **change** a piece: `student$grades[2] <- 9` changes the second grade inside the list;
- **add** a piece: just give a value to a new name, `student$group <- "1B"`;
- **remove** a piece: assign `NULL` to it, `student$repeating <- NULL`.

The list ends up with three elements, `name`, `grades` and `group`.

### 3 · Lists inside lists

A list can hold other lists. That is how you represent a whole class: a list with one record per student. This is the key program of the chapter. It goes through the class and calculates each student's average.

```{code-cell} r
students <- list(
  list(name = "Marta", grades = c(7, 8.5, 6)),
  list(name = "Pau", grades = c(4, 5.5, 3)),
  list(name = "Sara", grades = c(9, 9.5, 10))
)
averages <- numeric(length(students))
for (i in seq_along(students)) {
  averages[i] <- mean(students[[i]]$grades)
}
averages
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A class in a list","etiqueta":"nested lists","idea":"students is a list of three lists, one per student. On each pass, students[[i]] gets a student's whole record, and $grades, their vector of grades. The pointer goes along averages.","foco":"averages","puntero":"i","columnas":["i","students[[i]]$name","averages[i]"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/07-lists-2.json"}
```

The boxes are read from the outside in: `students[[2]]` is Pau's record, `students[[2]]$grades` is his vector of grades and `students[[2]]$grades[1]` is his first grade, the 4. In the trace, each pass gets one record and writes down its average: `7.166667 4.166667 9.500000`.

The lists in the class have no name, only a position. That is why the memory shows them as `[[1]]`, `[[2]]` and `[[3]]`, just as R does.

### 4 · A function that returns several things

A function returns a single value. If you need it to return several results, you put them together in a list:

```{code-cell} r
statistics <- function(x) {
  list(mean = mean(x), range = range(x))
}
e <- statistics(c(4, 8, 6))
e$mean
e$range
```

`e$mean` gives `6`, and `e$range` gives `4 8`, the lowest grade and the highest. Many R functions do the same. For example, the result of a statistical model is a list with the coefficients, the residuals and everything else, each under its own name.

:::{div}
:class: afondo
### 5 · What you should know about lists

**A list is also a vector.** `is.vector(student)` gives `TRUE`. R distinguishes between **atomic** vectors (numbers, text, logical values), with a single type, and **recursive** vectors, lists, which can contain other vectors. That is why `length()`, names and brackets work the same way in both.

**Flattening a list.** `unlist()` takes the boxes apart and puts everything together in an atomic vector. Since a vector only accepts one type, everything becomes the most general one. `unlist(list(a = 1, b = "x", c = TRUE))` gives three strings: `"1" "x" "TRUE"`.

**A name that doesn't exist.** In a list, `l[["z"]]` gives `NULL` if there is no element `z`, without an error. So does `l$z`, with one exception: `$` accepts partial names, and if `l` is `list(zeta = 1)`, `l$z` gives 1. In an atomic vector with names, `x[["z"]]` does give an error: “subscript out of bounds”. A silent `NULL` can hide a typo in the name, so it is worth checking, for example with `"z" %in% names(l)`.

**Really storing a `NULL`.** Since `l$b <- NULL` deletes the element, to make the list store a `NULL` you have to wrap it: `l["b"] <- list(NULL)`. The element is still there, with `NULL` inside.
:::

:::{admonition} The same idea in three languages
:class: seealso
A student's record, with names:

| R | Python | Julia |
|---|---|---|
| `list(name = "Marta", grades = c(7, 8.5))` | `{"name": "Marta", "grades": [7, 8.5]}` | `(name = "Marta", grades = [7, 8.5])` |
| `student$name` | `student["name"]` | `student.name` |

An R list plays two parts at once that Python keeps separate: the list by position (`list`) and the dictionary by name (`dict`). In Julia, the closest thing is the named tuple, which can't be modified, or the dictionary (`Dict`).
:::

## Connections

- A **data frame**, R's data table, is a list of columns that all have the same length. Everything in this chapter holds for it: `data$age` gets a column.
- `lapply()` and `sapply()` apply a function to each element of a list. `sapply(students, function(a) a$name)` gives the three names without writing the loop. They will come back with functional programming in part IV.
- Data that comes from the internet in **JSON** format is read in R as lists inside lists.

## What is still missing

Now we want the grades of the whole class in the three terms. It works with a list of students, but to calculate the mean of the second term you have to go into each record, one by one. That data is all of the same type and forms a rectangle: one row per student and one column per term. You need a structure that understands rows and columns: [**matrices**](08-matrices.md).

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   l <- list(a = 1:3, b = "hello")
   length(l)
   l$a[2]
   ```

2. **Your record.** Create a list `me` with your name, the year you were born and a vector with three subjects you like. Look at it with `str()` and get the second subject in a single line.

3. **Single or double brackets.** With the `l` from exercise 1, what do `class(l["a"])` and `class(l[["a"]])` give?

4. **Adding and removing.** With the same `l`, run `l$c <- TRUE` and then `l$b <- NULL`. What does `names(l)` give?

5. **Inside the class.** With the `students` list from the key program, what does `students[[3]]$grades[1]` give? Write the line that gives the name of the second student.

6. **Several results.** With the `statistics()` function from section 4, what does `statistics(c(10, 2, 7))$range` give? Add an element `n`, with the number of grades, to the list it returns.

:::{div}
:class: afondo
7. **Flattening.** What does `unlist(list(a = 1, b = "x", c = TRUE))` give? What type is it?

8. **The missing name.** With `x <- c(a = 1)` and `l2 <- list(a = 1)`, what do `x[["z"]]` and `l2[["z"]]` give?
:::

## Answers

1. `2`, because the list has two elements, even though the first one is a vector of three. And `2`, the second number of `1:3`.
2. For example, `me <- list(name = "Lucía", born = 2009, subjects = c("Physics", "Music", "History"))`. The second subject is `me$subjects[2]`.
3. `"list"`, because single brackets return another list, and `"integer"`, because double brackets return the vector `1:3`.
4. `"a" "c"`: `c` is added and `b` is removed.
5. `9`, Sara's first grade. The name of the second student is `students[[2]]$name`, which gives `"Pau"`.
6. `2 10`. With `list(mean = mean(x), range = range(x), n = length(x))`, `statistics(c(10, 2, 7))$n` gives `3`.

:::{div}
:class: afondo
7. `"1" "x" "TRUE"`, with the names `a`, `b` and `c`. It is a text vector: when everything is put together, the most general type wins.
8. `x[["z"]]` gives the error “subscript out of bounds”. `l2[["z"]]` gives `NULL`, without an error.
:::
