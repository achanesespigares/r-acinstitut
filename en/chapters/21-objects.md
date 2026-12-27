---
title: "Objects: each thing knows how to behave"
subtitle: Classes, generic functions and methods
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

At a print shop, the “print” button is the same for everything. But a photo comes out on glossy paper and in full color, a text document comes out double-sided, and a spreadsheet comes out in landscape, with its grid. Whoever presses the button doesn't have to know how each thing is printed: each type of file brings its own way of being printed, and the printer looks it up.

## The question

In the previous chapter, each result was shown in its own way: a data frame as a table, a factor with its levels, a model with its formula and its coefficients. And `summary()` summed up the columns of a table, gave the table of coefficients of a model and counted the values in each level of a factor. It is always the same function. How does `print()` or `summary()` know what to do with each thing? And can you teach it to deal with something new, something we have made up ourselves?

## The idea

Any R value can carry **attributes**: data about the data, such as the names (`names`), the dimensions of a matrix (`dim`) or the levels of a factor (`levels`). One of them is special, the **class** (`class`): a label that says what type of object it is.

The most widely used object system in R is called **S3**, and it is based on two pieces:

- a **generic function**, such as `print()` or `summary()`, doesn't do the work itself: it looks at the class of its argument and calls the right function;
- a **method** is the function that does the work for one particular class, and its name is that of the generic, a dot and the class: `print.data.frame()`, `summary.lm()`, `print.factor()`.

This division of labor is called **dispatch**. If an object has no method for its class, the default method is used, `print.default()`. And since the class is only a label, anyone can create a new class and write its methods.

:::{important} S3 dispatch
When `print(x)` is called:

1. `print()` looks at `class(x)`. Let's say it is `"student"`.
2. It looks for a function called `print.student()`. If it finds it, it passes it `x`.
3. If `x` has several classes, `c("president", "student")`, it tries them in order: first `print.president()`, then `print.student()`.
4. If it finds no method, it uses `print.default()`.

`print()` has almost 200 methods in a freshly opened R session; `summary()`, more than 30. `methods(print)` shows them.
:::

## Building it

### 1 · A class of your own

This is the key program of the chapter. A **constructor** function, `student()`, makes objects of a new class: a list with the name and the grades, with the label `"student"`. Then we teach `print()` how to show them.

:::{tip} Predict
Line 7 has `ana` on its own, and R shows it with `print()`. Line 12 does the same, but after `print.student()` is defined. Will the same thing come out both times?
:::

```{code-cell} r
student <- function(name, grades) {
  obj <- list(name = name, grades = grades)
  class(obj) <- "student"
  obj
}
ana <- student("Ana", c(7, 8.5, 9))
ana
print.student <- function(x, ...) {
  cat("Student:", x$name, "· mean", round(mean(x$grades), 2), "\n")
  invisible(x)
}
ana
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Teaching print() a new class","etiqueta":"S3 · print","idea":"ana is a list with the class label student. The first time it is shown, print() finds no method for that class and shows it as a list. Once print.student() is defined, the same line calls that method."},"archivo":"datos/trazas/21-objects-1.json"}
```

- The constructor creates a list and puts the label on it with `class(obj) <- "student"`. In memory, `ana` is a list with two elements, with its **class** on top.
- The first time `ana` is written, R calls `print()`. There is no `print.student()`, so the default method is used: the console shows the whole list and, at the end, `attr(,"class")` and `"student"`.
- `print.student()` is a **method**: its name is that of the generic, a dot and the class. It receives the object as `x` (and `...`, which all `print()` methods accept) and writes a line with `cat()`.
- The second time `ana` is written, `print()` finds `print.student()` and passes it the work. Its frame opens in the viewer, and the console writes `Student: Ana · mean 8.17`.

The method ends with `invisible(x)`: it returns the object, as all `print()` methods do, but without showing it again. That way you can write `print(ana)` inside a pipe without breaking it.

### 2 · On the inside, it's all attributes

The R objects we already know are made in the same way: a base value, such as a vector or a list, with attributes on top. `attributes()` shows them all, and `unclass()` removes the class and lets you see what is underneath.

```{code-cell} r
level <- factor(c("fair", "good", "fair"))
attributes(level)
unclass(level)
tbl <- data.frame(x = 1:2, y = c("a", "b"))
attributes(tbl)
unclass(tbl)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"What lies beneath the class","etiqueta":"attributes · unclass","idea":"A factor is a vector of integers with two attributes, the levels and the class. A data frame is a list of columns with three attributes: the names, the class and the names of the rows. Without the class, print() no longer recognizes them."},"archivo":"datos/trazas/21-objects-2.json"}
```

