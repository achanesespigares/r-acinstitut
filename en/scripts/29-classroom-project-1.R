# Script for project 2: the grades package becomes a tool for the classroom.
# English version of herramientas/guiones/29-proyecto-aula-1.R. It starts from the package in chapter 26 (which the first
# step puts together all at once) and adds needed_grade(), writing the tests before the function, a Shiny app and a vignette.

sys.source(file.path(RAIZ, "herramientas", "guiones", "26-packages-1.R"), envir = environment())
p1 <- pasos

TESTS_NG <- c(
'test_that("needed_grade calculates what is missing", {',
'  expect_equal(needed_grade(c(6, 4), c(0.3, 0.3, 0.4)), 5)',
'  expect_equal(needed_grade(c(3, 2), c(0.3, 0.3, 0.4)), 8.75)',
'  expect_equal(needed_grade(c(6, 4), c(0.3, 0.3, 0.4), target = 7), 10)',
'})',
'',
'test_that("needed_grade never goes below 0 and can go above 10", {',
'  expect_equal(needed_grade(c(9, 8), c(0.3, 0.3, 0.4)), 0)',
'  expect_gt(needed_grade(c(2, 1), c(0.3, 0.3, 0.4)), 10)',
'})',
'',
'test_that("needed_grade stops if the weights are wrong", {',
'  expect_error(needed_grade(c(6, 4), c(0.5, 0.5)), "one more weight")',
'  expect_error(needed_grade(c(6, 4), c(0.3, 0.3, 0.3)), "not 1")',
'})')

FUNCTION_NG <- c(
"#' Grade needed on the last exam",
"#'",
"#' Calculates what grade you need on the last exam to reach a final grade.",
"#'",
"#' @param grades The grades on the exams you have already taken.",
"#' @param weights The weights of all the exams: one more than `grades`, for the last one.",
"#' @param target The final grade you want to reach. By default, 5.",
"#' @return The grade you need. If it is 0, you have already reached the target; if it is above 10, you can't reach it.",
"#' @export",
"#' @examples",
"#' needed_grade(c(6, 4), c(0.3, 0.3, 0.4))",
"needed_grade <- function(grades, weights, target = 5) {",
"  if (length(weights) != length(grades) + 1) {",
"    stop(\"there has to be one more weight than grades: the last exam’s\")",
"  }",
"  if (abs(sum(weights) - 1) > 1e-8) {",
"    stop(\"the weights add up to \", sum(weights), \", not 1\")",
"  }",
"  done <- sum(grades * weights[seq_along(grades)])",
"  needed <- (target - done) / weights[length(weights)]",
"  max(needed, 0)",
"}")

APP <- c(
"#' Grade calculator",
"#'",
"#' Opens a Shiny app that calculates what grade you need on the last exam.",
"#'",
"#' @export",
"calculator <- function() {",
"  ui <- shiny::fluidPage(",
"    shiny::titlePanel(\"What grade do I need?\"),",
"    shiny::sliderInput(\"exam1\", \"First exam (30%)\", min = 0, max = 10, value = 6, step = 0.5),",
"    shiny::sliderInput(\"exam2\", \"Second exam (30%)\", min = 0, max = 10, value = 4, step = 0.5),",
"    shiny::sliderInput(\"target\", \"Final grade I want\", min = 5, max = 10, value = 5, step = 0.5),",
"    shiny::textOutput(\"result\"),",
"    shiny::textOutput(\"advice\")",
"  )",
"  server <- function(input, output, session) {",
"    needed <- shiny::reactive({",
"      needed_grade(c(input$exam1, input$exam2), c(0.3, 0.3, 0.4), input$target)",
"    })",
"    output$result <- shiny::renderText({",
"      paste(\"On the last exam (40%) you need\", round(needed(), 2))",
"    })",
"    output$advice <- shiny::renderText({",
"      if (needed() > 10) \"Not even with a 10: you won’t make it this term.\"",
"      else if (needed() == 0) \"You already have it, whatever happens.\"",
"      else \"It can be done.\"",
"    })",
"  }",
"  shiny::shinyApp(ui, server)",
"}")

VIGNETTE <- c(
"---",
"title: \"Working out grades with grades\"",
"output: rmarkdown::html_vignette",
"vignette: >",
"  %\\VignetteIndexEntry{Working out grades with grades}",
"  %\\VignetteEngine{knitr::rmarkdown}",
"  %\\VignetteEncoding{UTF-8}",
"---",
"",
"```{r, include = FALSE}",
"knitr::opts_chunk$set(collapse = TRUE, comment = \"#>\")",
"```",
"",
"The grades package does two calculations that every student does at some point.",
"",
"```{r}",
"library(grades)",
"```",
"",
"The final grade in a subject, from the grades and their weights:",
"",
"```{r}",
"final_grade(c(6, 4, 5), c(0.3, 0.3, 0.4))",
"```",
"",
"And what grade you need on the last exam to pass, or to reach another grade:",
"",
"```{r}",
"needed_grade(c(6, 4), c(0.3, 0.3, 0.4))",
"needed_grade(c(6, 4), c(0.3, 0.3, 0.4), target = 7)",
"```",
"",
"If you don't want to write code, `calculator()` opens an app with sliders.")

# R CMD check asks for the code (not the comments) to be ASCII: characters such as the curly apostrophe,
# inside texts, are written with their code, \\u2019
ascii_code <- function(lines) ifelse(grepl("^#'", lines), lines, gsub("\u2019", "\\u2019", lines, fixed = TRUE))

