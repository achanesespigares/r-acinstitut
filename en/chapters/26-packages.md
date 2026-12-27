---
title: "Packages: your code, ready to install"
subtitle: Functions, documentation and tests together, to use them in any project
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In a workshop there are loose tools on the table and tools in a box. The loose ones work just as well, but every time you move to another job you have to look for them, and there is always one missing. The box has a place for each tool, a label on the lid with what it holds and some instructions inside. You take the whole thing with you, and if someone asks for it, you lend it just as it is.

Our functions are still loose on the table. `final_grade()` lives in the report from chapter 25; if we want it in another report, we copy it and paste it. And if one day we fix it, we have to remember to fix all the copies.

## The question

How do you put functions, their documentation and their tests together in a single piece that can be installed with one command, like dplyr or ggplot2? What files are inside, and who writes them? And how do you check that everything is right before you give it to someone else?

## The idea

An R **package** is a folder with a fixed shape. The bare minimum is this:

- `DESCRIPTION`: the package's ID card, with its name, title, version, authors, license and the packages it needs;
- `R/`: the code, in `.R` files that define functions;
- `NAMESPACE`: the list of functions that people see when they load the package, the **exported** ones;
- `man/`: the help pages, the ones that `?final_grade` opens;
- `tests/testthat/`: the tests from chapter 24.

You don't have to write that structure by hand. Two packages look after it for us: **usethis** creates the files (`create_package()`, `use_r()`, `use_test()`…) and **devtools** does the daily work: `load_all()` to try things out, `document()` to write the help pages, `test()` to run the tests, `check()` for the full review and `install()` to install. The documentation is written in special comments above each function, which start with `#'`; the package **roxygen2** turns them into the help pages and the `NAMESPACE`.

:::{important} The work cycle
Write the code in `R/`, `load_all()` to try it out, `document()` if the `#'` comments have changed, and `test()`. And again. And before you share it, `check()`. That way, the package doesn't depend on what you have in your session: everything it needs is written in its files, like a Quarto report.
:::

## Building it

### 1 · A package from start to finish

This is the star program of the chapter: eleven steps that turn `final_grade()`, the function from chapter 24, into a package that is installed, documented and tested. Almost all of them are commands you type in the R console; in two of them, you also write in a file. The viewer shows what happened when we really ran them, in a test folder.

:::{tip} Predict
After `create_package("grades")`, what files do you think there are in the folder? And which of the commands writes the help page for `final_grade()`? Look at it in the file tree, step by step.
:::

```{anywidget} ../widgets/paquete.mjs
{"config":{"titulo":"A package from start to finish","etiqueta":"usethis · devtools","idea":"Each command creates or changes files in the folder grades/. Look at the tree: what is new has the label “new”; what changes, “changed”. On the right, the file that matters in each step and what the console writes.","guion":"26-packages-1"},"archivo":"datos/paquetes/26-packages-1.json"}
```

The eleven steps, in four stages:

- **The skeleton.** `create_package("grades")` creates the folder with `DESCRIPTION`, `NAMESPACE` and `R/`, empty. `use_mit_license()` adds the license, which you have to have: without it, nobody knows what they can do with your code.
- **The code and its help page.** `use_r("final_grade")` creates `R/final_grade.R`, and in it we write the function with its documentation above it:

  ```r
  #' Weighted final grade
  #'
  #' Multiplies each grade by its weight and adds up the results.
  #'
  #' @param grades A vector of grades, from 0 to 10.
  #' @param weights A vector of weights, as long as `grades`.
  #' @return A number: the final grade.
  #' @export
  #' @examples
  #' final_grade(c(6, 8), c(0.4, 0.6))
  ```

  The first line is the title; the next one, the description. Each `@` is a roxygen2 tag: `@param` describes an argument, `@return` says what it returns, `@examples` gives an example and `@export` makes the function visible to people who use the package.
