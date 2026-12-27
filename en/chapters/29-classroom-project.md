---
title: "Project 2 · A tool for the classroom"
subtitle: From the calculation to the app, by way of the tests, the package and the documentation
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Halfway through the term, you hear the same question in every class: “What do I need to get on the last exam to pass?”. Each student works it out in their own way, with the calculator on their phone, and not always correctly: they forget that the last exam is worth more, or they add up the grades without the weights. The teacher in chapters 25 and 27 wants to give them a tool that does it right, for everyone and always the same way.

In the previous project the goal was to answer a question and present the answer. Here the goal is different: to build something for **others to use**. And that calls for more care, because others will use it in ways we haven't foreseen.

## The question

If a student already has the grades for some exams and knows how much each one counts, what grade do they need on the last one to reach a 5, the grade you need to pass in Spain, or whatever grade they want? How do you turn that calculation into a tool that is reliable, documented and that anyone can use, even without knowing R?

## The plan

We start from the `grades` package in chapter 26, which already has `final_grade()` with its help page and its tests, and turn it into the tool in five steps:

1. **The calculation.** The math, by hand, and how to solve for the missing grade.
2. **The tests, first.** Before writing the function, write down what it has to do (chapter 24).
3. **The function, in the package.** `needed_grade()`, with its documentation (chapter 26).
4. **The app.** A calculator with sliders, inside the package (chapter 27).
5. **The documentation and the review.** A vignette, `check()` with no warnings and the app published on the web with Shinylive.

:::{important} A tool is designed from the point of view of whoever uses it
Before you write code you have to decide what happens in the odd cases, because they are the first ones someone will run into. What if the student has already passed even if they get a 0? What if they can't pass even with a 10? What if they get the weights wrong? Each answer is a design decision, and each decision, a test.
:::

## Building it

### 1 · The calculation

With three exams worth 30%, 30% and 40%, the final grade is

$$\text{final} = 0.3 \cdot e_1 + 0.3 \cdot e_2 + 0.4 \cdot e_3.$$

If we already know $e_1$ and $e_2$, the part that is done is $0.3 \cdot e_1 + 0.3 \cdot e_2$, and to reach a target, the last exam has to supply what is missing. Solving for it:

$$e_3 = \frac{\text{target} - (0.3 \cdot e_1 + 0.3 \cdot e_2)}{0.4}.$$

With a 6 and a 4, the part that is done is $1.8 + 1.2 = 3$, and to pass you need $(5 - 3) / 0.4 = 5$ points on the last exam. With a 3 and a 2, the part that is done is 1.5, and you need an 8.75. With a 2 and a 1, the part that is done is 0.9, and you would need 10.25 points: not even with a 10. And with a 9 and an 8, the part that is done is already 5.1: the result comes out negative, $-0.25$, and what it really means is that the student has already passed, whatever they get.

This leads to three design decisions:

- if the result is negative, the function returns **0**: nothing more is needed;
- if it is above 10, it returns it just as it is, **more than 10**: whoever uses it will know that the target can't be reached, and by how much;
- if the weights don't match (there isn't one more than there are grades, or they don't add up to 1), it **stops with a clear error**, like `final_grade()` in chapter 24.

### 2 · The tests, first, and the function

In the package, we write the tests first, one for each decision, and then the function. The viewer shows each step for real, run in a test folder: the tests that fail because the function doesn't exist yet, the function that makes them pass, the app, the vignette and the review with `check()`.

:::{tip} Predict
In step 3 the tests are run before the function exists. How many fail? Do the ones for `final_grade()` still pass? And in step 8, `check()` finds a problem in code that works perfectly. What could it be?
:::

```{anywidget} ../widgets/paquete.mjs
{"config":{"titulo":"From the test to the tool","etiqueta":"grades package","idea":"First the tests, which fail; then the function, which makes them pass; then the app and the vignette. check() finds a problem that you can't see when you use the package, and we fix it before installing it.","guion":"29-classroom-project-1"},"archivo":"datos/paquetes/29-classroom-project-1.json"}
```

The tests, in `tests/testthat/test-needed_grade.R`, say in code the same thing as section 1:

```r
test_that("needed_grade calculates what is missing", {
  expect_equal(needed_grade(c(6, 4), c(0.3, 0.3, 0.4)), 5)
  expect_equal(needed_grade(c(3, 2), c(0.3, 0.3, 0.4)), 8.75)
  expect_equal(needed_grade(c(6, 4), c(0.3, 0.3, 0.4), target = 7), 10)
})

test_that("needed_grade never goes below 0 and can go above 10", {
  expect_equal(needed_grade(c(9, 8), c(0.3, 0.3, 0.4)), 0)
  expect_gt(needed_grade(c(2, 1), c(0.3, 0.3, 0.4)), 10)
})

test_that("needed_grade stops if the weights are wrong", {
  expect_error(needed_grade(c(6, 4), c(0.5, 0.5)), "one more weight")
  expect_error(needed_grade(c(6, 4), c(0.3, 0.3, 0.3)), "not 1")
})
```

When we run them without the function, the three new tests fail, and the ones for `final_grade()` are still green. It is the way of working called **test-driven development**: first the test, which fails; then the least code that makes it pass. That way each line of the function exists because a test asks for it.

The function, now with the tests passing, does this step by step:

```{code-cell} r
needed_grade <- function(grades, weights, target = 5) {
  if (length(weights) != length(grades) + 1) {
    stop("there has to be one more weight than grades: the last exam’s")
  }
  if (abs(sum(weights) - 1) > 1e-8) {
    stop("the weights add up to ", sum(weights), ", not 1")
  }
  done <- sum(grades * weights[seq_along(grades)])
  needed <- (target - done) / weights[length(weights)]
  max(needed, 0)
}
needed_grade(c(6, 4), c(0.3, 0.3, 0.4))
needed_grade(c(9, 8), c(0.3, 0.3, 0.4))
needed_grade(c(6, 4), c(0.5, 0.5))
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The missing grade","etiqueta":"needed_grade()","idea":"With a 6 and a 4, the part that is done is 3 and you need 5 points on the last exam. With a 9 and an 8 the result comes out negative, and max() leaves it at 0: already passed. With two weights for two grades the one for the last exam is missing, and the function stops."},"archivo":"datos/trazas/29-classroom-project-1.json"}
```

- `weights[seq_along(grades)]` are the weights of the exams already taken: the first two. `weights[length(weights)]`, the one for the last exam.
- `done` is the part of the final grade that the student already has, and `needed`, the grade they have to get on the last exam.
- `max(needed, 0)` is the first design decision: with a 9 and an 8, the calculation gives $-0.25$, and the function returns 0.
- With two weights for two grades, the first condition is met and the function stops with its message: the weight of the last exam is missing.

### 3 · The app

So that anyone can use it without writing code, there is the Shiny app. In the package it lives inside the function `calculator()`, with `shiny::` in front of each Shiny function. Here it is as a separate `app.R`, with `needed_grade()` inside, cut down to the calculation, so that you can open it in the browser with Shinylive:

```r
library(shiny)

needed_grade <- function(grades, weights, target = 5) {
  done <- sum(grades * weights[seq_along(grades)])
  max((target - done) / weights[length(weights)], 0)
}

ui <- fluidPage(
  titlePanel("What grade do I need?"),
  sliderInput("exam1", "First exam (30%)", min = 0, max = 10, value = 6, step = 0.5),
  sliderInput("exam2", "Second exam (30%)", min = 0, max = 10, value = 4, step = 0.5),
  sliderInput("target", "Final grade I want", min = 5, max = 10, value = 5, step = 0.5),
  textOutput("result"),
  textOutput("advice")
)

server <- function(input, output, session) {
  needed <- reactive({
    needed_grade(c(input$exam1, input$exam2), c(0.3, 0.3, 0.4), input$target)
  })
  output$result <- renderText({
    paste("On the last exam (40%) you need", round(needed(), 2))
  })
  output$advice <- renderText({
    if (needed() > 10) "Not even with a 10: you won’t make it this term."
    else if (needed() == 0) "You already have it, whatever happens."
    else "It can be done."
  })
}

shinyApp(ui, server)
```

```{anywidget} ../widgets/reactivo.mjs
{"config":{"titulo":"What grade do I need?","etiqueta":"the app","idea":"The three inputs feed a single reactive expression, needed(), and the two outputs use it. Each change makes everything go out of date, and needed() is recalculated only once. The advice changes depending on whether the grade you need is above 10, is 0 or is somewhere in between.","cambios":[{"exam2":2},{"target":8},{"exam1":10},{"target":5}]},"archivo":"datos/reactivo/29-classroom-project-1.json"}
```

