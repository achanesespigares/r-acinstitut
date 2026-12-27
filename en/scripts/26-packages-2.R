# Script for chapter 26, “In depth”: internal functions, versions and test coverage.
# English version of herramientas/guiones/26-paquetes-2.R. It starts from the package in section 1, which the first step
# puts together all at once.

sys.source(file.path(RAIZ, "herramientas", "guiones", "26-packages-1.R"), envir = environment())
p1 <- pasos

FUNCTION2 <- c(FUNCTION[1:14], "  check_weights(weights)", FUNCTION[15:length(FUNCTION)])
HELPER <- c(
"# Checks that the weights add up to 1. It is an internal function: it isn't exported.",
"#' @noRd",
"check_weights <- function(weights) {",
"  if (abs(sum(weights) - 1) > 1e-8) {",
"    stop(\"the weights add up to \", sum(weights), \", not 1\")",
"  }",
"  invisible(TRUE)",
"}")

pasos <- list(
  list(orden = "# the package from section 1: function, documentation and tests", mostrar = NULL, rotulo = NULL,
       nota = "We start from the package in section 1, already finished: `final_grade()`, its documentation and its four checks.",
       hacer = function() {
         invisible(capture.output(for (k in c(1:4, 6:8)) suppressMessages(p1[[k]]$hacer())))
         invisible()
       }),
  list(orden = "# you add R/utils.R, with an internal function,\n# and final_grade() calls it", mostrar = "R/utils.R",
       nota = "An **internal** function: `check_weights()` helps `final_grade()`, but it isn't for people who use the package. Its documentation has `@noRd` and doesn't have `@export`. In `R/final_grade.R`, `final_grade()` calls it after checking the lengths.",
       hacer = function() { writeLines(HELPER, "R/utils.R"); writeLines(FUNCTION2, "R/final_grade.R"); invisible() }),
  list(orden = "devtools::document()", mostrar = "NAMESPACE",
       nota = "`document()` reads the comments again. The `NAMESPACE` doesn't change: it still exports only `final_grade()`. And `@noRd` keeps `check_weights()` from having a help page.",
       hacer = function() invisible(devtools::document())),
  list(orden = 'usethis::use_news_md()\nusethis::use_version("minor")', mostrar = "DESCRIPTION",
       nota = "Before you share the package, you give it a **version** and note down the changes. `use_news_md()` creates `NEWS.md`, the diary of changes, and `use_version(\"minor\")` raises the version from `0.0.0.9000` to `0.1.0`. Versions have three numbers: the first changes when something stops working as it did before; the second, when something new is added; the third, when a bug is fixed.",
       hacer = function() { usethis::use_news_md(open = FALSE); usethis::use_version("minor", push = FALSE); invisible() }),
  list(orden = 'devtools::install()\nlibrary(grades)\nfinal_grade(c(6, 8), c(0.5, 0.6))\ncheck_weights(c(0.5, 0.6))\ngrades:::check_weights(c(0.5, 0.6))', mostrar = NULL,
       nota = "Once the package is installed, `final_grade()` with weights that add up to 1.1 stops: the error is raised by `check_weights(weights)`, which works on the inside. But you can't call `check_weights()` directly: it isn't exported, and R doesn't find it. With three colons, `grades:::check_weights()`, you do get to it all the same: that is fine for investigating, but not for using it in a program, because an internal function can change without warning.",
       hacer = function() {
         install_apart()
         try(pkgload::unload("grades"), silent = TRUE)
         library(grades, lib.loc = LIB)
         # each command, as in the console: the error, with the call it stores (R writes it, not us)
         console <- function(txt) {
           cat(">", txt, "\n")
           tryCatch(print(eval(str2lang(txt), globalenv())), error = function(e)
             cat("Error in ", paste(deparse(conditionCall(e)), collapse = " "), " : ", conditionMessage(e), "\n", sep = ""))
         }
         console("final_grade(c(6, 8), c(0.5, 0.6))")
         console("check_weights(c(0.5, 0.6))")
         console("grades:::check_weights(c(0.5, 0.6))")
         invisible()
       }),
  list(orden = "covr::package_coverage()", mostrar = "R/utils.R", resaltar = 5,
       nota = "`package_coverage()`, from the covr package, runs the tests and notes down which lines of the code have been run. `final_grade.R` is 100% covered, but `utils.R` only 66.67%: line 5, the `stop()` for weights that don't add up to 1, isn't run by any test. That is exactly the kind of place where an error that nobody has looked for could be hiding. What is missing is a test such as `expect_error(final_grade(c(6, 8), c(0.5, 0.6)), \"not 1\")`.",
       hacer = function() {
         cob <- covr::package_coverage(PAQUETE, quiet = TRUE)
         print(cob)
         z <- covr::zero_coverage(cob)
         cat("\nLines that no test runs:\n")
         for (k in seq_len(nrow(z))) cat("  ", z$filename[k], ", line ", z$line[k], "\n", sep = "")
         invisible()
       })
)
PAQUETE <- NULL