- **Trying it out while you write.** `load_all()` loads the package without installing it, and `final_grade(c(6, 8), c(0.4, 0.6))` already gives 7.2. `document()` reads the comments and writes two files: the help page, `man/final_grade.Rd`, and the `NAMESPACE`, which now says `export(final_grade)`. Then `use_testthat(3)` and `use_test("final_grade")` set up the tests, and in `tests/testthat/test-final_grade.R` we put the ones from chapter 24. `test()` runs them: `[ FAIL 0 | WARN 0 | SKIP 0 | PASS 4 ]`.
- **Reviewing and installing.** `check()` does the full review, the one asked of any package before it is published: it builds the package, runs the examples and the tests, and checks that the `DESCRIPTION` is right and that everything that is exported has its help page. The result is `0 errors ✔ | 0 warnings ✔ | 0 notes ✔`. Finally, `install()` installs it in R's library.

From that moment on, in any project, `library(grades)` and `final_grade()` work, like those of any other package. And `?final_grade` opens the help page that roxygen2 wrote, with its description, its arguments and its example. We haven't written either the `NAMESPACE` or the help page by hand: both come from the `#'` comments, and that is why they are always up to date with the code.

### 2 · Inside the DESCRIPTION

The `DESCRIPTION` of the finished package says this:

```text
Package: grades
Title: Weighted Grades
Version: 0.0.0.9000
Authors@R: 
    person("Ana", "García", , "ana@example.com", role = c("aut", "cre"))
Description: Calculates final grades from grades and weights.
License: MIT + file LICENSE
Config/roxygen2/version: 8.1.2
Encoding: UTF-8
Roxygen: list(markdown = TRUE)
Suggests: 
    testthat (>= 3.0.0)
