---
title: "Errors and testing: when something goes wrong"
subtitle: Warning clearly, catching what fails and checking that everything works
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

If you ask a pocket calculator to divide by zero, it doesn't make up a number: it shows an “E” and stops. It would rather keep quiet than give you a false answer. An oven that doesn't reach its temperature turns on an indicator light; a car that is low on oil turns on a light, but keeps running. These are three ways of letting you know: stopping, warning and carrying on, or simply informing.

And before that calculator leaves the factory, someone tests it: they check that 2 + 2 gives 4, that 1 divided by 3 gives 0.3333333 and that dividing by zero shows the “E”. Not once, but on every calculator on the line, and again every time the design is changed.

## The question

So far our functions have always received the data they expected. In the real world that doesn't happen: someone writes a grade of 11, passes three weights for two grades or types “three” where a number should go. How does a function **let you know** that it is being used wrong? What can the program that calls it do when something fails: stop, or **catch** it and carry on? And how do we check, once and for all and every time we change something, that our functions do what they should?

## The idea

R has three ways of letting you know, from less to more serious:

- `message()` **informs**: it writes a message in the console and the program carries on as if nothing had happened;
- `warning()` **warns**: something doesn't add up, but the calculation is finished; R shows the warning in the console;
- `stop()` **stops**: it raises an **error**, and R doesn't run anything that comes after it.

All three raise what R calls a **condition**. An error that nobody catches stops the program. But it can be caught: `tryCatch()` runs a piece of code and, if an error or a warning is raised, calls a function that decides what to do with it, its **handler**.

And to check that a function does what it should, there are **tests**. With the testthat package, each test is a `test_that()` with several checks: `expect_equal()` (this result is this), `expect_error()` (this has to fail), `expect_warning()` (this has to give a warning).

:::{important} Fail early and clearly
A function that receives impossible data mustn't carry on and return a wrong result: it must **stop right away** with a message that says what has happened. A clear error on the first line is fixed in a minute; a false number that nobody notices can end up in a report, in a grade or in a decision.
:::

## Building it

### 1 · Warning or stopping

This is the star program of the chapter. `final_grade()` calculates a weighted mean: each grade times its weight, all added up. Before it calculates, it checks two things. If the number of grades is different from the number of weights, the calculation makes no sense: it stops with `stop()`. If any grade is outside 0-10, the calculation can be done, but something odd is going on: it warns with `warning()` and carries on.

:::{tip} Predict
There are four calls. What does R write in the console for each one? In particular: what happens with the second, which has an 11? And with the fourth, `final_grade(c(5, 5), c(0.5, 0.5))`, which has nothing odd about it?
:::

```{code-cell} r
final_grade <- function(grades, weights) {
  if (length(grades) != length(weights)) {
    stop("there are ", length(grades), " grades and ", length(weights), " weights")
  }
  if (any(grades < 0 | grades > 10)) {
    warning("there are grades outside 0-10")
  }
  sum(grades * weights)
}
final_grade(c(6, 8), c(0.4, 0.6))
final_grade(c(6, 11), c(0.4, 0.6))
final_grade(c(6, 8), c(0.2, 0.3, 0.5))
final_grade(c(5, 5), c(0.5, 0.5))
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Warning or stopping","etiqueta":"stop · warning","idea":"The first call passes both checks and returns 7.2. The second warns about the 11, but it finishes and returns 9. The third stops at stop(): R leaves the function and the whole program, and the fourth line never runs."},"archivo":"datos/trazas/24-errors-and-testing-1.json"}
```

- **The first call** passes both checks and returns $6 \cdot 0.4 + 8 \cdot 0.6 = 7.2$.
- **The second** has an 11. The first check passes, the second doesn't: `warning()` gives a warning, but the function **carries on** and returns 9. The viewer shows the warning at the step where it is raised.
- **The third** has two grades and three weights. `stop()` raises an error and R **leaves** everything: the function, which never gets to calculate anything, and the whole program.
- **The fourth** never gets to run. There was nothing wrong with it, but the program had already stopped on the previous line.

