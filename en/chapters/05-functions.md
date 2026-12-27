---
title: "Functions: giving a name to a piece of code"
subtitle: Write it once, use it forever
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In a kitchen, nobody rewrites the recipe for sofrito every time it's needed (it's the fried onion and tomato base of many Spanish dishes). It is on a card with a name, and each dish says “make a sofrito with this onion and this tomato”. The ingredients change; the recipe is the same. And if one day you improve it, you change it on the card and all the dishes get better.

## The question

At the end of the previous chapter we had a block that turns a grade into a word. If we need it in three programs, copying it three times is asking for trouble: the day a 6 is needed to pass, we'll have to remember all three places. How do you store a piece of code under a name, like the recipe card, so that you can use it with different data?

## The idea

A **function** is a piece of code with a name. You create it with `function` and store it with `<-`, like any other value:

```r
name <- function(arguments) {
  body
}
```

- The **arguments** are the ingredients: names that receive a different value each time the function is used.
- **Calling** the function means using it: `name(values)`.
- The function **returns** the value of the last line it runs.

:::{important} Every call has its own space
When you call a function, R sets up a space of its own for it in memory. That is where its arguments and the variables it creates live. When the function finishes, that space disappears: the only thing that comes out is the value it returns.
:::

## Building it

### 1 · Your first function

`vat()` calculates the final price of a product, with VAT (the sales tax) included. Its second argument has a **default** value, 21%, which is used when you don't say otherwise.

:::{tip} Predict
When line 5 calls `vat(100)`, where is `tax` created? Will it still exist when the program gets to line 7?
:::

```{code-cell} r
vat <- function(price, rate = 0.21) {
  tax <- price * rate
  price + tax
}
p <- vat(100)
q <- vat(50, rate = 0.10)
p + q
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Inside a function","etiqueta":"call · frame","idea":"Each call brings up a new frame with the function's arguments. The line that made the call is left waiting, marked with a dashed line. When the result is returned, the frame disappears with everything that was in it."},"archivo":"datos/trazas/05-functions-1.json"}
```

What happens in each call:

1. R creates the function's space and puts the arguments in it: `price` is 100 and `rate` is 0.21, the default value.
2. The body runs in there: `tax` is created **in the function's space**, not in the main program.
3. The last line, `price + tax`, gives 121. That is what the function returns.
4. The space disappears, and line 5 receives the 121 and stores it in `p`.

The second call repeats the process with other values and returns 55. At the end, `p + q` gives `176`. And `tax` no longer exists: if you type `tax` after the program, R answers “object 'tax' not found”.

### 2 · Three ways to give the arguments

R matches the values to the arguments in three ways:

- **by position**: in the order in which they are defined, `vat(50, 0.10)`;
- **by name**: in any order, `vat(rate = 0.10, price = 50)`;
- **by default**: if you leave out an argument that has a default value, that value is used, as in `vat(100)`.

```{code-cell} r
vat(50, 0.10)
vat(rate = 0.10, price = 50)
vat(c(10, 20, 30))
```

The first two calls give `55`. The third gives `12.1 24.2 36.3`: since the body of `vat()` uses only vectorized operations, the whole function works with vectors too, without writing any loop (chapter 2).

`price` has no default value, so it is required: `vat()` gives the error “argument "price" is missing, with no default”.

### 3 · What happens inside stays inside

What if, inside a function, you use a name that already exists outside? It is a different variable. It lives in the function's space, even though it has the same name, and the one outside isn't touched. This is called **scope**: each name belongs to the space where it is created.

```{code-cell} r
total <- 0
add_vat <- function(price) {
  total <- price * 1.21
  total
}
r <- add_vat(10)
total
r
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Two variables with the same name","etiqueta":"scope","idea":"Look at the two frames: the function's total is born inside its space and disappears with it. The total of the main program is 0 from beginning to end."},"archivo":"datos/trazas/05-functions-2.json"}
```

Inside `add_vat()`, `total` is 12.1. Outside, it is still `0`, and `r` is `12.1`. The only way out of a function is the value it returns. Thanks to that, you can use a function without worrying about which names it uses inside.

It does work the other way around: if the function uses a name it doesn't have in its space, R looks for it outside, in the main program. It works, but it is better if everything a function needs comes in through its arguments. That way you can understand it without looking at the rest of the program.

### 4 · Returning early: `return()`

A function returns the value of the last line it runs. If you want to finish earlier, `return(value)` leaves the function at that moment and returns that value. It is useful for getting the special cases out of the way at the beginning:

```{code-cell} r
to_word <- function(grade) {
  if (is.na(grade)) {
    return("no grade")
  }
  if (grade >= 5) "pass" else "fail"
}
to_word(NA)
to_word(6)
```

`to_word(NA)` gives `"no grade"` and never gets to compare anything: that avoids the error of the `if` with `NA` from chapter 4. `to_word(6)` gives `"pass"`.

This version asks for a single grade, because it uses `if`. The version for whole vectors is the nested `ifelse()` from the previous chapter. With it inside, the function looks like this: `to_word <- function(grade) ifelse(grade >= 9, "excellent", ifelse(grade >= 5, "pass", "fail"))`. `to_word(c(4.2, 7, 3.5, 9.1))` gives `"fail" "pass" "fail" "excellent"`. The day a 6 is needed to pass, you change it in just one place.

::::{div}
:class: afondo
### 5 · A function that calls itself

