---
title: "Environments: where R looks for names"
subtitle: Every name lives somewhere, and every place has a parent
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

If someone in class says “pass me the book”, everybody understands that they mean the book for that subject, the one on the desk. If there isn't one on the desk, you look on the classroom shelf; if there isn't one there either, in the school library. The same words, “the book”, are resolved by looking first at whatever is closest and then farther and farther away, until you find it or there is nowhere left to look.

## The question

When part III closed, a question was left open. In `lm(body_mass_g ~ flipper_length_mm, data = penguins)`, in `aes(x = flipper_length_mm)` or in `filter(penguins, species == "Adelie")`, we write column names without quotes, as if they were variables. But if you write `flipper_length_mm` on its own, R answers `object 'flipper_length_mm' not found`. Where does R look for names? And how do those functions find them?

## The idea

An **environment** is a set of names, each with its value, plus a link to another environment, its **parent**. When R comes across a name, it looks for it in the current environment; if it isn't there, it goes on to the parent, and then to the parent's parent, until it finds it or gets to the end of the chain, the empty environment. Then it stops with `object '…' not found`.

In a program there are several environments at the same time:

- the **global environment**, that of the main program, where the variables you create live;
- one environment **for each call** to a function, which R creates when the function is called and which holds its arguments and its variables. It is the frame the viewer has been drawing since chapter 5;
- the environments of the **packages** that are loaded, and that of **base**, at the end.

The key rule is **lexical scoping**: the parent of a call's environment is the environment where the function was **defined**, not the one it is called from.

:::{important} Looking up a name
1. Is it in the environment of the current call? That one is used.
2. If not, is it in its parent environment, the one where the function was defined? That one is used.
3. If not, R keeps going up: the global environment, the loaded packages and `base`.
4. If it reaches the empty environment without finding it: `object '…' not found`.

From this chapter on, each frame in the viewer says what its **parent environment** is: the place where R will keep looking.
:::

## Building it

### 1 · A name that isn't in the function

This is the key program of the chapter. The function `add_x()` uses `x`, which is neither an argument nor a variable of its own.

:::{tip} Predict
The function is called twice with the same argument, `add_x(1)`. Between one call and the other, `x` goes from 10 to 100. Will both give the same result?
:::

```{code-cell} r
x <- 10
add_x <- function(y) {
  z <- x + y
  z * 2
}
add_x(1)
x <- 100
add_x(1)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Where is x?","etiqueta":"lookup","idea":"Inside add_x() there are only y and z. When the function needs x, R doesn't find it in the frame of the call and goes up to its parent environment, the main program, where x is whatever it is at that moment."},"archivo":"datos/trazas/19-environments-1.json"}
```

In the first call, the frame of `add_x(1)` has `y = 1`. On line 3, R needs `x`:

1. it looks for `x` in the frame of the call, and it isn't there;
2. it goes up to the frame's **parent environment**, the main program, because that is where the function was defined;
3. there, `x` is 10, so `z` is 11 and the function returns **22**.

In the second call the path is the same, but `x` is now 100: `z` is 101 and the function returns **202**. R looks up the value **at the moment it is used**, not when the function is defined. That is why depending on global variables is risky: the function gives different results with the same arguments, depending on what has happened outside.

### 2 · What happens in the function stays in the function

If a function assigns a variable with `<-`, it creates it in **its own** frame, even if there is another one outside with the same name. To change a variable outside, you need a different arrow, `<<-`.

```{code-cell} r
x <- 10
change <- function() {
  x <- 99
  x
}
change()
x
counter <- 0
add_one <- function() {
  counter <<- counter + 1
}
add_one()
add_one()
counter
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"<- and <<-","etiqueta":"local · <<-","idea":"The x in change() is another x, a local one, which disappears when the call ends: the one in the main program is still 10. But <<- looks for counter in the parent environments and changes it there."},"archivo":"datos/trazas/19-environments-2.json"}
```