In the R console, the result is this:

```text
[1] 7.2
[1] 9
Warning message:
In final_grade(c(6, 11), c(0.4, 0.6)) : there are grades outside 0-10
Error in final_grade(c(6, 8), c(0.2, 0.3, 0.5)) :
  there are 2 grades and 3 weights
```

R says **in which call** the warning or the error was raised, and then the message we wrote. `stop()` and `warning()` paste together everything they receive, like `paste0()`: that is why the message says “there are 2 grades and 3 weights” with the real numbers. A good error message says what has happened with the actual data, not just “something is wrong”.

### 2 · Catching an error

Sometimes an error doesn't have to stop the program. If we process a hundred files and one is broken, we want to write it down and carry on with the others. That is what `tryCatch()` is for: it runs an expression and, if an error is raised, calls its handler.

```{code-cell} r
divide <- function(a, b) {
  if (b == 0) stop("can't divide by zero")
  a / b
}
safe <- function(a, b) {
  tryCatch(
    divide(a, b),
    error = function(e) {
      message("It didn't work: ", conditionMessage(e))
      NA
    },
    finally = cat("division finished\n")
  )
}
safe(6, 3)
safe(1, 0)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"tryCatch catches the error","etiqueta":"tryCatch","idea":"With safe(6, 3) nothing is raised: tryCatch() returns what divide() returns. With safe(1, 0), the stop() is raised inside divide(); R takes down that call, which is left half done, and calls the error handler, which tells you and returns NA. Whatever happens, finally runs at the end."},"archivo":"datos/trazas/24-errors-and-testing-2.json"}
```

`tryCatch()` has three parts:

- **the expression** that is tried, here `divide(a, b)`;
- **the handlers**, one per type of condition: `error = function(e) ...` is called if an error is raised. It receives the error in its argument `e`, an object from which `conditionMessage(e)` takes the message. Whatever the handler returns is what `tryCatch()` returns;
- **`finally`**, which always runs at the end, whether or not there was an error.

With `safe(6, 3)` nothing is raised: `tryCatch()` returns the 2 from `divide()`, and `finally` writes “division finished”. With `safe(1, 0)`, the viewer shows the exact moment when the error is raised, still **inside** `divide(a = 1, b = 0)`. At the next step, the frame of `divide()` is gone: R has taken down the call, which will never finish, and has jumped to the handler. The program doesn't stop: `safe(1, 0)` returns `NA`.

```text
division finished
[1] 2
It didn't work: can't divide by zero
division finished
[1] NA
```

### 3 · Catching a warning

Warnings can be caught too, with a `warning` handler. `as.numeric()` turns a text into a number; if the text isn't a number, it returns `NA` and gives a warning. `read_number()` catches it to give a more useful message:

```{code-cell} r
read_number <- function(text) {
  tryCatch(
    as.numeric(text),
    warning = function(w) {
      message("“", text, "” is not a number")
      NA
    }
  )
}
read_number("3.5")
read_number("three")
as.numeric("three")
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"tryCatch catches a warning","etiqueta":"tryCatch · warning","idea":"as.numeric(\"three\") gives a warning. Inside read_number(), tryCatch() catches it and its handler writes a clear message. On the last line nobody catches it: R returns NA and shows its own warning."},"archivo":"datos/trazas/24-errors-and-testing-3.json"}
```

With `"3.5"` nothing is raised. With `"three"`, `as.numeric()` gives the warning “NAs introduced by coercion”, and the handler replaces it with a message that says which text has failed. On the last line, without `tryCatch()`, the warning reaches the console just as it is: the calculation finishes, returns `NA`, and R shows its warning.

Catching a warning **cuts off** the expression: `as.numeric()` never finishes, and the value is whatever the handler returns. If you only want to write down the warning and let the calculation go on, use `withCallingHandlers()`, in the “In depth” section.

### 4 · Testing that a function does what it should