A function can call itself. This is **recursion**. The factorial of 3 is 3 · 2 · 1, and you can define it like this: the factorial of 1 is 1, and that of any other number is that number times the factorial of the one before.

:::{tip} Predict
To calculate `factorial(3)`, at most, how many `factorial` frames are open at the same time?
:::

```{code-cell} r
factorial <- function(n) {
  if (n <= 1) {
    return(1)
  }
  n * factorial(n - 1)
}
factorial(3)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The call stack","etiqueta":"in depth · recursion","idea":"Each call opens a frame on top of the previous one, and the one below waits. When n = 1 is reached, the returns begin: 1, then 2 · 1 and finally 3 · 2. Each frame closes when it returns its result."},"archivo":"datos/trazas/05-functions-3.json"}
```

At most, **three** frames are open at the same time: `factorial(3)` waits for `factorial(2)`, which waits for `factorial(1)`. That tower of pending calls is called the **call stack**. `factorial(1)` returns 1 without making another call: it is the **base case**, the one that stops the recursion. Then each frame receives its result, multiplies and returns: 2 and, last of all, `6`.

Without a base case, the function would call itself endlessly, and R would stop when the stack filled up. For the factorial, a loop or R's own `factorial()` function is faster. Recursion shines in problems that split into pieces that are like the original but smaller, such as going through the folders on a disk.

Here the program creates its own `factorial`, which hides R's for as long as it exists: inside this program, `factorial` is ours. It is another effect of scope.
::::

:::{admonition} The same idea in three languages
:class: seealso
A function that squares a number:

| R | Python | Julia |
|---|---|---|
| `square <- function(x) x^2` | `def square(x): return x ** 2` | `square(x) = x^2` |

In R a function is just another value, stored with `<-` like a number. Python has its own word for defining one, `def`, and Julia accepts this short form or the long one, with `function` and `end`. R and Julia return the value of the last line by themselves. Python needs `return`: without it, the function returns `None`.
:::

## Connections

- `sapply(grades, to_word)` applies a function to each element of a vector: it is the beginning of the **functional programming** of part IV.
- An R **package**, such as dplyr or ggplot2, is a collection of functions written by other people and well documented. In part V you will write your own.
- Everything you have used so far, `c()`, `sum()`, `ifelse()` or `which()`, is a function. Now you know how they are made on the inside.

## What is still missing

`to_word()` turns the grades into words: `"fail"`, `"pass"` and `"excellent"`. But try putting them in order with `sort()`. Out comes `"excellent" "fail" "pass"`, in alphabetical order, when the natural order is from worst to best. To R they are just separate words, with no order and no closed list of possible values. You need a data type for categories: [**factors**](06-factors.md), which open part II.

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   twice <- function(x) x * 2
   twice(twice(3))
   ```

2. **The area.** Write a function `circle_area(r)` that returns the area of a circle of radius `r` (in R, the number π is `pi`). What does `circle_area(2)` give?

3. **Greetings.** Write `greet(name, greeting = "Hello")`, which returns the greeting and the name joined with `paste()`. What do `greet("Marta")` and `greet("Pau", "Bon dia")` give? (“Bon dia” is “good morning” in Catalan.)

4. **Which `x` is it?** Predict what the last two lines give.

   ```r
   x <- 10
   f <- function() {
     x <- 1
     x + 1
   }
   f()
   x
   ```

5. **Degrees.** Write `to_fahrenheit(c)`, which goes from degrees Celsius to Fahrenheit with the formula F = C · 9/5 + 32, and try it with the vector `c(0, 100, 37)` without writing any loop.

6. **A 6 to pass.** Copy the version of `to_word()` with `ifelse()` and change it so that you need a 6 to pass. What does `to_word(c(5.5, 6, 9.5))` give now?

:::{div}
:class: afondo
7. **Adding up to n.** Write a recursive function `sum_to(n)` that returns 0 if `n` is 0 and, if not, `n + sum_to(n - 1)`. What does `sum_to(4)` give? At most, how many calls are open at the same time?

8. **Fibonacci.** With `fib <- function(k) if (k <= 2) 1 else fib(k - 1) + fib(k - 2)`, what does `fib(5)` give? Count on paper how many times `fib` is called in total.
:::

## Answers

1. `12`. First `twice(3)` gives 6, and then `twice(6)` gives 12.
2. `circle_area <- function(r) pi * r^2`. `circle_area(2)` gives `12.56637`.
3. `greet <- function(name, greeting = "Hello") paste(greeting, name)`. They give `"Hello Marta"` and `"Bon dia Pau"`.
4. `f()` gives `2`, because it uses its own `x`, which is 1. And `x` is still `10`: the function's `x` disappears when it finishes.
5. `to_fahrenheit <- function(c) c * 9/5 + 32`. With the vector it gives `32.0 212.0 98.6`.
6. With `grade >= 6` in the second `ifelse()`, it gives `"fail" "pass" "excellent"`. Only one line changes, and all the programs that use `to_word()` get the change.

:::{div}
:class: afondo
7. `sum_to <- function(n) if (n == 0) 0 else n + sum_to(n - 1)`. `sum_to(4)` gives `10`. At most, five calls are open at the same time: with `n` equal to 4, 3, 2, 1 and 0.
8. `fib(5)` gives `5`, and `fib` is called **9 times**: once for the 5, once for the 4, twice for the 3, three times for the 2 and twice for the 1. Some are repeated, such as `fib(3)`, which is calculated twice. That is why this version is so slow with large numbers.
:::
