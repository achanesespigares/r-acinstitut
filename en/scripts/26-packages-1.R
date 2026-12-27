# Script for chapter 26, section 1: a package from start to finish.
# English version of herramientas/guiones/26-paquetes-1.R. The package recorder (herramientas/paquete.R) runs it in a
# temporary folder: BASE is that folder and LIB, an empty library where the package is installed at the end.

FUNCTION <- c(
"#' Weighted final grade",
"#'",
"#' Multiplies each grade by its weight and adds up the results.",
"#'",
"#' @param grades A vector of grades, from 0 to 10.",
"#' @param weights A vector of weights, as long as `grades`.",
"#' @return A number: the final grade.",
"#' @export",
"#' @examples",
"#' final_grade(c(6, 8), c(0.4, 0.6))",
"final_grade <- function(grades, weights) {",
"  if (length(grades) != length(weights)) {",
"    stop(\"there are \", length(grades), \" grades and \", length(weights), \" weights\")",
"  }",
"  if (any(grades < 0 | grades > 10)) {",
"    warning(\"there are grades outside 0-10\")",
"  }",
"  sum(grades * weights)",
"}")

TESTS <- c(
'test_that("final_grade calculates the weighted mean", {',
'  expect_equal(final_grade(c(6, 8), c(0.4, 0.6)), 7.2)',
'  expect_equal(final_grade(c(6, 7), c(0.3, 0.7)), 6.7)',
'})',
'',
'test_that("final_grade warns and stops when it should", {',
'  expect_warning(final_grade(c(6, 11), c(0.4, 0.6)), "outside 0-10")',
'  expect_error(final_grade(c(6, 8), c(0.2, 0.3, 0.5)), "2 grades and 3 weights")',
'})')

# devtools::install(), run for real, but in an R session of its own: it doesn't work while the recorder is collecting what the
# console writes. R_LIBS_USER, which the recorder sets, points to LIB.
install_apart <- function(more = "") {
  f <- system2("Rscript", c("-e", shQuote(paste0("devtools::install(quiet = TRUE, upgrade = FALSE, dependencies = FALSE", more, ")"))), stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(f, "status"))) stop(paste(f, collapse = "\n"))
}