To check `final_grade()` we could call it with some data and look at the results. But we would have to look at them again every time we change the function, and looking is slow and easy to forget. A **test** writes those checks in code, so that R does them by itself.

```{code-cell} r
library(testthat)
final_grade <- function(grades, weights) {
  if (length(grades) != length(weights)) {
    stop("there are ", length(grades), " grades and ", length(weights), " weights")
  }
  if (any(grades < 0 | grades > 10)) {
    warning("there are grades outside 0-10")
  }
  sum(grades * weights)
}
test_that("final_grade calculates the weighted mean", {
  expect_equal(final_grade(c(6, 8), c(0.4, 0.6)), 7.2)
  expect_equal(final_grade(c(6, 7), c(0.3, 0.7)), 6.7)
})
test_that("final_grade warns and stops when it should", {
  expect_warning(final_grade(c(6, 11), c(0.4, 0.6)), "outside 0-10")
  expect_error(final_grade(c(6, 8), c(0.2, 0.3, 0.5)), "2 grades and 3 weights")
})
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Two tests that pass","etiqueta":"testthat","idea":"Each test_that() calls final_grade() with data for which we know the answer. The first test checks two results; the second, that the function warns and that it stops, with the right message. Everything passes, and testthat celebrates."},"archivo":"datos/trazas/24-errors-and-testing-4.json"}
```

Each `test_that()` has a description, which says what is being tested, and a block of checks:

- `expect_equal(x, y)` checks that `x` is `y`, **with a small tolerance**. It isn't just a whim: $6 \cdot 0.3 + 7 \cdot 0.7$ gives `6.6999999999999993` (decimals in binary, chapter 1), so `final_grade(c(6, 7), c(0.3, 0.7)) == 6.7` is `FALSE`. `expect_equal()` accepts it, because the difference is tiny;
- `expect_warning(x, "text")` checks that `x` gives a warning, and that its message contains that text;
- `expect_error(x, "text")` checks that `x` raises an error with that text. Here the error is **what we want**: a test also checks that the function stops when it should.

If all goes well, testthat writes “Test passed”, with the number of checks and an emoji that changes each time. Tests don't look like much with a six-line function, but they are what lets you change it without fear: if one day we rewrite `final_grade()` to make it faster, all we have to do is run the tests again to know whether it still does the same thing.

### 5 · A test that fails

Tests are worth the most when they fail. `passes()` should say whether a grade is a pass, that is, whether it reaches 5. It has an error, a small and very common one:

```{code-cell} r
library(testthat)
passes <- function(grade) grade > 5
test_that("a 7 passes", {
  expect_true(passes(7))
})
test_that("a 5 passes", {
  expect_true(passes(5))
})
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The test finds the error","etiqueta":"testthat · failure","idea":"With a 7, passes() says TRUE and the test passes. With a 5, it says FALSE: the test fails, testthat explains what it expected and what it got, and it stops with an error."},"archivo":"datos/trazas/24-errors-and-testing-5.json"}
```

The first test passes: 7 is greater than 5. The second fails, and testthat explains it:

```text
── Failure: a 5 passes ─────────────────────────────────────────
Expected `passes(5)` to be TRUE.
Differences:
`actual`:   FALSE
`expected`: TRUE

Error: Test failed with 1 failure and 0 successes.
```

It says **what** has failed (`passes(5)`), what value it got (`FALSE`) and which one it expected (`TRUE`). The mistake is in `>`: a 5 is not greater than 5. It should have been `>=`. With `passes <- function(grade) grade >= 5`, both tests pass.

Notice which grade found the error: the 5, right **on the boundary**. A 7 or a 3 would never have found it. Good tests look for the edges: the value right at the limit, the extremes (0 and 10), an empty vector, an `NA`.

::::{div}
:class: afondo
### 6 · Conditions with a name of their own, cleaning up and debugging

