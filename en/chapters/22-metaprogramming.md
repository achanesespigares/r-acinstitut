---
title: "Metaprogramming: code that works with code"
subtitle: Capturing an expression, looking inside it and deciding where it is evaluated
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

On the blackboard, there are two things you can do with $(a + b)^2$. You can **calculate** it: if $a = 2$ and $b = 3$, you get 25. Or you can **work with the expression itself**, without giving it values: expand it as $a^2 + 2ab + b^2$, differentiate it with respect to $a$ or replace $b$ with something else. In the second case, the expression is the object you work with, not an instruction to calculate. Symbolic math programs, such as the ones that differentiate and integrate, are built on that difference.

## The question

At the end of the previous chapter, a model printed `Call:` with the code we had written, `lm(formula = body_mass_g ~ flipper_length_mm, data = penguins)`: it remembers not only the numbers but also the code. And since chapter 19 we have left open how `filter()` receives `body_mass_g > threshold` without R trying to calculate it first, which would give `object 'body_mass_g' not found`. How does a function keep the code it is given, instead of its value? Can you store code in a variable, look inside it and change it before you run it?

## The idea

In R, code is data too. `quote()` **captures** an expression without evaluating it and stores it as an object, and `eval()` **evaluates** it whenever you want and in whatever environment you want.

A stored expression is a **tree**, with three kinds of pieces:

- **calls** (class `call`): a function with its arguments. Even `x * 10 + 1` is a call: the function `+`, with two arguments, `x * 10` and `1`;
- **symbols** (class `name`): names, such as `x`, stored just as they are, without looking up their value;
- **constants**: numbers, strings, `TRUE`…

Inside a function, `substitute()` captures the **code** that was passed as an argument, and `match.call()`, the whole call. With those pieces you write functions that work with code, such as `filter()`, `aes()` or `lm()`. Writing code that works with code is **metaprogramming**.

:::{important} Three functions to begin with
| Function | What it does | Example |
|---|---|---|
| `quote(expr)` | stores the code without evaluating it | `quote(x * 10 + 1)` |
| `eval(expr, environment)` | evaluates stored code in an environment, which can be a table | `eval(e, list(x = 100))` |
| `substitute(arg)` | inside a function, returns the code that was passed in `arg` | `substitute(condition)` |

From this chapter on, the viewer draws stored code as a tree, with the function at the top and its arguments hanging from it.
:::

## Building it

### 1 · Storing code and evaluating it later

This is the key program of the chapter. `quote()` stores an expression in `e`, and `eval()` evaluates it three times, at different moments and in different environments.

:::{tip} Predict
`e` stores `x * 10 + 1` when `x` is 2. Then `x` becomes 5. What will `eval(e)` give: 21 or 51?
:::

```{code-cell} r
x <- 2
e <- quote(x * 10 + 1)
e
eval(e)
x <- 5
eval(e)
eval(e, list(x = 100))
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Code in a variable","etiqueta":"quote · eval","idea":"e doesn't store a number: it stores the code x * 10 + 1, drawn as a tree. Each eval() calculates it at that moment, with whatever x there is. With a list, eval() looks for x in the list first."},"archivo":"datos/trazas/22-metaprogramming-1.json"}
```

- `quote(x * 10 + 1)` doesn't calculate anything. It stores the **code** in `e`, which is drawn in memory as a tree: at the top, the function `+`, with two arguments; the first is another call, `*`, with `x` and `10`, and the second, the constant `1`.
- Writing `e` shows it just as it is: `x * 10 + 1`.
- `eval(e)` evaluates it in the program's environment, with `x = 2`: **21**.
- After `x <- 5`, `eval(e)` gives **51**. The code is the same; the value of `x` isn't. As in chapter 19, R looks for `x` at the moment of evaluating.
- `eval(e, list(x = 100))` evaluates the code in another environment: a list with its own names. R finds `x` in the list before it gets to the program: **1001**.

That last line is the data masking from chapter 19. If you give `eval()` a table instead of a list, the columns become names.

### 2 · Code is a tree

You can look inside a stored call as if it were a list: its first element is the function and the ones after it, its arguments. And you can change it, or build one piece by piece with `call()`.

