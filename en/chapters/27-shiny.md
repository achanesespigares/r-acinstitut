---
title: "Shiny: an analysis that answers back"
subtitle: Interactive web applications with R, without knowing HTML or JavaScript
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A spreadsheet has something that the reports in chapter 25 don't have: you change one cell and all the cells that depend on it recalculate themselves, right away. The cell with the final grade uses the ones with the exams; if you correct an exam, the final grade changes, and with it the cell that says “pass” or “fail”. And the cells that don't depend on the exam don't move at all.

A report, on the other hand, is a photo: to see another island you have to generate it again. The teacher in chapter 25 wanted something else: a page where each student moves a slider with the grade in each exam and sees their final grade right away, as in a spreadsheet, but without seeing a single formula.

## The question

Can an R analysis be turned into a web page with sliders, buttons and charts that respond right away? How do you write it, without knowing HTML or JavaScript? And when someone moves a slider, what part of the code runs again, and how does R know which one?

## The idea

**Shiny** is an R package for making web applications. An app has two parts:

- the **interface** (`ui`): what you see. The **inputs**, such as `sliderInput()`, collect what the person using it does; the **outputs**, such as `textOutput()` or `plotOutput()`, keep the place where the results will appear;
- the **server** (`server`): a function that calculates those results. It reads the inputs in `input$exam1` and writes the outputs in `output$grade`, with one `render…()` function for each type: `renderText()`, `renderPlot()`, `renderTable()`.

`shinyApp(ui, server)` puts the two parts together and starts the app.

What is new is how the server runs. It doesn't go from top to bottom, like a program: it is a list of **relationships**. `output$grade` depends on `input$exam1`; Shiny notes that down, and every time that input changes, it calculates that output again, and only that one. That is **reactivity**, as in the spreadsheet. And when several outputs need the same calculation, you write it once with `reactive()`, a **reactive expression**: a cell in the middle that is calculated once and that the others reuse.

:::{important} An app is a graph, not a script
The inputs feed reactive expressions, and these feed the outputs. When an input changes, Shiny does two things: first it marks everything that depends on it as **out of date**; then it calculates again what is out of date, and nothing else. That is why an app with dozens of outputs responds fast: only what has changed is recalculated.
:::

## Building it

### 1 · The grade calculator

This is the star program of the chapter: the app the teacher asked for. Three sliders (the two exams and the weight of the first one), a reactive expression with the grade, two texts and a bar chart with the two exams.

:::{tip} Predict
Look at the chart: it draws the two exams, but not the final grade. If you move the **weight** slider, is the chart drawn again? And if you move the one for the second exam? How many times is the grade calculated when an exam changes, if two outputs use it?
:::

```r
library(shiny)

final_grade <- function(grades, weights) sum(grades * weights)

ui <- fluidPage(
  titlePanel("My final grade"),
  sliderInput("exam1", "First exam", min = 0, max = 10, value = 6, step = 0.5),
  sliderInput("exam2", "Second exam", min = 0, max = 10, value = 8, step = 0.5),
  sliderInput("weight", "Weight of the first exam", min = 0, max = 1, value = 0.4, step = 0.1),
  textOutput("grade"),
  textOutput("verdict"),
  plotOutput("bars", height = "250px")
)

server <- function(input, output, session) {
  grade <- reactive({
    final_grade(c(input$exam1, input$exam2), c(input$weight, 1 - input$weight))
  })
  output$grade <- renderText({
    paste("Your final grade is", round(grade(), 2))
  })
  output$verdict <- renderText({
    if (grade() >= 5) "You pass" else "You fail"
  })
  output$bars <- renderPlot({
    barplot(c(input$exam1, input$exam2), names.arg = c("Exam 1", "Exam 2"),
            ylim = c(0, 10), col = "#7A1F36")
  })
}

shinyApp(ui, server)
```

```{anywidget} ../widgets/reactivo.mjs
{"config":{"titulo":"The grade calculator","etiqueta":"reactivity","idea":"You see each change of a slider in two steps. First, everything that depends on it is marked as out of date; then Shiny calculates it again, in the order given by the numbers. What doesn't depend on that input isn't touched.","cambios":[{"weight":0.7},{"exam2":3},{"exam1":2}]},"archivo":"datos/reactivo/27-shiny-1.json"}
```

The function `final_grade()` is the one from chapter 24, cut down to its calculation. After that, step by step:

- **The interface** has a title, three sliders and three slots for outputs. Each piece has a name, its **ID**: `"exam1"`, `"grade"`… It is what connects the two parts: the slider `"exam1"` is read in the server as `input$exam1`, and what the server writes in `output$grade` appears in the slot `textOutput("grade")`.
- **`grade <- reactive({...})`** is the reactive expression. It reads the three inputs and calculates the grade. You use it like a function, `grade()`, and it keeps its result until one of its inputs changes.
- **The three outputs.** `output$grade` and `output$verdict` use `grade()`; `output$bars` reads the two exams directly.

In the viewer you see the app's **reactive graph**: the three inputs on the left, `grade()` in the middle and the three outputs on the right, with arrows that say who depends on whom. And you see what happens with each change:

- **When it starts**, Shiny calculates all the outputs. The first one that needs `grade()` calculates it; the second one finds it already calculated.
- **The weight changes to 0.7.** `grade()`, `output$grade` and `output$verdict` go out of date, but `output$bars` doesn't: the chart doesn't read the weight, so it isn't drawn again. The grade becomes $6 \cdot 0.7 + 8 \cdot 0.3 = 6.6$.
- **The second exam changes to 3.** Now everything goes out of date, the chart too, because it reads that exam. Grade: 5.1, still “You pass”.
- **The first exam changes to 2.** Everything again: 2.3, “You fail”.

In all three changes, `grade()` is calculated **only once**, even though two outputs use it: that is the advantage of a reactive expression. The viewer isn't making it up: this data comes from running the app for real, changing its sliders, and noting down what was run. And the button below it opens the app, working, in your browser, so that you can move it yourself.

### 2 · Inputs and outputs

Shiny comes with inputs for almost everything, and each one gives a type of value in `input$…`:

| Input | What it is | What it gives in `input$` |
|---|---|---|
| `sliderInput()` | a slider | a number |
| `numericInput()` | a box for typing a number | a number |
| `selectInput()` | a drop-down list | a text (the option you chose) |
| `checkboxInput()` | a checkbox | `TRUE` or `FALSE` |
| `dateInput()` | a calendar | a date |
| `actionButton()` | a button | how many times it has been clicked |

And each output comes as a pair: a slot in the interface and a `render…()` function in the server, with the same ID.

| In the interface | In the server | What it shows |
|---|---|---|
| `textOutput("x")` | `output$x <- renderText(...)` | a text |
| `plotOutput("x")` | `output$x <- renderPlot(...)` | a chart, from ggplot2 too |
| `tableOutput("x")` | `output$x <- renderTable(...)` | a table (a data frame) |
| `verbatimTextOutput("x")` | `output$x <- renderPrint(...)` | what the console would write |

The most common mistake when you start is that the ID doesn't match: `textOutput("grade")` in the interface and `output$grades` in the server. Shiny doesn't give any error: the slot stays empty.

### 3 · Why `reactive()`?

You could write the app without `reactive()`, calculating the grade inside each output:

```r
library(shiny)

final_grade <- function(grades, weights) sum(grades * weights)

ui <- fluidPage(
  sliderInput("exam1", "First exam", min = 0, max = 10, value = 6, step = 0.5),
  sliderInput("exam2", "Second exam", min = 0, max = 10, value = 8, step = 0.5),
  sliderInput("weight", "Weight of the first exam", min = 0, max = 1, value = 0.4, step = 0.1),
  textOutput("grade"),
  textOutput("verdict")
)

server <- function(input, output, session) {
  output$grade <- renderText({
    grade <- final_grade(c(input$exam1, input$exam2), c(input$weight, 1 - input$weight))
    paste("Your final grade is", round(grade, 2))
  })
  output$verdict <- renderText({
    grade <- final_grade(c(input$exam1, input$exam2), c(input$weight, 1 - input$weight))
    if (grade >= 5) "You pass" else "You fail"
  })
}

shinyApp(ui, server)
```

```{anywidget} ../widgets/reactivo.mjs
{"config":{"titulo":"Without a reactive expression","etiqueta":"repeating the calculation","idea":"It works just the same, but each output reads the three inputs and calculates the grade on its own: when you move the weight, the grade is calculated twice, once inside each output.","cambios":[{"weight":0.7}]},"archivo":"datos/reactivo/27-shiny-2.json"}
```