**Errors with a class.** An error is an R object, with its class, like the ones in chapter 21: the one from `stop("…")` has the classes `simpleError`, `error` and `condition`. We can create errors with a **class of our own**, and that way whoever catches them can tell one type of failure from another. `errorCondition()` builds the error, with its class and with any data we want to add to it:

```{code-cell} r
check <- function(grade) {
  if (grade < 0 || grade > 10) {
    stop(errorCondition(paste("impossible grade:", grade),
                        class = "invalid_grade", grade = grade, call = sys.call()))
  }
  grade
}
repair <- function(grade) {
  tryCatch(
    check(grade),
    invalid_grade = function(e) {
      message("The grade ", e$grade, " isn't possible: I'm clipping it")
      min(max(e$grade, 0), 10)
    },
    error = function(e) NA
  )
}
repair(7)
repair(12)
repair(NA)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Each error to its own handler","etiqueta":"in depth · classes","idea":"The 12 raises an error of class invalid_grade, which is caught by its own handler: it clips it to 10. The NA makes the if fail for another reason, with an ordinary error, and that one goes to the error handler, which returns NA."},"archivo":"datos/trazas/24-errors-and-testing-6.json"}
```

With a 12, the error is of class `invalid_grade`, and `tryCatch()` looks for the first handler that matches any of its classes: the one for `invalid_grade`. That handler reads `e$grade`, the piece of data we stored in the error, and returns the clipped grade, 10. With `NA`, the error is a different one: `NA < 0` is `NA`, and the `if` doesn't know what to do with it (“missing value where TRUE/FALSE needed”). It is an ordinary error, without the class `invalid_grade`, so it goes to the `error` handler. Serious packages raise errors with a class so that whoever uses them can decide what to catch; the rlang package does it with `rlang::abort("…", class = "…")`.

**Cleaning up on the way out, whatever happens.** A function that opens a file or a connection has to close it, whether it ends well or badly. `on.exit()` writes down something R will do when it leaves the function, **even if it leaves because of an error**:

```{code-cell} r
open_and_read <- function(path) {
  cat("opening", path, "\n")
  on.exit(cat("closing", path, "\n"))
  if (path == "broken.csv") stop("the file is broken")
  cat("reading", path, "\n")
  "read"
}
open_and_read("grades.csv")
r <- try(open_and_read("broken.csv"))
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"on.exit: always closing","etiqueta":"in depth · on.exit","idea":"With grades.csv, the function reads and, on the way out, closes. With broken.csv the error is raised before reading, but when R takes down the call it still runs what on.exit() wrote down: “closing broken.csv” comes out before the error message."},"archivo":"datos/trazas/24-errors-and-testing-7.json"}
```

`try()` is the short version of `tryCatch()`: it runs the expression and, if it fails, writes the error in the console and returns an object of class `try-error` instead of stopping the program. Notice the order in the console: “closing broken.csv” comes out **before** the error message, because R runs what `on.exit()` wrote down while it takes down the call.

**Watching without cutting off.** `tryCatch()` catches and cuts off: the expression never finishes. `withCallingHandlers()` lets the handler look at the condition and write it down, and then the condition goes on its way. With `invokeRestart("muffleWarning")`, in addition, the warning doesn't reach the console and the calculation finishes:

```r
withCallingHandlers(
  final_grade(c(6, 11), c(0.4, 0.6)),
  warning = function(w) {
    message("seen: ", conditionMessage(w))
    invokeRestart("muffleWarning")
  }
)
#> seen: there are grades outside 0-10
#> [1] 9
```

With `tryCatch(..., warning = function(w) NA)` the result would be `NA`, because the calculation is cut off at the warning. For the simple case of silencing warnings we already know about, there is `suppressWarnings()`, which is best used sparingly: a silenced warning is a warning nobody reads.

**Finding where it fails.** When an error is raised deep inside several calls, `traceback()`, right after the error, shows the stack of calls there was at that moment, like the frames in the viewer. `debugonce(f)` makes the next call to `f()` stop on its first line, so that you can move step by step and look at the variables; `browser()`, written inside a function, stops it at that point. It is what this book's viewer does, but with your own code and in your console.