```{code-cell} r
e <- quote(x * 10 + 1)
e[[1]]
e[[2]]
e[[1]] <- as.name("-")
e
rounding <- call("round", 3.14159, 2)
rounding
eval(rounding)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Looking at the tree and changing it","etiqueta":"e[[1]] · call()","idea":"e[[1]] is the function at the top of the tree, `+`, and e[[2]] its first argument, x * 10. When e[[1]] is changed to `-`, the tree gets a new root. call() builds a new call from its pieces."},"archivo":"datos/trazas/22-metaprogramming-2.json"}
```

- `e[[1]]` is the root of the tree, the function `` `+` ``. The backticks say that it is a function name that can't be written any other way.
- `e[[2]]` is its first argument, another call: `x * 10`.
- `e[[1]] <- as.name("-")` changes the root: the tree becomes `x * 10 - 1`. You have changed a program without running it. `as.name()` turns a string into a symbol.
- `call("round", 3.14159, 2)` **builds** a call from its pieces: the name of the function and the arguments. Out comes `round(3.14159, 2)`, and `eval()` runs it: **3.14**.

A symbol is of class `name`, a call is of class `call`, and both are types of code. Constants, on the other hand, are the values themselves: `quote(1)` is simply the number 1.

### 3 · Functions that see the code: `substitute()`

R doesn't evaluate the arguments of a function at the moment it is called. It stores them as **promises**: the code, together with the environment where it was written. It evaluates them only when the function uses them. That is why a function can, instead of using an argument, look at its code with `substitute()`. That is all you need to write a `filter()` of your own.

```{code-cell} r
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
my_filter <- function(data, condition) {
  cond <- substitute(condition)
  rows <- eval(cond, data, parent.frame())
  data[rows, ]
}
threshold <- 6000
heavy <- my_filter(penguins, body_mass_g > threshold)
nrow(heavy)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A handmade filter()","etiqueta":"substitute · eval","idea":"condition arrives as a promise: code that hasn't been evaluated. If it were evaluated, it would fail, because body_mass_g isn't a variable. substitute() captures it as code, and eval() evaluates it with the columns of the table as names, and the program as the parent environment, to find threshold."},"archivo":"datos/trazas/22-metaprogramming-3.json"}
```

- When `my_filter()` is called, the argument `condition` arrives as a **promise**: the code `body_mass_g > threshold`, not evaluated. In the frame of the call you see it as code, not as a value. If the function used it directly, R would evaluate it in the main program and stop, because there is no `body_mass_g` there.
- `substitute(condition)` doesn't evaluate the promise: it returns its code. `cond` stores the tree `>` with two branches, `body_mass_g` and `threshold`.
- `eval(cond, data, parent.frame())` evaluates that code with the table as its environment: `body_mass_g` is a column. The third argument says where to keep looking for whatever isn't in the table: `parent.frame()`, the environment `my_filter()` was called from, the main program, where `threshold` is 6000. Out comes a logical vector, `TRUE` in the rows that meet the condition.
- `data[rows, ]` keeps those rows: **2** penguins of more than 6000 g.

That is exactly what `filter()` does, more carefully and faster. This technique of capturing the code of an argument and evaluating it somewhere else is called **non-standard evaluation**, and it is what makes the tidyverse so convenient to write.

### 4 · The whole call: `match.call()`

`match.call()` captures the call that ran the function, with the name of each argument written in front of it. That is how `lm()` remembers the code that created the model.

```{code-cell} r
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
fit <- function(formula, data) {
  my_call <- match.call()
  my_call
}
fit(body_mass_g ~ flipper_length_mm, penguins)
model <- lm(body_mass_g ~ flipper_length_mm, data = penguins)
model$call
f <- body_mass_g ~ flipper_length_mm
all.vars(f)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Remembering how you were called","etiqueta":"match.call · formulas","idea":"match.call() returns the call as code, with the names of the arguments filled in. lm() does the same and stores it in model$call. A formula is stored code too: all.vars() takes out its variables."},"archivo":"datos/trazas/22-metaprogramming-4.json"}
```