- With a 6 and a 2, the grade needed goes up to 6.5: “It can be done”.
- If the student wants an 8, they would need 14 points: “Not even with a 10”.
- With a 10 on the first exam, they still can't reach the 8 (they would need an 11).
- And if they settle for passing, a 3.5 is enough.

Both outputs use `needed()`, and the advice puts the design decisions into words: more than 10, impossible; 0, already passed. The button below opens the app in your browser, so that you can try out your own grades.

### 4 · Documenting it and reviewing it

A tool that nobody knows how to use is no good. The package has three layers of documentation:

- the **help page** of each function, `?needed_grade`, which roxygen2 writes from the `#'` comments;
- a **vignette**, `vignette("grades")`, which explains on one page what the package does, with examples that are run when it is built;
- and the **app** itself, which explains the result in words.

And before you call it finished, `check()`. In this project it found a problem that you can't see when you use the package on your own computer: the code had characters that aren't ASCII, the curly apostrophes in “exam’s” and “won’t”, the ones that word processors put in by themselves. On a computer with another character encoding they could come out wrong, and that is why a package writes them with their code, `\u2019`, which R turns back into the character when it reads it. With that change, `check()` gives 0 errors, 0 warnings and 0 notes. That is exactly what it is for: finding what the author doesn't see.

To share it, the package is installed from GitHub with `pak::pak("user/grades")`, and the app, converted with Shinylive, can be put on any website, without a server: that is what the button in the previous section does.

::::{div}
:class: afondo
### 5 · What real use would call for

**More exams.** The app has three exams and fixed weights, 30, 30 and 40. `needed_grade()` already works for any number of exams; the app could ask how many there are, with `numericInput()`, and create a slider for each one with `renderUI()`, which makes inputs from the server.

**A test for the app.** The tests for the function don't test the app. `testServer()` (chapter 27) does:

```r
testServer(server, {
  session$setInputs(exam1 = 6, exam2 = 4, target = 5)
  expect_equal(needed(), 5)
  session$setInputs(target = 8)
  expect_equal(output$advice, "Not even with a 10: you won’t make it this term.")
})
```

With 6 and 4 and the target at 8 you would need $(8 - 3) / 0.4 = 12.5$ points, and the advice is the “Not even with a 10” one. In the package, this test would go in `tests/testthat/test-calculator.R`, with the server taken out of `calculator()` into a function of its own.

**Accessibility.** A slider is hard to use with the keyboard or with a screen reader. So that everyone can use it, it is a good idea to offer boxes for typing the grade too (`numericInput()`), clear labels and enough color contrast.

**A website for the package.** `usethis::use_pkgdown()` and `pkgdown::build_site()` build a website with the help page of each function, the vignette and the changelog, which can be published on GitHub Pages, like this book.

**The two projects, together.** Project 1 answered a question and presented the answer in a report; this one builds a tool. Many real jobs are both things: a package with the functions of the analysis, its tests, a report that uses it and an app to explore it.
::::

:::{admonition} The same idea in three languages
:class: seealso
The function from the project, with its odd cases, in R, Python and Julia:

```r
needed_grade <- function(grades, weights, target = 5) {
  done <- sum(grades * weights[seq_along(grades)])
  max((target - done) / weights[length(weights)], 0)
}
```

```python
def needed_grade(grades, weights, target=5):
    done = sum(g * w for g, w in zip(grades, weights))
    return max((target - done) / weights[-1], 0)
```

```julia
function needed_grade(grades, weights; target = 5)
    done = sum(grades .* weights[1:length(grades)])
    max((target - done) / weights[end], 0)
end
```

In Python, `zip()` pairs each grade with its weight and stops at the shorter list, so the weight of the last exam is left out by itself; `weights[-1]` is the last one. In Julia, `.*` multiplies element by element, like `*` with vectors in R, and `weights[end]` is the last one; the target goes after the semicolon, as a keyword argument. With a 6 and a 4, all three give 5.
:::

## Connections