- A **factor** (chapter 6) is a vector of integers, `1 2 1`, with two attributes: `levels`, the levels, and `class`, `"factor"`. Without the class, `unclass(level)` shows the codes with the levels attached: it was `print.factor()` that translated each code into its label.
- A **data frame** (chapter 9) is a list of columns with three attributes: `names`, the names of the columns; `class`, `"data.frame"`; and `row.names`, the names of the rows. Without the class, `unclass(tbl)` is printed as an ordinary list: it was `print.data.frame()` that drew it as a table.
- An `lm` **model** (chapter 18) is a list with `coefficients`, `residuals` and ten more elements, with the class `"lm"`. `print(model)` calls `print.lm()`, and `summary(model)` calls `summary.lm()`, which returns another object, of class `"summary.lm"`, with its own `print()`.

That is the answer to the question: `print()` and `summary()` know nothing about tables, factors or models. Each class brings its own methods, and the generic only dispatches.

### 3 · Generic functions

You write a new generic with `UseMethod()`: a one-line function that only dispatches. And you can add methods for a new class to the generics that already exist, such as `summary()`.

```{code-cell} r
student <- function(name, grades) {
  obj <- list(name = name, grades = grades)
  class(obj) <- "student"
  obj
}
greet <- function(x) UseMethod("greet")
greet.student <- function(x) paste("Hello,", x$name)
greet.default <- function(x) "Hello, stranger"
ana <- student("Ana", c(7, 8.5, 9))
greet(ana)
greet(42)
summary.student <- function(object, ...) {
  c(lowest = min(object$grades), average = mean(object$grades), highest = max(object$grades))
}
summary(ana)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Dispatching","etiqueta":"UseMethod","idea":"greet() only dispatches: it looks at the class of x and passes the work to the method. With ana it goes to greet.student(); with 42, which has no method of its own, to greet.default(). And summary(), which already existed, finds the new method, summary.student()."},"archivo":"datos/trazas/21-objects-3.json"}
```

- `greet <- function(x) UseMethod("greet")` creates a **generic**. `UseMethod("greet")` looks at the class of `x` and looks for `greet.<class>()`.
- `greet(ana)`: the class is `"student"`, so the work goes to `greet.student()`. In the viewer, the frame of `greet()` is left waiting while the method's frame works: `"Hello, Ana"`.
- `greet(42)`: the class of 42 is `"numeric"`, and there is no `greet.numeric()`. `greet.default()` is used: `"Hello, stranger"`. Without a default method, R would stop with an error telling you that there is no applicable method.
- `summary.student()` adds a method to a generic that already existed. `summary(ana)` finds it and returns the lowest, average and highest grades: 7, 8.17 and 9.

The arguments of a method have the same names as those of its generic: `x` in `print()`, `object` in `summary()`. With `args(summary)` you can see which name each one expects.

### 4 · Inheritance

An object can have **several classes**, from the most specific to the most general. If a class president is a student with something extra, their class can be `c("president", "student")`: whatever has no method of its own for presidents is handled as a student.

```{code-cell} r
student <- function(name, grades) {
  obj <- list(name = name, grades = grades)
  class(obj) <- "student"
  obj
}
print.student <- function(x, ...) {
  cat("Student:", x$name, "· mean", round(mean(x$grades), 2), "\n")
  invisible(x)
}
print.president <- function(x, ...) {
  cat("Class president\n")
  NextMethod()
}
pedro <- student("Pedro", c(6, 7))
class(pedro) <- c("president", class(pedro))
pedro
inherits(pedro, "student")
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A class president is also a student","etiqueta":"inheritance · NextMethod","idea":"pedro has two classes. print() finds print.president() first, which writes its line and, with NextMethod(), passes the work to the method of the next class, print.student()."},"archivo":"datos/trazas/21-objects-4.json"}
```