- Inside `fit()`, `match.call()` returns the call as code: `fit(formula = body_mass_g ~ flipper_length_mm, data = penguins)`. The call was written without saying `data =`, and `match.call()` fills in the name of each argument.
- `lm()` does the same when it starts and stores the result inside the model. `model$call` is that code, and it is what `print.lm()` shows after `Call:`. The answer to the question from the beginning: the model doesn't remember the text, it remembers the **tree** of its call.
- A **formula** is another way of storing code without evaluating it: the tilde is like a `quote()` in the shape of an equation. `all.vars(f)` takes out the variables that appear in it: `"body_mass_g"` and `"flipper_length_mm"`. `lm()` then looks for them as columns of `data`.

::::{div}
:class: afondo
### 5 · Differentiating with R, and other tools

**Symbolic derivatives.** Since expressions are trees, you can transform them with rules, just as you differentiate by hand. R comes with a function that does it, `D()`:

```{code-cell} r
f <- quote(x^2 + 3 * x)
df <- D(f, "x")
df
eval(df, list(x = 2))
D(quote(sin(x) * x), "x")
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Differentiating a tree","etiqueta":"in depth · D()","idea":"D() goes through the tree of f and applies the rules of differentiation to each branch: the result is another tree, 2 * x + 3. With eval() you calculate its value at x = 2. With sin(x) * x it applies the product rule."},"archivo":"datos/trazas/22-metaprogramming-5.json"}
```

`D(f, "x")` receives the tree of $x^2 + 3x$ and returns **another tree**: `2 * x + 3`. What it does is go through the branches applying the rules of differentiation (the sum rule, the power rule, the rule for a constant times a function), as you would by hand. `eval(df, list(x = 2))` evaluates the derivative at $x = 2$: 7. And with `sin(x) * x` it applies the product rule: `cos(x) * x + sin(x)`. `D()` knows only the elementary functions; for real symbolic math there are packages such as Ryacas or, in Python, SymPy.

**Putting values into code: `bquote()`.** Sometimes you want to build code with one fixed part and another that comes from a variable. `bquote()` is a `quote()` in which whatever is inside `.()` does get evaluated: with `n <- 5`, `bquote(.(n) + y)` gives `5 + y`.