- Inside `change()`, `x <- 99` creates a **new** `x`, in the frame of the call. While the function runs, there are two variables `x` at the same time: the local one, which is 99, and the one in the main program, which is 10. The local one **hides** the other: inside the function, `x` is 99, because R finds it in the first place it looks.
- The function returns 99 and its frame disappears. Outside, `x` is still **10**: the function hasn't touched it.
- `counter <<- counter + 1` is different. The double arrow doesn't create a local variable: it looks for `counter` in the parent environments and changes it **there**. After two calls, `counter` is **2** in the main program.

:::{warning} `<<-`, with care
A function that changes variables outside is hard to follow: to know what it does, you have to look at everything around it. The normal thing in R is for a function to receive what it needs as arguments and return a result. `<<-` has one clean use, the one in section 6: storing state inside a closure.
:::

### 3 · Functions that remember: closures

You can define a function inside another one, and return it. Since its parent is the environment where it was defined, the returned function **remembers** that environment even if the call that created it has already ended. A function with its remembered environment is called a **closure**.

```{code-cell} r
power_of <- function(n) {
  raise <- function(x) {
    x^n
  }
  raise
}
square <- power_of(2)
cube <- power_of(3)
square(5)
cube(5)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A function factory","etiqueta":"closures","idea":"power_of(2) creates raise inside its frame, where n is 2, and returns it. That frame doesn't disappear: square remembers it. When square(5) is called, the frame of the call has x = 5, and n is found in the remembered environment."},"archivo":"datos/trazas/19-environments-3.json"}
```

- `power_of(2)` opens a frame with `n = 2`, defines the function `raise` inside it and returns it. This time the frame **doesn't disappear**: `raise` was born there and remembers it. In memory, `square` is a function that *remembers the environment of* `power_of(n = 2)`.
- `power_of(3)` opens another frame, with `n = 3`, and returns another `raise`, which remembers that other environment: it is `cube`.
- `square(5)` opens a frame with `x = 5`. To calculate `x^n`, R doesn't find `n` in the frame and goes up to its parent, the remembered environment of `power_of(n = 2)`: it returns **25**. With `cube(5)`, the parent is that of `power_of(n = 3)`: **125**.

`square` and `cube` have exactly the same code, that of `raise`. What sets them apart is the environment they remember. It is the idea behind many R functions that make functions, such as the ones that turn numbers into axis labels in ggplot2.

### 4 · Columns without quotes

Now we can answer the question from the beginning. `filter()`, `aes()`, `lm()` and `with()` don't evaluate their arguments as R would on its own: first they build an **environment with the columns of the table**, whose parent is the environment they are called from, and they evaluate the expression there. The columns become names, and whatever isn't a column is looked for outside, along the usual chain.

```{code-cell} r
library(dplyr)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
threshold <- 5500
heavy <- filter(penguins, body_mass_g > threshold)
nrow(heavy)
with(penguins, mean(body_mass_g))
mean(body_mass_g)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Columns as variables","etiqueta":"filter · with","idea":"Inside filter() and with(), body_mass_g is a column turned into a name, and threshold is found in the main program. Outside them, body_mass_g is nothing: R looks for it along the usual chain and doesn't find it."},"archivo":"datos/trazas/19-environments-4.json"}
```

- In `filter(penguins, body_mass_g > threshold)`, `body_mass_g` is found in the environment of the columns. `threshold` isn't a column, so R goes up to the parent, the main program, and there it is 5500. **28** penguins get through, all of them gentoos.
- `with(penguins, mean(body_mass_g))` is the same thing in base R: it evaluates `mean(body_mass_g)` with the columns as names. It gives **4207.1** g.
- The last line, `mean(body_mass_g)`, is outside any function that builds that environment. R looks for `body_mass_g` in the main program, in the packages and in `base`, and stops: `object 'body_mass_g' not found`.

This technique is called ***data masking***: the columns hide the variables with the same name. If the program had a variable `body_mass_g <- 0`, `filter(penguins, body_mass_g > 6000)` would still use the column, because that is the first place it looks, and it would give the 2 penguins of more than 6000 g.

### 5 · The search path

Above the global environment there is a row of environments, one per loaded package. `search()` shows it in order. In a new session, after `library(dplyr)` and `library(tidyr)`:

```r
search()
#>  [1] ".GlobalEnv"        "package:tidyr"     "package:dplyr"
#>  [4] "package:stats"     "package:graphics"  "package:grDevices"
#>  [7] "package:utils"     "package:datasets"  "package:methods"
#> [10] "Autoloads"         "package:base"
```

It is the chain R goes up when a name isn't in the main program. Each `library()` puts the package right after the global environment, ahead of the ones that were already there. That is why, when dplyr is loaded, R tells you:

```
The following objects are masked from ‘package:stats’:

    filter, lag
```

It means that there are two `filter()` functions: the one from dplyr and the one from stats, which filters time series. Since dplyr comes earlier in the path, when you write `filter`, R finds that one first. To use the other one, you say which package you want it from with `::`: `stats::filter()`. And `find("filter")` tells you which packages have one: `"package:dplyr" "package:stats"`.

The same thing happens with your variables: if you call one of your functions `sd`, it hides the `sd()` from stats, which is farther away. `stats::sd()` still works, and when you delete yours with `rm(sd)`, `sd` goes back to being the usual one.

::::{div}
:class: afondo
### 6 · Environments on the inside

**A counter that remembers.** A closure with `<<-` can keep state between calls, without any global variable:

```{code-cell} r
make_counter <- function() {
  count <- 0
  add <- function() {
    count <<- count + 1
    count
  }
  add
}
c1 <- make_counter()
c1()
c1()
c2 <- make_counter()
c2()
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A counter with a memory","etiqueta":"in depth · a closure with state","idea":"Each call to make_counter() creates an environment with its own count. c1 and c2 remember different environments: c1 is at 2 when c2 starts at 1. The <<- changes the count in the remembered environment, not in the main program."},"archivo":"datos/trazas/19-environments-5.json"}
```

`count <<- count + 1` goes up from the frame of `add()` and finds `count` in the remembered environment of `make_counter()`: it changes it there, and the next call finds it with the new value. `c1()` returns 1 and then 2. `c2` comes from **another** call to `make_counter()`, with its own environment, and starts at 1. It is private state: nobody outside `c1` can touch its count.

**Environments are objects.** You can create and handle them directly: `e <- new.env()` creates an empty one; `assign("a", 5, envir = e)` and `e$a <- 5` store a name; `get("a", envir = e)` and `e$a` read it; `exists("a", envir = e)` asks whether it is there. `environment(square)` returns the environment a function remembers, `globalenv()` the global one, `parent.env(e)` the parent of an environment and `emptyenv()` the empty one, the end of every chain. `environmentName(environment(filter))` says `"dplyr"`.

**Environments aren't copied.** In R, a value is copied as soon as it is modified through another name: if a function changes a list it receives, it changes its own copy, and the one outside stays the same. Environments are the great exception. If a function does `env$a <- 1` with an environment it has received, the change is seen outside, because there is only one environment and both names point to it. That is why environments are good for storing things that many functions share.

**Pronouns for the columns.** Inside `filter()`, `mutate()` or `aes()`, `.data$body_mass_g` says “the column, for sure”, and `.env$threshold` says “the variable outside, for sure, even if there is a column with the same name”. With them, data masking stops being ambiguous: `filter(penguins, .data$body_mass_g > .env$threshold)`.

**Lexical, not dynamic.** Lexical scoping looks at where a function was defined, never at who calls it. Some old languages did the opposite, dynamic scoping. In R, if `g <- function() y` is defined in the main program, `g()` looks for `y` there even if it is called by a function that has its own `y` (exercise 1).
::::

:::{admonition} The same idea in three languages
:class: seealso
The power factory, in R, in Python and in Julia:

```r
power_of <- function(n) function(x) x^n
square <- power_of(2)
square(5)   # 25
```

```python
def power_of(n):
    def raise_to(x):
        return x ** n
    return raise_to
square = power_of(2)
square(5)   # 25
```

```julia
power_of(n) = x -> x^n
square = power_of(2)
square(5)   # 25
```

All three have lexical scoping and closures. To change a variable outside, as `<<-` does, Python asks you to declare it first with `nonlocal` (or `global`, if it belongs to the main program), and Julia, with `global` for those of the main program; those of a function that surrounds another one can be changed without declaring anything.
:::

## Connections