- `class(pedro) <- c("president", class(pedro))` gives `pedro` one more class, in front of the one it had: now it is `c("president", "student")`.
- When `pedro` is shown, `print()` tries the classes in order and finds `print.president()` first, which writes `Class president`.
- `NextMethod()` calls the **next method** in the list of classes, `print.student()`, with the same object: `Student: Pedro · mean 6.5`. That way the president doesn't repeat the student's work: it extends it.
- `inherits(pedro, "student")` asks whether `pedro` is a student, even if its first class is another one: `TRUE`. It is the right way to check a class; comparing `class(x) == "student"` would fail with `pedro`, because it would give two answers, `FALSE` and `TRUE`.

It is the same thing that happens with dplyr's tables: a tibble has the classes `c("tbl_df", "tbl", "data.frame")`. It has its own `print()`, which is more compact, but for everything else it is still a data frame.

::::{div}
:class: afondo
### 5 · Other object systems: S4 and R6

S3 is simple and flexible, but it doesn't check anything: anyone can put the class `"student"` on a number. R has two other systems for when you need more.

**R6: objects that aren't copied.** The R6 package creates objects similar to those in Python or Java: each object carries its fields and its methods inside, and you use them with `$`. The big difference from S3 is that they **aren't copied**, because internally they are environments (chapter 19).

```{code-cell} r
library(R6)
Counter <- R6Class("Counter", public = list(
  count = 0,
  add = function() {
    self$count <- self$count + 1
    invisible(self)
  }
))
c1 <- Counter$new()
c2 <- c1
c1$add()
c2$count
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"One object, two names","etiqueta":"in depth · R6","idea":"Counter$new() creates an object, no. 1. c2 <- c1 doesn't copy it: both names point to the same object. When c1$add() changes the count with self$, the change is seen in c2 too."},"archivo":"datos/trazas/21-objects-5.json"}
```

`R6Class()` defines the class, with one field, `count`, and one method, `add()`. Inside the method, `self` is the object itself, and `self$count <- self$count + 1` changes its field. `c2 <- c1` doesn't make a copy, as it would with a list: `c1` and `c2` are two names for the **same** object, no. 1. That is why, after `c1$add()`, `c2$count` is 1. If you really want a copy, you ask for it: `c2 <- c1$clone()`. Since `add()` returns `invisible(self)`, you can chain calls: `c1$add()$add()`.

R6 is useful for things that have a state and change over time: a connection to a database, a game in progress, the session of a Shiny app (part V).

**S4: classes with rules.** The S4 system, from the methods package, declares each class with its fields (*slots*) and their types, and it can check that an object is valid when it is created:

```r
setClass("Student", representation(name = "character", grades = "numeric"),
  validity = function(object) if (any(object@grades < 0 | object@grades > 10)) "grades go from 0 to 10" else TRUE)
eva <- new("Student", name = "Eva", grades = c(9, 10))
eva@name                                          # "Eva"
new("Student", name = "X", grades = 12)           # error: invalid class “Student” object: grades go from 0 to 10
setGeneric("average", function(x) standardGeneric("average"))
setMethod("average", "Student", function(x) mean(x@grades))
average(eva)                                      # 9.5
```

You read the fields with `@`, not with `$`; `new()` creates the objects and checks the types and the validity (the error ends with the sentence from `validity`); `setGeneric()` and `setMethod()` play the part of `UseMethod()` and of the S3 methods. S4 is used a lot in Bioconductor, the great collection of bioinformatics packages, where the objects are large and it is best if they can't be built wrong.

**The pattern of the three functions.** In S3, a well-made class usually has three functions: an internal constructor, which creates the object without asking questions (`new_student()`); a validator, which checks that it makes sense (that the grades are between 0 and 10); and a helper function for the user (`student()`), which calls the other two. That is what the tidyverse packages do with their own classes.
::::

:::{admonition} The same idea in three languages
:class: seealso
The class `student`, with its way of being shown. In R with S3, in Python and in Julia:

```r
student <- function(name, grades) structure(list(name = name, grades = grades), class = "student")
print.student <- function(x, ...) cat("Student:", x$name, "· mean", mean(x$grades), "\n")
```

```python
class Student:
    def __init__(self, name, grades):
        self.name, self.grades = name, grades
    def __repr__(self):
        return f"Student: {self.name} · mean {sum(self.grades) / len(self.grades)}"
```

```julia
struct Student
    name::String
    grades::Vector{Float64}
end
Base.show(io::IO, a::Student) = print(io, "Student: ", a.name, " · mean ", sum(a.grades) / length(a.grades))
```