It works just the same: same texts, same results. But the graph is different: each output depends on the three inputs and does the calculation on its own, so when you move the weight the grade is calculated **twice**. With a sum you don't notice; with a model that takes a second, the app would take twice as long. And there is another problem, the usual one: the same calculation written twice. If the formula changes one day, you have to remember to change it in both places. `reactive()` is to Shiny what a function is to a program (chapter 5): write once, use many times.

### 4 · Starting it up and sharing it

On your computer, you start an app by running `shinyApp(ui, server)` in the console, or with RStudio's **Run App** button if it is in a file `app.R`. R opens the app in the browser and stays there waiting: it is the server, and as long as the app is open, every movement of a slider travels to R, which calculates and sends back the results.

For other people to use it, the app has to be on a server with R. There are services that do it for you, such as shinyapps.io, from Posit, and you can also set up a server of your own with Shiny Server.

There is a third way, the one behind the button in section 1: **Shinylive**. The whole app runs in the browser, with webR, the same version of R for the browser that this book's lab uses, so you don't need any server with R behind it: a web page is enough. The shinylive package turns an app into a page like that with `shinylive::export("myapp", "site")`. In exchange, the first time it takes a few seconds to load R, and not all packages work in the browser.

::::{div}
:class: afondo
### 5 · Buttons, effects and tests

**Calculating only when you click.** Sometimes it isn't a good idea to recalculate with every movement: if the calculation takes a while, the app gets stuck while the user drags the slider. With a button, `actionButton("calculate", "Calculate")`, and `eventReactive()` instead of `reactive()`, the grade is only recalculated when you click:

```r
grade <- eventReactive(input$calculate, {
  final_grade(c(input$exam1, input$exam2), c(input$weight, 1 - input$weight))
})
```

`eventReactive()` depends only on its first argument, the button: moving the sliders no longer makes `grade()` go out of date. With 6 and 8 and weight 0.4, a click gives 7.2; if you move the first exam to 2, it still says 7.2 until you click again, and then it says 5.6.

**Doing things, not calculating values.** `reactive()` and `render…()` calculate something in order to show it. To do something that has an effect, such as saving a file or sending a message when a button is clicked, there are `observe()` and `observeEvent()`: they run when their inputs change, but they don't return anything. And two helpers that are used a lot: `req(input$x)`, so that an output waits until there is a value, and `isolate()`, to read an input without depending on it.

**Testing an app.** You test an app too, with the ideas from chapter 24. `shiny::testServer()` runs the server without a browser: you change the inputs with `session$setInputs()` and check the reactive expressions and the outputs:

```r
library(testthat)
testServer(server, {
  session$setInputs(exam1 = 6, exam2 = 8, weight = 0.4)
  expect_equal(grade(), 7.2)
  expect_equal(output$grade, "Your final grade is 7.2")
  session$setInputs(exam2 = 2)
  expect_equal(output$verdict, "You fail")
})
```

With the second exam at 2, the grade is $6 \cdot 0.4 + 2 \cdot 0.6 = 3.6$, and the verdict, “You fail”: the test passes. The data for this chapter's viewer was generated with `testServer()`: changing inputs and noting down what was run.

**Large apps.** When an app grows, you split it into **modules**, pieces of interface and server that are reused, like functions; and you can put it in a package (chapter 26), with its tests. For the way it looks, the bslib package comes with modern layouts, such as `page_sidebar()`, with the controls in a sidebar, and color themes.
::::

:::{admonition} The same idea in three languages
:class: seealso
Shiny exists for Python too, with the same reactive model and other names. The calculator, cut down to one text:

```r
grade <- reactive({
  input$exam1 * input$weight + input$exam2 * (1 - input$weight)
})
output$text <- renderText({
  paste("Your final grade is", round(grade(), 2))
})
```

```python
@reactive.calc
def grade():
    return input.exam1() * input.weight() + input.exam2() * (1 - input.weight())

@render.text
def text():
    return f"Your final grade is {round(grade(), 2)}"
```

In R, the inputs are read as `input$exam1`; in Python, they are called like functions, `input.exam1()`. The reactive expression is a function with the decorator `@reactive.calc`, and each output, a function with `@render.text`, whose name is the ID of the slot in the interface. In Julia, one of the best-known frameworks for interactive web apps is Genie, which follows the same idea of reactive inputs and outputs, with its own syntax.
:::

## Connections