**Real tests.** In a project, the tests aren't mixed with the code: they go in separate files, `tests/testthat/test-grades.R`, one per topic, and `testthat::test_dir("tests/testthat")` runs them all at once. In a package (chapter 26) you run them with `devtools::test()`, and `covr::package_coverage()` says which lines of the code no test has run: that is where the errors nobody has looked for are hiding.
::::

:::{admonition} The same idea in three languages
:class: seealso
Raising an error, catching it and testing a function. In R, in Python and in Julia:

```r
divide <- function(a, b) {
  if (b == 0) stop("can't divide by zero")
  a / b
}
tryCatch(divide(1, 0), error = function(e) conditionMessage(e))
testthat::expect_error(divide(1, 0), "by zero")
```

```python
def divide(a, b):
    if b == 0:
        raise ValueError("can't divide by zero")
    return a / b

try:
    divide(1, 0)
except ValueError as e:
    print(e)

with pytest.raises(ValueError, match="by zero"):   # with pytest
    divide(1, 0)
```

```julia
function divide(a, b)
    b == 0 && error("can't divide by zero")
    a / b
end

try
    divide(1, 0)
catch e
    println(e.msg)
end

using Test
@test_throws ErrorException divide(1, 0)
```

All three languages have the same things under other names: R **raises** with `stop()` and **catches** with `tryCatch()`; Python, with `raise` and `try … except`; Julia, with `error()` or `throw()` and `try … catch`. All three have `finally` too. Python and Julia classify errors by their type (`ValueError`, `ErrorException`), like R's condition classes. And one curious difference: without our check, in R and in Julia `1 / 0` gives `Inf`, without an error; in Python it raises `ZeroDivisionError`.

For tests, R has testthat; Python, pytest, with `assert` and `pytest.approx()` to compare decimals; and Julia comes with the `Test` library, with `@test` and `≈` to compare with a tolerance.
:::

## Connections

- The checks with `if` and `stop()` at the beginning of a function complete the **functions** from chapter 5: a well-written function defends itself against arguments that make no sense.
- `expect_equal()` compares with a tolerance because of what we saw about **decimals** in chapter 1: $0.1 + 0.2$ is not exactly $0.3$.
- The handler of a `tryCatch()` is an **anonymous function** (chapter 20), and each error is an **object with a class** (chapter 21): that is why there are errors of different classes, and handlers for each one.
- `bench::mark()`, in chapter 23, checks that all the versions give the same result before it measures them: it is a **test**, the kind that lets you speed up code without breaking it.
- In chapter 26, the tests live inside **packages**, in `tests/testthat`.

## What is still missing

Our functions now let us know when something goes wrong, and the tests tell us that they do what they should. But all that work is still inside the console and our code files. At the end of an analysis you have to **tell it to someone**: a teacher, a team, whoever has to decide. And copying numbers and charts into a document by hand is slow, and dangerous: if the data changes, the document goes out of date, and nobody knows which figure came from where. Can you write a document that mixes the text, the code and its results, and that generates itself again when the data changes? That is what [**Quarto**](25-quarto-reports.md) does, in the next chapter.

## Exercises

1. **Predict the error.** What does R write with `final_grade(c(6, 8, 10), c(0.5, 0.5))`? Does it get to run the check on the grades?

2. **Checking in one line.** `stopifnot(length(grades) == length(weights))` stops if the condition is not `TRUE`. Replace the first `if` in `final_grade()` with that line. What message does it give now with three weights for two grades? Is it better or worse than ours?

3. **The weights add up to 1.** Add to `final_grade()` a check that the weights add up to 1. Why is `if (abs(sum(weights) - 1) > 1e-8)` better than `if (sum(weights) != 1)`? Hint: try `0.3 + 0.6 + 0.1 == 1` in the console.

4. **Which handler?** What does `tryCatch(log(-1), warning = function(w) "warning", error = function(e) "error")` return? And if you change `log(-1)` to `log("a")`?