- **Functions and errors** (chapters 5 and 24): `needed_grade()` checks its arguments and stops with a clear message.
- **Tests** (chapter 24): this time, written before the function.
- **Packages** (chapter 26): the function, its help page, its tests, the vignette and the app, in the `grades` package, with `check()` giving no warnings.
- **Reports** (chapter 25): the vignette is an R Markdown document that is run when the package is built.
- **Shiny** (chapter 27): the calculator, with a reactive expression, and published with Shinylive.
- **Decimals** (chapter 1): `expect_equal()` compares with tolerance, because a calculation with decimals may not give the exact result in floating point.

## And now

This is where the book ends. It began with R as a calculator, `2 + 3`, and it ends with a tool that is tested, documented and published, and that anyone can use from the browser. Along the way, you have seen each program run, step by step, with its memory in view: the idea of the whole collection is that you understand programming by looking at how the code thinks.

What comes next isn't in a book: your own questions, with your own data. And to practice, the **lab**, where you can write any R program and watch it run just like the ones in the book.

## Exercises

1. **By hand.** With a 7 on the first exam and a 5 on the second (30% each), what grade do you need on the last one (40%) to pass? And to get a 7?

2. **One more test.** Write a check that makes sure that, if the student already got a 10 on the first two exams, `needed_grade()` returns 0 for any target up to 6.

3. **Four exams.** With four exams with weights 0.2, 0.2, 0.2 and 0.4, and grades 5, 6 and 7 on the first three, what does `needed_grade(c(5, 6, 7), c(0.2, 0.2, 0.2, 0.4))` return?

4. **The order of the checks.** What would happen if `needed_grade()` checked that the weights add up to 1 before checking how many there are? Hint: try with `c(6, 4)` and `c(0.5, 0.5)`.

5. **Other advice.** Change the app so that, if the grade needed is between 8 and 10, it says “It can be done, but it will take hard work”.

6. **Why not `==`?** In the app, `needed() == 0` compares a decimal with `==`, something we learned to avoid in chapter 1. Why is there no problem here?

:::{div}
:class: afondo
7. **The test for the app.** With `testServer()`, check that, with a 10 and a 10 on the first two exams and the target at 5, the advice is “You already have it, whatever happens”.

8. **Without `max()`.** If we removed the `max(needed, 0)` from `needed_grade()`, which test would fail? And what would the app say with a 9 and an 8?
:::

## Answers

1. The part that is done is $0.3 \cdot 7 + 0.3 \cdot 5 = 3.6$. To pass, $(5 - 3.6) / 0.4 = 3.5$. For a 7, $(7 - 3.6) / 0.4 = 8.5$.
2. For example, `expect_equal(needed_grade(c(10, 10), c(0.3, 0.3, 0.4), target = 6), 0)`: the part that is done is already 6, so for a target of 6, or less, nothing more is needed.
3. The part that is done is $0.2 \cdot 5 + 0.2 \cdot 6 + 0.2 \cdot 7 = 3.6$, and you need $(5 - 3.6) / 0.4 = 3.5$.
4. With `c(0.5, 0.5)`, the weights add up to 1, so that check would pass; the other one, for the number of weights, would still run afterward and would stop the function all the same. But with `c(0.5, 0.6)`, the message would be “the weights add up to 1.1, not 1”, which doesn't say what the real problem is: that the weight of the last exam is missing. That is why you check the most basic thing first, how many weights there are, and then their values.
5. By adding a case before the last one: `else if (needed() >= 8) "It can be done, but it will take hard work."`. As the cases are checked in order, the “more than 10” one goes first, and the one for 0, before this one.
6. Because, when the student has already made it, `needed()` isn't the result of a calculation with decimals: it is the exact 0 that `max()` puts there. The delicate case would be if the part that is done were exactly the target: then the calculation could give a tiny number instead of 0, as in chapter 1, and the app would say “It can be done” with a needed grade of 0 after rounding. A test at that boundary would find it.

:::{div}
:class: afondo
7. For example:

   ```r
   testServer(server, {
     session$setInputs(exam1 = 10, exam2 = 10, target = 5)
     expect_equal(needed(), 0)
     expect_equal(output$advice, "You already have it, whatever happens.")
   })
   ```

   The part that is done is 6, more than the target, so `needed()` is 0.
8. The “never goes below 0” test would fail: with a 9 and an 8 the function would return $-0.25$. And the app would say “On the last exam (40%) you need -0.25” and “It can be done.”: an absurd result for whoever uses it. The test exists precisely so that this change doesn't slip by unnoticed.
:::