- Reactivity is the idea of **functions** (chapter 5) carried over to time: `reactive()` is a calculation written once, which is repeated only when its data changes.
- The outputs of an app are the usual ones: texts, **dplyr** tables (chapter 13) and **ggplot2** charts (chapter 15), inside a `render…()` function.
- An app is **tested** with `testServer()` and the expectations from testthat (chapter 24), and it can be **packaged** (chapter 26).
- A Quarto **report** (chapter 25) is a photo that is generated again; a Shiny app responds live. And Quarto can hold pieces of Shiny inside, for documents that mix the two things.
- Shinylive uses webR, the same R for the browser as the book's **lab**.

## What is still missing

This chapter closes part V, and with it the journey through R: from the calculator in chapter 1 to a web application that responds right away, by way of vectors, tables, charts, models, environments, functions that let you know, reports and packages. But each chapter has looked at one piece. What happens when you have to put them all together to answer a real question, from raw data to a result that someone else can use? That is a [**project**](28-penguin-project.md), and it is what comes now.

## Exercises

1. **Who depends on whom.** In the app from section 1, if you add an output `output$average <- renderText(mean(c(input$exam1, input$exam2)))`, which inputs make it go out of date? And the weight?

2. **The empty slot.** An app has `textOutput("result")` in the interface and `output$results <- renderText(...)` in the server. What do you see on the page? Why doesn't it give any error?

3. **Predict the verdict.** In the app from section 1, with the sliders at 6, 8 and 0.4, you move the weight to 1. What do the two texts say? Is the chart drawn again?

4. **A new input.** Add to the app a `numericInput("pass_mark", "Grade needed to pass", value = 5)`, and make the verdict use that value instead of the 5. Which outputs go out of date now when that number changes?

5. **Without `reactive()`, how many times?** In the app from section 3, without a reactive expression, how many times does `final_grade()` run when the app starts? And in the one from section 1?

6. **Sharing.** You want your students to use the app from home, without installing R. Explain two ways of doing it and one advantage of each.

:::{div}
:class: afondo
7. **With a button.** In the version with `eventReactive()` from section 5, with 6, 8 and 0.4 and a first click on “Calculate”, you move the second exam to 10 and the weight to 0.5, without clicking. What does the app say? And after you click?

8. **A test at the boundary.** Write with `testServer()` a test that checks that, with 5, 5 and weight 0.3, the app says “You pass”. Why is it an especially useful test?
:::

## Answers

1. The two exams: `output$average` reads `input$exam1` and `input$exam2`. The weight doesn't affect it, because it doesn't read it; when you move it, `output$average` isn't calculated again.
2. The slot stays empty. Shiny connects the two parts by the ID, and `"result"` isn't `"results"`: the server calculates an output that nobody shows, and the slot receives nothing. It isn't an R error, so there is no message; that is why it is worth checking the IDs carefully.
3. With weight 1 only the first exam counts: “Your final grade is 6” and “You pass”. The chart isn't drawn again, because it doesn't read the weight.
4. In the server, `if (grade() >= input$pass_mark) "You pass" else "You fail"`. When that number changes, only `output$verdict` goes out of date: neither `grade()` nor the other outputs read it.
5. When it starts, twice in the app without `reactive()`, once for each output that calculates it; in the one from section 1, only once, inside `grade()`, which the two outputs share.
6. For example: publish it on a server with R, such as shinyapps.io, which works with any package and loads fast; or turn it into a page with Shinylive, which doesn't need any server with R and can be put on any website, in exchange for taking a few seconds to load the first time.

:::{div}
:class: afondo
7. It still says 7.2: until you click, `grade()` doesn't go out of date, even though the sliders have changed. When you click, $6 \cdot 0.5 + 10 \cdot 0.5 = 8$: “Your final grade is 8”.
8. For example:

   ```r
   testServer(server, {
     session$setInputs(exam1 = 5, exam2 = 5, weight = 0.3)
     expect_equal(grade(), 5)
     expect_equal(output$verdict, "You pass")
   })
   ```

   It is a test at the **boundary**, like the one for `passes()` in chapter 24: the grade is exactly 5, and the verdict depends on the app using `>=` and not `>`. Besides, the grade comes from multiplying and adding decimals, $5 \cdot 0.3 + 5 \cdot 0.7$: here it gives exactly 5, because `sum()` adds very carefully, but with other operations it could end up a hair below (chapter 1), and the test would find it.
:::