In Python, methods belong to the **class**: you write them inside it and call them with a dot, `ana.method()`. In R with S3 and in Julia, methods belong to the **generic function**, `print()` or `show()`, and they are chosen according to the type of the argument. Julia takes the idea further: it chooses the method according to the type of **all** the arguments, not just the first one. It is called multiple dispatch, and it is the central idea of that language. R6, on the other hand, is close to Python's style.
:::

## Connections

- The **factors** from chapter 6, the **data frames** from chapter 9, the **dates** from chapter 11 and the **models** from chapter 18 are S3 objects: a vector or a list with a class and its methods.
- R6 objects are **environments** (chapter 19): that is why they aren't copied, and why `self` works the way it does.
- The packages we make in part V will **export** their methods, so that anyone who loads them can print and summarize their objects.
- dplyr's tibbles inherit from data.frame: they have their own `print()`, but everything else they do as a data frame.

## What is still missing

There is one object that prints something surprising. When you show a model, the first line is `Call:`, and below it appears the code we wrote, `lm(formula = body_mass_g ~ flipper_length_mm, data = penguins)`. The model remembers the code, not just the numbers. And in chapter 19 we left open how `filter()` receives `body_mass_g > threshold` without R trying to calculate it first. How can a function keep the code it is given, instead of its value? Can you store code in a variable, look inside it and change it before you run it? Writing code that works with code is [**metaprogramming**](22-metaprogramming.md).

## Exercises

1. **A better summary.** Change `summary.student()` so that it also returns how many grades the student has. Try it with `ana`.

2. **Temperatures.** Create an object `t1 <- structure(25, class = "celsius")` and write a `print.celsius()` that shows it as `25 °C`. What comes out when you write `t1` before defining the method?

3. **Underneath a factor.** What does `unclass(factor(c("b", "a", "b")))` return? Why don't the codes follow the order in which the letters appear?

4. **Who does the work?** An object has the class `c("b", "a")`, and only `greet.a()` exists. Which method is used in `greet(object)`? And if `greet.b()` existed too?

5. **Without a class.** What comes out with `print(unclass(ana))`? And with `print.default(ana)`? What is the difference?

6. **Asking the right way.** What does `class(pedro) == "student"` give? And `inherits(pedro, "student")`? Why is the second one better inside an `if`?

:::{div}
:class: afondo
7. **Really copying.** With the `Counter` from section 5, what are `c1$count` and `c3$count` after `c3 <- c1$clone()` and `c3$add()`, if `c1$count` was 2 before?

8. **An impossible student.** What happens with `new("Student", name = "X", grades = 12)`? And with `student("X", 12)`, the S3 constructor? What is the S3 version missing?
:::

## Answers

1. For example, `summary.student <- function(object, ...) c(n = length(object$grades), lowest = min(object$grades), average = mean(object$grades), highest = max(object$grades))`. With `ana` it gives `n = 3`, lowest 7, average 8.17 and highest 9.
2. `print.celsius <- function(x, ...) cat(unclass(x), "°C\n")`. Before you define it, `t1` is shown with `print.default()`: `[1] 25`, and below it `attr(,"class")` and `"celsius"`. With the method, out comes `25 °C`. You need `unclass()` so that `cat()` receives the number without the class.
3. `2 1 2`, with the attribute `levels` equal to `"a" "b"`. The levels are sorted alphabetically (chapter 6), so `"a"` is level 1 and `"b"` is level 2, even though the `"b"` appears first: that is why the first code is a 2.
4. `greet.a()`: `UseMethod()` tries `greet.b()`, doesn't find it and moves on to the next class, `"a"`. If `greet.b()` existed, that one would be used, because it is the first class in the list.
5. `print(unclass(ana))` shows the list without the line `attr(,"class")`, because it no longer has a class. `print.default(ana)` shows the list with that line at the end: it calls the default method directly, but the object still has its class.
6. `class(pedro) == "student"` gives two values, `FALSE TRUE`, because `pedro` has two classes. Inside an `if`, that is an error (chapter 4: the condition has more than one element). `inherits()` gives a single answer, `TRUE`, and takes all the classes into account.

:::{div}
:class: afondo
7. `c1$count` is still 2 and `c3$count` is 3. `clone()` creates a new object with the same values, and from then on each one keeps its own count.
8. `new()` stops with an error, `invalid class “Student” object: grades go from 0 to 10`, because the validity of the class checks it. `student("X", 12)` creates the object without complaining: the S3 version is missing a validator function, like the one in the pattern of the three functions.
:::