pasos <- list(
  list(orden = "# the grades package from chapter 26: final_grade(), its help page and its tests", mostrar = NULL,
       nota = "We start from the `grades` package in chapter 26, already finished: `final_grade()`, its documentation and its tests.",
       hacer = function() { invisible(capture.output(for (k in c(1:4, 6:8)) suppressMessages(p1[[k]]$hacer()))) }),
  list(orden = 'usethis::use_test("needed_grade")\n# you write the tests BEFORE the function', mostrar = "tests/testthat/test-needed_grade.R",
       nota = "This time we write the **tests before the function**. They say what `needed_grade()` has to do: with a 6 and a 4 on the first two exams (30% each), you need a 5 on the last one (40%) to pass; with a 3 and a 2, an 8.75; if you have already made it, 0; if you can't make it, more than 10; and if the weights are wrong, an error.",
       hacer = function() { usethis::use_test("needed_grade", open = FALSE); writeLines(TESTS_NG, "tests/testthat/test-needed_grade.R"); invisible() }),
  list(orden = "devtools::test()", mostrar = NULL, nota = "All three new tests fail: `could not find function \"needed_grade\"`, because the function doesn't exist yet. That is what we expected. The ones for `final_grade()` still pass: the package isn't broken. Now we know exactly what we have to write to turn everything green.",
       hacer = function() { r <- devtools::test(stop_on_failure = FALSE); invisible() }),
  list(orden = 'usethis::use_r("needed_grade")\n# you write the function, with its help page', mostrar = "R/needed_grade.R", nota = "`needed_grade()` first checks the data (one more weight than grades, and that they add up to 1), calculates what you already have, `done`, and solves for the grade on the last exam: what is missing to reach the target, divided by the weight of the last exam. If you have already made it, the result would be negative, and `max(needed, 0)` leaves it at 0.",
       hacer = function() { usethis::use_r("needed_grade", open = FALSE); writeLines(FUNCTION_NG, "R/needed_grade.R"); invisible() }),
  list(orden = "devtools::test()", mostrar = NULL, nota = "Now all eleven checks pass: the four for `final_grade()` and the seven new ones. Writing the tests first has an advantage: it makes you think about what the function has to do, odd cases included, before you think about how.",
       hacer = function() { devtools::test(); invisible() }),
  list(orden = 'usethis::use_package("shiny")\nusethis::use_r("calculator")\n# you write the app', mostrar = "R/calculator.R", nota = "The Shiny app goes inside the package, in a function: `calculator()` builds the interface and the server and returns the app. As it uses Shiny, `use_package(\"shiny\")` adds it to `Imports` in the `DESCRIPTION`, and in the code every Shiny function is written with `shiny::`. The app calls `needed_grade()`, the package's own function.",
       hacer = function() { usethis::use_package("shiny"); usethis::use_r("calculator", open = FALSE); writeLines(APP, "R/calculator.R"); invisible() }),
  list(orden = 'usethis::use_vignette("grades")\n# you write the vignette', mostrar = "vignettes/grades.Rmd", nota = "The **vignette** tells how to use the whole package, with examples that are run when it is built. `use_vignette()` creates it and adds to the `DESCRIPTION` what is needed to build it, knitr and rmarkdown.",
       hacer = function() { usethis::use_vignette("grades", "Working out grades with grades"); writeLines(VIGNETTE, "vignettes/grades.Rmd"); invisible() }),
  list(orden = "devtools::document()\ndevtools::check()", mostrar = NULL, nota = "`check()` gives a **warning**: the code has characters that aren't ASCII, the curly apostrophes in “exam’s” and “won’t”, the ones that word processors put in by themselves. A package has to work on any computer, including the ones that don't use the same character encoding, and that is why CRAN requires the code to be ASCII. The comments, such as the `#'` documentation, can have them.",
       hacer = function() { suppressMessages(devtools::document()); r <- devtools::check(manual = FALSE, quiet = TRUE, error_on = "never"); print(r); invisible() }),
  list(orden = "# you change ’ to \\u2019 in the strings in the code\ndevtools::check()", mostrar = "R/calculator.R", nota = "Inside the strings in the code, each character that isn't ASCII is written with its code: `\\u2019` is the curly apostrophe, ’. R turns it back into the character when it reads the code, so the app shows “you won’t make it this term” just as before. Now `check()` gives 0 errors, 0 warnings and 0 notes.",
       hacer = function() {
         writeLines(ascii_code(APP), "R/calculator.R"); writeLines(ascii_code(FUNCTION_NG), "R/needed_grade.R")
         r <- devtools::check(manual = FALSE, quiet = TRUE, error_on = "never"); print(r); invisible()
       }),
  list(orden = 'devtools::install(build_vignettes = TRUE)\nlibrary(grades)\nneeded_grade(c(6, 4), c(0.3, 0.3, 0.4))\nneeded_grade(c(2, 1), c(0.3, 0.3, 0.4))\n# calculator() opens the app', mostrar = NULL, nota = "Installed, with the vignette built: `needed_grade(c(6, 4), c(0.3, 0.3, 0.4))` gives 5, and with a 2 and a 1, 10.25, more than 10: you can no longer pass that term. `vignette(\"grades\")` opens the vignette and `calculator()`, the app.",
       hacer = function() {
         install_apart(", build_vignettes = TRUE")
         try(pkgload::unload("grades"), silent = TRUE)
         library(grades, lib.loc = LIB)
         cat("✔ grades installed, with its vignette\n")
         print(needed_grade(c(6, 4), c(0.3, 0.3, 0.4)))
         print(needed_grade(c(2, 1), c(0.3, 0.3, 0.4)))
         invisible()
       })
)
PAQUETE <- NULL