Config/testthat/edition: 3
```

- `Package`, `Title` and `Description` say what it is. The title has a capital letter on every important word, like the title of a book: it is a rule for R packages.
- `Version`: `0.0.0.9000` means “in development, not published yet”.
- `Authors@R` says who made it, with their role: `aut`, author; `cre`, the person who maintains it and the one you write to if something fails.
- `License`, the license.
- `Suggests` lists the packages needed for something optional, such as running the tests. The ones the package needs in order to work go in another field, `Imports`, and you add them with `usethis::use_package()`: with `use_package("dplyr")`, dplyr goes into `Imports`, and usethis reminds you that in the code you have to call its functions with `dplyr::`, as in `dplyr::filter()`.

### 3 · Sharing it

Installed on your computer, the package already works in all your projects. To give it to other people there are three ways, from the least to the most demanding:

- **A file.** `devtools::build()` packs it into a single file, `grades_0.0.0.9000.tar.gz`, which can be sent and installed with `install.packages("grades_0.0.0.9000.tar.gz", repos = NULL)`.
- **GitHub.** If the package folder is in a GitHub repository, anyone can install it with `pak::pak("user/grades")` or with `remotes::install_github("user/grades")`. It is the usual way while a package is growing.
- **CRAN**, the official repository of R packages, the one `install.packages("dplyr")` gets them from. At the end of 2025 it had about 23,000 active packages. To get in, you have to pass `check()` without errors or warnings, plus a few more rules, and a team of volunteers reviews each new package.

::::{div}
:class: afondo
### 4 · Internal functions, versions and coverage

**What is exported and what isn't.** Not all the functions in a package are for the people who use it. The ones that help on the inside, without `@export`, are **internal**: the package uses them, but `library()` doesn't show them. That way they can be changed without breaking anyone's programs. It is the idea of environments from chapter 19: each package has its own namespace, and the internal function lives in it, in sight of the package's functions and out of reach of the main program. `grades::final_grade()` calls an exported function with no need for `library()`; with three colons, `grades:::`, you also get to the internal ones.

**Versions.** The versions of a package have three numbers, like `1.4.2`. If a bug is fixed, the third one goes up (`1.4.3`); if something new is added, the second (`1.5.0`); if something stops working as it did before, the first (`2.0.0`). That way, whoever uses the package knows what to expect when they update it. `use_version()` changes the number in the `DESCRIPTION`, and the file `NEWS.md` tells what has changed in each version.

**What part of the code do the tests try out?** The covr package runs the tests and notes down which lines of the code have been run: that is the **coverage**. The lines that no test runs are the ones that may hide errors nobody has looked for.

```{anywidget} ../widgets/paquete.mjs
{"config":{"titulo":"An internal function and the coverage","etiqueta":"in depth · covr","idea":"check_weights() works inside the package, but it isn't exported: library(grades) doesn't show it. covr finds out that no test reaches its stop(): the coverage falls short of 100%.","guion":"26-packages-2"},"archivo":"datos/paquetes/26-packages-2.json"}
```

We start from the package in section 1 and add `check_weights()` to it, in `R/utils.R`, without `@export` and with `@noRd`, so that it has no help page. `final_grade()` calls it to check that the weights add up to 1. After installing it:

- `final_grade(c(6, 8), c(0.5, 0.6))` stops with the error from `check_weights(weights)`: “the weights add up to 1.1, not 1”;
- `check_weights()`, just like that, gives “could not find function”: it isn't exported;
- `grades:::check_weights()` does get to it. That is fine for investigating, but not for using it in a program, because an internal function can change or disappear in the next version.

`covr::package_coverage()` says that `final_grade.R` is 100% covered, but `utils.R` only 66.67%, and the package as a whole, 88.89%. The missing line is the one with `stop()`: the tests from chapter 24 always use weights that add up to 1. It is a good reminder that tests have to be tested too.

**Long documentation.** The help page of each function explains that function. To tell how the whole package is used, with an example from start to finish, there are **vignettes**: long documents, like the reports in chapter 25, which are installed with the package and read with `vignette()`. `usethis::use_vignette()` creates one in R Markdown, the ancestor of Quarto; recent versions of the quarto package let you write them in Quarto too. And `usethis::use_pkgdown()` sets up a website with all the documentation of the package: the help page of each function, the vignettes and the news.

**To go further.** All this, and much more, is in *R Packages*, by Hadley Wickham and Jennifer Bryan, free on the web (r-pkgs.org). It is the reference for people who write R packages.
::::

:::{admonition} The same idea in three languages
:class: seealso
All three languages have packages, with the same shape: an ID card, the code, the tests.

```text
R                          Python                        Julia
grades/                    grades/                       Grades/
├─ DESCRIPTION             ├─ pyproject.toml             ├─ Project.toml
├─ NAMESPACE               ├─ src/grades/__init__.py     ├─ src/Grades.jl
├─ R/final_grade.R         └─ tests/test_grades.py       └─ test/runtests.jl
└─ tests/testthat/…
```

| | R | Python | Julia |
|---|---|---|---|
| Create the skeleton | `usethis::create_package("grades")` | by hand, or with tools such as uv | `Pkg.generate("Grades")` |
| What is exported | `@export` → `NAMESPACE` | everything that doesn't start with `_` | `export final_grade` in the module |
| Run the tests | `devtools::test()` | `pytest` | `Pkg.test("Grades")` |
| Install while developing | `devtools::install()` | `pip install -e .` | `Pkg.develop(path = "Grades")` |
| Official repository | CRAN | PyPI | the General registry |

The ID card changes its name (`DESCRIPTION`, `pyproject.toml`, `Project.toml`), but it says the same: name, version, authors and which other packages it depends on. One difference: in Python a package is a folder with `__init__.py`, and in Julia, a **module**, `module Grades … end`, inside `src/Grades.jl`.
:::

## Connections

- A package is the final form of a **function** (chapter 5): written once, documented and ready to use anywhere.
- Each package has its own **namespace**, an environment like the ones in chapter 19: that is why it can have internal functions, and why `dplyr::filter()` and `stats::filter()` don't get mixed up.
- The **tests** from chapter 24 find their place here: `tests/testthat/`, and they are run with `devtools::test()` and inside `check()`.
- **Vignettes** are reports like the ones in chapter 25, which travel with the package.
- `check()` is, like `quarto render` in chapter 25, a way of checking that **everything you need is written down**, and not in your session.

## What is still missing

We now have functions that let us know when something goes wrong, tested, documented and packaged, and reports that write themselves. But whoever uses them has to know R: type `final_grade(c(6, 8), c(0.4, 0.6))` in a console, or generate the report changing a parameter. The teacher in chapter 25 would like her students to move a slider with their grade in each exam and see their final grade right away, without writing a line of code. Can an R analysis be turned into an **interactive web page**, with buttons, sliders and charts that change by themselves? That is what [**Shiny**](27-shiny.md) does, the next chapter.

## Exercises

1. **Everything in its place.** In which file or folder of the package does each of these things go: a new function, its tests, the version number, the help page? Which of them isn't written by hand?

2. **One more function.** You want to add to the package the function `passes()` from chapter 24, already fixed. Write, in order, the commands you would run and the files you would touch until you have it tested.

3. **The forgotten `@export`.** You add `passes()` to the package, but without `@export`. You document it, install it and type `library(grades)` and `passes(5)`. What happens? How do you fix it?

4. **Don't touch the NAMESPACE.** The `NAMESPACE` begins with the line “Generated by roxygen2: do not edit by hand”. Why is it a bad idea to edit it by hand?

5. **Imports or Suggests.** Your package uses `dplyr::filter()` inside a function, and ggplot2 only in a vignette. In which field of the `DESCRIPTION` does each one go, and why?

6. **Version numbers.** Your package is at version `0.1.0`. What version would you give it after each of these changes, one after another? You fix a bug; you add `passes()`; you change the name of `final_grade()` to `weighted_mean()`.

:::{div}
:class: afondo
7. **All the way to 100%.** Write the test that the package in section 4 is missing so that covr gives 100% coverage.

8. **Two colons or three.** What is the difference between `grades::final_grade(...)`, `grades:::check_weights(...)` and typing `library(grades)` and then `final_grade(...)`? Why is it a bad idea to use `:::` in a program?
:::

## Answers

1. The function, in a file in `R/`; its tests, in `tests/testthat/`, in a file with the same name that starts with `test-`; the version, in the `DESCRIPTION`; the help page, in `man/`. The help page isn't written by hand: `devtools::document()` writes it from the function's `#'` comments.
2. `usethis::use_r("passes")` and, in `R/passes.R`, the function with its documentation and `@export`; `devtools::load_all()` to try it out; `devtools::document()` for the help page and the `NAMESPACE`; `usethis::use_test("passes")` and, in `tests/testthat/test-passes.R`, the boundary tests from chapter 24; and `devtools::test()`. Before sharing it, `devtools::check()`.
3. R says `could not find function "passes"`: the function is in the package, but it isn't exported, so `library()` doesn't show it. You fix it by adding `#' @export` above the function, running `devtools::document()` again, which adds `export(passes)` to the `NAMESPACE`, and installing once more.
4. Because `devtools::document()` writes the whole file again from the `#'` comments: any change made by hand is lost the next time. What you have to change is the comments, for example by adding or removing `@export`.
5. dplyr goes in `Imports`: the package needs it in order to work, and when the package is installed, dplyr is installed too. ggplot2 goes in `Suggests`: it is only needed to generate the vignette, not to use the functions. With `usethis::use_package("dplyr")` and `usethis::use_package("ggplot2", "Suggests")` each one goes in its place.
6. `0.1.1` (a fix), `0.2.0` (something new) and `1.0.0`: changing the name of a function breaks the programs that used the old name, and that calls for raising the first number. To make the change smoother, you can keep `final_grade()` as an alias for a few versions, with a warning that it is going to disappear.

:::{div}
:class: afondo
7. A test that uses weights that don't add up to 1:

   ```r
   test_that("final_grade stops if the weights don't add up to 1", {
     expect_error(final_grade(c(6, 8), c(0.5, 0.6)), "not 1")
   })
   ```

   With it, `covr::package_coverage()` gives 100% in both files.
8. `grades::final_grade()` calls an exported function without loading the package with `library()`: R loads its namespace, but it doesn't put its functions in sight of the program. `library(grades)` does put them in sight, and from then on you just have to type `final_grade()`. `grades:::check_weights()` gets to an internal function, one that the package doesn't offer to anyone: its author can change it or remove it in the next version without warning, and then the program that used it breaks.
:::