5. **The order of things.** What does this code write, and in what order?

   ```r
   tryCatch({
     cat("a\n")
     stop("b")
     cat("c\n")
   }, error = function(e) cat("d\n"), finally = cat("e\n"))
   ```

6. **Tests for the boundary.** Now that it is fixed, `passes <- function(grade) grade >= 5`. Write a `test_that()` with four checks that keep a good watch on the boundary and the extremes. Which values do you choose, and with which `expect_`?

:::{div}
:class: afondo
7. **Errors of two classes.** With `check()` and `repair()` from section 6, what does `repair(-3)` return? And `repair("seven")`? For the second one, think about how R compares a text with a number (chapter 10) before you run it.

8. **Cutting off or watching.** What does `tryCatch(final_grade(c(6, 11), c(0.4, 0.6)), warning = function(w) NA)` return? And the same call with `withCallingHandlers()` and a handler that does `invokeRestart("muffleWarning")`? Why are they different?
:::

## Answers

1. `Error in final_grade(c(6, 8, 10), c(0.5, 0.5)) : there are 3 grades and 2 weights`. The check on the grades never gets to run: `stop()` leaves the function at the first check.
2. The message becomes `length(grades) == length(weights) is not TRUE`. It is worse for whoever uses the function, because it doesn't say how many grades and weights there were. `stopifnot()` is fine for quick checks; for clear messages, you can give the condition a name, `stopifnot("there must be as many grades as weights" = length(grades) == length(weights))`, or go back to the `if` with `stop()`.
3. For example: `if (abs(sum(weights) - 1) > 1e-8) stop("the weights add up to ", sum(weights), ", not 1")`. Comparing with `!=` is dangerous: `0.3 + 0.6 + 0.1` gives `0.9999999999999999`, and `0.3 + 0.6 + 0.1 == 1` is `FALSE`. `sum()` adds with more precision and here it does give exactly 1, but it's best not to rely on that: with decimals you compare with a tolerance, as `expect_equal()` does. `isTRUE(all.equal(sum(weights), 1))` works too.
4. `"warning"`: `log(-1)` doesn't raise an error but a warning (“NaNs produced”), and returns `NaN`; the `warning` handler catches it. With `log("a")` it is an error (“non-numeric argument to mathematical function”), and it returns `"error"`.
5. `a`, `d`, `e`. The `c` is never written: the `stop("b")` cuts off the block, R jumps to the handler, which writes `d`, and `finally` writes `e` at the end.
6. For example:

   ```r
   test_that("passes respects the boundary at 5", {
     expect_true(passes(5))
     expect_false(passes(4.99))
     expect_true(passes(10))
     expect_false(passes(0))
   })
   ```

   The 5 and the 4.99 watch the boundary from both sides; the 0 and the 10, the extremes. With the version with `>`, the first check would have failed.

:::{div}
:class: afondo
7. `repair(-3)` writes “The grade -3 isn't possible: I'm clipping it” and returns 0: it is an error of class `invalid_grade`, and the handler clips the grade between 0 and 10. `repair("seven")` also goes to the `invalid_grade` handler: when R compares a text with a number, it turns the number into text and compares in alphabetical order. `"seven" < "0"` is `FALSE`, but `"seven" > "10"` is `TRUE`, because the `s` comes after the `1`. So `check()` raises its error, and the handler tries `max("seven", 0)`, which gives `"seven"`, and `min("seven", 10)`, which gives `"10"`: it returns the text `"10"`. The lesson: `check()` should begin with `if (!is.numeric(grade)) stop("the grade has to be a number")`.
8. With `tryCatch()`, `NA`: the warning cuts off the calculation and the value is the handler's. With `withCallingHandlers()`, 9: the handler looks at the warning, silences it with `invokeRestart("muffleWarning")`, and the calculation goes on to the end. `tryCatch()` leaves the expression to run the handler; `withCallingHandlers()` runs the handler at the very point where the warning is raised and then lets the expression go on.
:::