pasos <- list(
  list(orden = 'usethis::create_package("grades")', mostrar = "DESCRIPTION",
       nota = "`create_package()` creates the folder `grades/` with the bare skeleton of a package: the folder `R/`, empty, where the code will go; the `DESCRIPTION`, the package's ID card (name, title, version, author, license); and the `NAMESPACE`, which will say what functions people who use the package can see. The version, `0.0.0.9000`, shows that it is in development.",
       hacer = function() {
         old <- options(cli.width = 200); on.exit(options(old))   # the temporary path is long: without this, a line breaks in two
         usethis::create_package(file.path(BASE, "grades"), open = FALSE, rstudio = FALSE, fields = list(
           Title = "Weighted Grades", Description = "Calculates final grades from grades and weights.",
           `Authors@R` = 'person("Ana", "García", email = "ana@example.com", role = c("aut", "cre"))'))
         PAQUETE <<- file.path(BASE, "grades"); setwd(PAQUETE); usethis::proj_set(PAQUETE)
         invisible()
       }),
  list(orden = 'usethis::use_mit_license("Ana García")', mostrar = "LICENSE", nota = "Every package needs a **license**, which says what other people can do with it. `use_mit_license()` chooses the MIT license, a very permissive one: anyone can use the package and change it as long as they keep the copyright notice. It writes the file `LICENSE` and notes the license down in the `DESCRIPTION`.",
       hacer = function() invisible(usethis::use_mit_license("Ana García"))),
  list(orden = 'usethis::use_r("final_grade")', mostrar = "R/final_grade.R", nota = "`use_r(\"final_grade\")` creates the file `R/final_grade.R`, empty. The code of a package lives in `.R` files inside `R/`, one for each topic, and it isn't run like a script: each file defines functions.",
       hacer = function() invisible(usethis::use_r("final_grade", open = FALSE))),
  list(orden = "# you write the function, with its documentation, in R/final_grade.R", mostrar = "R/final_grade.R", nota = "We write the function from chapter 24 and, above it, its **documentation**: the lines that start with `#'` are special roxygen2 comments. `@param` describes each argument; `@return`, what it returns; `@examples`, an example; and `@export` says that the function is for people who use the package.",
       hacer = function() writeLines(FUNCTION, "R/final_grade.R")),
  list(orden = 'devtools::load_all()\nfinal_grade(c(6, 8), c(0.4, 0.6))', mostrar = NULL, nota = "`load_all()` loads the package just as it is, without installing it, so that you can try it out while you write it: it is like using `source()` on all the files in `R/`, but inside the package's own space. `final_grade()` already works: 7.2.",
       hacer = function() { devtools::load_all(quiet = FALSE); print(final_grade(c(6, 8), c(0.4, 0.6))); invisible() }),
  list(orden = "devtools::document()", mostrar = "NAMESPACE", nota = "`document()` reads the `#'` comments and writes two things. The help page, `man/final_grade.Rd`, in the format R understands. And the `NAMESPACE`, which now says `export(final_grade)`: that is the function people will see when they load the package. You don't touch those two files by hand; `document()` writes them again every time the comments change.",
       hacer = function() invisible(devtools::document())),
  list(orden = "usethis::use_testthat(3)", mostrar = "tests/testthat.R", nota = "`use_testthat(3)` sets up the tests: it creates `tests/testthat/`, where they will go, and `tests/testthat.R`, which starts them when the package is checked. It also notes testthat down in the `DESCRIPTION`, under `Suggests`: you need it to test the package, not to use it.",
       hacer = function() invisible(usethis::use_testthat(3))),
  list(orden = 'usethis::use_test("final_grade")\n# you write the tests from chapter 24', mostrar = "tests/testthat/test-final_grade.R", nota = "`use_test(\"final_grade\")` creates the test file for `final_grade.R`, with an example that you have to change. In it we put the two tests from chapter 24, with their four checks. Each file in `R/` has its own test file with the same name.",
       hacer = function() { usethis::use_test("final_grade", open = FALSE); writeLines(TESTS, "tests/testthat/test-final_grade.R"); invisible() }),
  list(orden = "devtools::test()", mostrar = NULL, nota = "`test()` loads the package and runs all the tests in `tests/testthat/`. The four checks pass: `[ FAIL 0 | WARN 0 | SKIP 0 | PASS 4 ]`. This is the command you repeat every time you change something.",
       hacer = function() invisible(devtools::test())),
  list(orden = "devtools::check()", mostrar = NULL, nota = "`check()` is the full review, the one that CRAN, R's great repository of packages, asks for: it builds the package and checks that the `DESCRIPTION` is right, that each exported function has its help page, that the examples work and that the tests pass. There are dozens of checks. Result: 0 errors, 0 warnings and 0 notes.",
       hacer = function() { r <- devtools::check(manual = FALSE, quiet = TRUE, error_on = "never"); print(r); invisible() }),
  list(orden = 'devtools::install()\nlibrary(grades)\nfinal_grade(c(6, 8), c(0.4, 0.6))\n?final_grade', mostrar = "man/final_grade.Rd", rotulo = "The help page: ?final_grade", nota = "`install()` installs the package in R's library, as if it were dplyr. From now on, in any project, `library(grades)` loads it and `final_grade()` works, without copying anything. And `?final_grade` opens the help page that roxygen2 wrote from the comments.",
       hacer = function() {
         install_apart()
         cat("✔ grades installed\n")
         try(pkgload::unload("grades"), silent = TRUE)
         library(grades, lib.loc = LIB)
         print(final_grade(c(6, 8), c(0.4, 0.6)))
         invisible()
       },
       texto_mostrar = function() {
         t <- capture.output(tools::Rd2txt(file.path(PAQUETE, "man", "final_grade.Rd"), options = list(underline_titles = FALSE)))
         paste(gsub("_\b", "", t), collapse = "\n")
       })
)
PAQUETE <- NULL