- The **frame** of each call, which the viewer has been drawing since chapter 5, is the environment of that call. Now we also know whose child it is.
- The functions that received functions, such as `sapply(..., ss)` in chapter 18 or `stat_function(fun = dnorm)` in chapter 16, and the ones that return them, such as `power_of()`, are the basis of **functional programming**, the next chapter.
- The data masking of `filter()`, `aes()` and `lm()` is metaprogramming: functions that receive an expression without evaluating it and decide where to evaluate it. The chapter on **metaprogramming** will open that box.
- The search path explains the messages from `library()` and why you sometimes have to write `package::function()`. When we make our own **package**, in part V, it will have its own environment.

## What is still missing

In this chapter, functions have behaved like any other value: they are stored in variables (`square <- power_of(2)`), returned from other functions and passed as arguments (`sapply(c(40, 45, 50.15, 55, 60), ss)` in chapter 18). If a function is a value like a number, can you do with functions what you do with numbers? Store several in a list, apply one to each element of another list, combine them to make new functions? Writing programs out of functions that receive and return functions is [**functional programming**](20-functional-programming.md).

## Exercises

1. **Who calls it, or where was it born?** What does `f()` return? Think about it before you run it.

   ```r
   y <- 1
   g <- function() y
   f <- function() {
     y <- 2
     g()
   }
   f()
   ```

2. **Argument and variable.** After `x <- 10` and `h <- function(x) x * 2`, what do `h(3)` and then `x` give? Why don't the two variables `x` get mixed up?

3. **Powers.** With the `power_of()` from section 3, what is `power_of(10)(2)`? What does that double pair of parentheses do?

4. **A cover-up.** Write `mean <- function(x) "no"` and then `mean(1:10)`. What comes out? How do you use the usual `mean()` without deleting yours? And how do you get it back for good?

5. **Column or variable.** If the program has a variable `island <- "Dream"`, what does `filter(penguins, island == island)` do? How many rows does it return? How do you write it so that it compares the column with the variable?

6. **The global counter.** With the `add_one()` from section 2, what happens if someone writes `counter <- 100` between two calls? What design problem does it show?

:::{div}
:class: afondo
7. **Environments that aren't copied.** Write `put <- function(env) env$a <- 1`, create `e <- new.env()` and call `put(e)`. What is `e$a` afterward? Do the same with a list, `l <- list()`, and `put2 <- function(li) li$a <- 1`. What is the difference?

8. **Two counters.** In section 6, after `c1()`, `c1()` and `c2()`, what does the next call to `c1()` return? And to `c2()`?
:::

## Answers

1. It returns **1**. `g` was defined in the main program, so its parent environment is the main program, not the frame of `f()`. When `g()` looks for `y`, it doesn't find it in its frame and goes up to the main program, where it is 1. The `y <- 2` in `f()` lives in another environment, which `g` can't see. This is lexical scoping: what matters is where the function is born, not who calls it.
2. `h(3)` gives 6, and `x` is still 10. The argument `x` of `h` is a variable of the call's frame, which hides the global one while the function runs and disappears when it finishes.
3. 1024. `power_of(10)` returns a function (the one that raises to the tenth power), and the second pair of parentheses calls it with `2`: $2^{10} = 1024$.
4. Out comes `"no"`: your `mean` is in the global environment, which R looks at before that of `base`. `base::mean(1:10)` gives 5.5 without touching yours. With `rm(mean)`, yours disappears and `mean` goes back to being the one from `base`.
5. Both uses of `island` are found in the environment of the columns, so it compares each island with itself: always `TRUE`, and it returns all 333 rows. To compare with the variable: `filter(penguins, island == .env$island)` or, better, use another name for the variable.
6. The next call continues from 100: it returns 101. The value of `add_one()` depends on something anyone can change from outside. A closure like the one from `make_counter()` keeps the count where nobody else can reach it.

:::{div}
:class: afondo
7. `e$a` is 1: the environment isn't copied, and `env` and `e` are the same one. With the list, `put2(l)` changes a copy, and `l` is still empty: `length(l)` is 0.
8. `c1()` returns 3, because its environment was at 2. `c2()` returns 2, because its own was at 1. Each one keeps its own count.
:::