**Functions that use dplyr: `{{ }}`.** If you write a function that passes a column to `group_by()` or to `summarise()`, it fails with `group_by(group)`: dplyr looks for a column called `group` (and stops with a message saying that it can't find it). The rlang package, which the tidyverse is built on, has an operator for that, the double braces, known as *curly-curly*: `{{ group }}` tells dplyr to use the code the user passed in `group`.

```r
mean_by <- function(data, group, variable) {
  data |> group_by({{ group }}) |> summarise(average = mean({{ variable }}))
}
mean_by(penguins, species, body_mass_g)
#> species   average
#> Adelie      3706.
#> Chinstrap   3733.
#> Gentoo      5092.
```

Internally, `{{ }}` is `enquo()` and `!!`, rlang's versions of `substitute()` and of the replacement in `bquote()`, which also take with them the environment where the code was written (what rlang calls a *quosure*).

**A warning.** `eval(parse(text = "..."))` turns text into code and runs it. It is powerful and dangerous: if the text comes from outside (a file, a form), whatever it says gets run. There is almost always a better way, with `call()`, `bquote()` or a normal function. And non-standard evaluation has a price: a function such as `my_filter()` is convenient to write by hand, but harder to use from other functions, as we have just seen with `group_by()`.
::::

:::{admonition} The same idea in three languages
:class: seealso
Storing `x * 10 + 1` as code, looking at it and evaluating it with `x = 5`. In R, in Python and in Julia:

```r
e <- quote(x * 10 + 1)
e[[1]]                       # `+`
eval(e, list(x = 5))         # 51
```

```python
import ast
e = ast.parse("x * 10 + 1", mode="eval")
ast.dump(e.body)             # BinOp(left=BinOp(...), op=Add(), right=Constant(value=1))
eval(compile(e, "<string>", "eval"), {"x": 5})   # 51
```

```julia
e = :(x * 10 + 1)
e.args[1]                    # :+
x = 5; eval(e)               # 51
```

R and Julia treat code as just another piece of data, with the same idea of a tree: a call is its function and its arguments. Julia takes it further with its **macros** (`@time`, `@show`), functions that receive code and return other code before it is run. Python can also see its own tree with the `ast` module, but it is used much less: hardly anyone there writes functions that capture the code of their arguments.
:::

## Connections

- The data masking from **chapter 19** is now fully explained: `filter()`, `aes()` and `lm()` capture the code of their arguments and evaluate it with the columns as names.
- The **formulas** of `lm()`, `facet_wrap(~island)` and `geom_smooth(formula = y ~ x)` are stored code: each function decides what to do with it.
- `match.call()` is the reason why the objects in **chapter 21**, such as models, can print the call that created them.
- In part V, **reports with Quarto** mix text with code that runs when the document is built: code treated as data, once again.

## What is still missing

By now we know how to write the same calculation in many ways: with a `for` loop, with `map()`, with an operation on vectors, with `Reduce()`, by hand or with dplyr. They all give the same result. But do they take the same time? With 333 penguins you don't notice the difference; with ten million rows, it can be the difference between a second and an hour. How do you measure how long a piece of code takes, and how do you find out where the time goes? That is [**performance**](23-performance.md).

## Exercises

1. **Taking a tree apart.** With `e <- quote(a + b * c)`, what are `e[[1]]`, `e[[2]]` and `e[[3]]`? What class is each one? Draw the tree by hand.

2. **Evaluating in a list.** What does `eval(quote(a + b), list(a = 1, b = 2))` return? And if the program has an `a <- 100`?

3. **Changing the operation.** With `e <- quote(3 + 4)`, change the addition into a multiplication by modifying `e[[1]]`. What does `eval(e)` return?

4. **The code, not the value.** Write `show_code <- function(arg) paste("You passed me:", deparse(substitute(arg)))`. What does `show_code(1 + 1)` return? Why doesn't it say 2?

5. **Your own filter.** With the `my_filter()` from section 3, how many rows does `my_filter(penguins, island == "Torgersen")` return? What would happen if you removed the third argument of `eval()`, `parent.frame()`, and used `threshold`?

6. **From text to code.** What is `parse(text = "2 * 3")[[1]]`? What does `eval()` give on that? Why do you have to be careful with `parse()` when somebody else writes the text?

:::{div}
:class: afondo
7. **Differentiating.** What does `D(quote(x^3), "x")` return? What is that derivative at $x = 2$?

8. **Code with a gap.** With `n <- 5`, what does `bquote(.(n) + y)` return? And `quote(n + y)`? What is the difference?
:::

## Answers

1. `e[[1]]` is the symbol `` `+` ``, of class `name`; `e[[2]]` is the symbol `a`, also `name`; and `e[[3]]` is the call `b * c`, of class `call`. The tree has `+` at the top, with `a` on the left and, on the right, another call, `*`, with `b` and `c` hanging from it. The multiplication is lower down because it is done first.
2. It returns 3: `eval()` finds `a` and `b` in the list. Even if the program has `a <- 100`, the list is looked at first, and it still gives 3.
3. `e[[1]] <- as.name("*")` turns `e` into `3 * 4`, and `eval(e)` gives 12.
4. It returns `"You passed me: 1 + 1"`. `substitute(arg)` doesn't evaluate the promise: it returns its code, the call `1 + 1`, and `deparse()` turns it into text.
5. 47: all the Adelies on Torgersen, the only species on that island. Without the third argument, `eval()` uses the frame of `my_filter()` itself as the parent environment; from there, R goes up to the main program, where the function was defined, and in this program it would find `threshold` too. The difference appears if `my_filter()` is called from inside another function that has its own `threshold`: without `parent.frame()`, that `threshold` wouldn't be seen; with it, it would, because R looks where the condition was written.
6. It is a call, `2 * 3`, of class `call`, and `eval()` gives 6. With `parse()`, any text becomes code that can be run: if somebody else writes it, it could contain commands to delete files or read private data.

:::{div}
:class: afondo
7. `3 * x^2`, the derivative of $x^3$. At $x = 2$ it is $3 \cdot 4 = 12$: `eval(D(quote(x^3), "x"), list(x = 2))` confirms it.
8. `bquote(.(n) + y)` gives `5 + y`: whatever is inside `.()` is evaluated and its value is put into the code. `quote(n + y)` gives `n + y`, with the symbol `n` not evaluated, which will take the value `n` has when it is evaluated.
:::
