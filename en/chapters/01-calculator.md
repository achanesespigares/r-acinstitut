---
title: R as a calculator
subtitle: Expressions, names and the basic data types
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Pocket calculators have a key few people notice, **M+**, which stores the result in memory so that you can get it back later with **MR**. It saves you from copying numbers by hand from one calculation to the next. But there is only one memory, and nothing tells you what is in it.

## The question

How do you store a result under a **name** that says what it is, so that you can use it later? And what kinds of things can you store, besides numbers?

## The idea

R reads **expressions** and evaluates them: you type `3 * 4` and R answers `12`. To store a result, you give it a name with the assignment arrow, `<-`: `total <- 3 * 4` reads “total gets 3 times 4”. From then on, `total` is 12 in any expression. Each value also has a **type**: number, whole number, text or logical value (true or false).

:::{important} The name stores the value, not the calculation
`total <- 3 * 4` stores the **result**, 12, not the formula. If you later change something that was used to calculate it, `total` knows nothing about it. In this, R is not like a spreadsheet.
:::

## Building it

### 1 · The operations

The operators are the usual ones, plus two more for integer division: `%/%` gives the quotient and `%%` the remainder.

```{code-cell} r
7 + 2
7 / 2
7 ^ 2
7 %/% 2
7 %% 2
2 + 3 * 4 ^ 2
```

The answers are `9`, `3.5`, `49`, `3`, `1` and `50`. The last one follows the usual order: first the power (`4 ^ 2` = 16), then the product (`3 * 16` = 48) and finally the sum. If you want a different order, use parentheses: `(2 + 3) * 4` gives `20`.

R comes with the usual mathematical functions. You write their name, with the value in parentheses: `sqrt(16)` gives `4`, `round(3.14159, 2)` gives `3.14`, `abs(-4)` gives `4` and `exp(1)` gives `2.718282`. `log()` is the natural logarithm; for another base, you add it: `log(100, 10)` gives `2`.

### 2 · Giving a result a name

:::{tip} Predict
In the program below, the price changes from 40 to 50 on line 5. What is `final` on the last line: 34 or 42.5?
:::

```{code-cell} r
price <- 40
discount <- 0.15
final <- price * (1 - discount)
final
price <- 50
final
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The name stores the value","etiqueta":"assignment · <-","idea":"final is calculated once, on line 3, with the price at that moment. Changing price later does not recalculate final: R stored the number, not the formula.","columnas":["price","discount","final"],"fila_en":"cada_linea"},"archivo":"datos/trazas/01-calculator-1.json"}
```

`final` is still 34. To make it use the new price, you have to run line 3 again. Look at line 4 too: if you write just a name, R shows its value in the console. That is how you look up a variable.

Names can contain letters, numbers, periods and underscores, and they can't start with a number or an underscore. R tells uppercase from lowercase: `Price` and `price` are two different variables. You can also assign with `=`, but the custom in R is the arrow, which makes it clear where the value is going.

### 3 · The basic types

Every value has a type, and `class()` tells you which. The four basic ones are:

| Type | Examples | What it's for |
|---|---|---|
| `numeric` | `1.74`, `3`, `-0.5` | any number, with or without decimals |
| `integer` | `17L`, `3L` | whole numbers; the `L` asks for one explicitly |
| `character` | `"Lucía"`, `"3"` | text, always in quotes |
| `logical` | `TRUE`, `FALSE` | the result of a comparison |

:::{tip} Predict
What will `as.numeric("hello")` give? An error, a zero or something else?
:::

```{code-cell} r
age <- 17L
height <- 1.74
name <- "Lucía"
adult <- age >= 18
as.numeric("3.5")
as.numeric("hello")
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Every value, with its type","etiqueta":"types · conversion","idea":"Look at the tag on each variable: integer, numeric, character, logical. The as.* functions convert from one type to another, and when they can't, R gives NA and a warning."},"archivo":"datos/trazas/01-calculator-2.json"}
```

`as.numeric("3.5")` converts the text into a number without any trouble. With `"hello"` it can't: it returns `NA`, which in R means “missing value”, and gives a warning, “NAs introduced by coercion”. It is not an error. The program goes on, but with a gap where you expected a number. That gap will spread to every calculation that uses it.

You can also convert the other way: `as.integer(3.9)` gives `3`, because it cuts off the decimals (it doesn't round), and `as.character(42)` gives the text `"42"`.

:::{div}
:class: afondo
### 4 · How R stores a number

R stores `numeric` numbers in **double-precision floating point**: 64 bits per number, the IEEE 754 standard that almost every language uses. About 15 or 16 significant digits fit in 64 bits, and many decimals that look simple, such as 0.1, have no exact representation in binary. That is why this happens:

```{code-cell} r
a <- 0.1 + 0.2
a == 0.3
print(a, digits = 17)
isTRUE(all.equal(a, 0.3))
1 / 0
0 / 0
NA + 1
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"0.1 + 0.2 is not 0.3","etiqueta":"in depth · floating point","idea":"The box for a shows 0.3, because R rounds when it displays. But the comparison with 0.3 gives FALSE: with 17 digits you can see that a is 0.30000000000000004."},"archivo":"datos/trazas/01-calculator-3.json"}
```

R shows 7 digits by default, and that is why `a` looks like 0.3. With 17 digits the difference shows up: `0.30000000000000004`. The practical lesson is **not to compare decimals with `==`**. To compare with a tolerance, use `all.equal()`, inside `isTRUE()` so that the result is always `TRUE` or `FALSE`.

There are also three special values worth telling apart:

- `Inf` and `-Inf`, infinity: `1 / 0` gives `Inf`. R doesn't stop with an error.
- `NaN` (*not a number*), an undefined result: `0 / 0` gives `NaN`.
- `NA`, a missing piece of data. It infects almost everything it touches: `NA + 1` is `NA`, and even `NA > 3` is `NA`, because nobody knows.

`integer` values have a limit: the largest is `.Machine$integer.max`, 2,147,483,647. If you go past it, R doesn't wrap around as other languages do. It returns `NA` with the warning “NAs produced by integer overflow”.
:::

:::{admonition} The same idea in three languages
:class: seealso
Storing a result and comparing decimals:

| | R | Python | Julia |
|---|---|---|---|
| Assign | `x <- 0.1 + 0.2` | `x = 0.1 + 0.2` | `x = 0.1 + 0.2` |
| Is it equal to 0.3? | `x == 0.3` gives `FALSE` | `x == 0.3` gives `False` | `x == 0.3` gives `false` |
| Compare with a tolerance | `isTRUE(all.equal(x, 0.3))` | `math.isclose(x, 0.3)` | `isapprox(x, 0.3)` |

All three languages store decimals with the same standard, so the direct comparison fails in exactly the same way. What changes is how you write it, not what is underneath.
:::

## Connections

- A single number is really a **vector** of length 1: you will see it in the next chapter, where the operations from this chapter are applied to many values at once.
- The **logical** values that comparisons give will be the basis of filters and of decisions with `if`.
- The `NA` that appears when text can't be converted to a number will come back in data analysis: real data is full of gaps.

## What is still missing

So far, each name stores a single value. But the grades of a class, the temperatures of a month or the prices in a store are many values of the same type. Do we have to make up a name for each one?

## Exercises

1. **The quotient and the remainder.** What do `7 %/% 2` and `7 %% 2` give? How can `%%` tell you whether a number is even?

2. **The order of operations.** Predict and then check: `2 + 3 * 4 ^ 2` and `(2 + 3) * 4`.

3. **Trace by hand.** What does the last line show?

   ```r
   x <- 5
   y <- x * 2
   x <- 1
   y
   ```

4. **The types.** What does `class()` return for each of these values: `3`, `3L`, `"3"` and `3 > 2`?

5. **From km/h to m/s.** Store a speed of 72 km/h in one variable and, in another, calculate its value in meters per second.

:::{div}
:class: afondo
6. **The root that doesn't come back.** What does `sqrt(2)^2 == 2` give? Write a comparison that does say they are equal.

7. **What nobody knows.** What does `NA == NA` give? Why does it make sense?
:::

## Answers

1. `3` and `1`. A number is even when the remainder of dividing it by 2 is 0: `n %% 2 == 0`.
2. `50` (first the power, then the product, finally the sum) and `20`.
3. `10`. `y` was calculated with the value `x` had on the second line. Changing `x` later doesn't recalculate it.
4. `"numeric"`, `"integer"`, `"character"` and `"logical"`.
5. For example, `v_kmh <- 72` and `v_ms <- v_kmh * 1000 / 3600`, which gives `20`.

:::{div}
:class: afondo
6. `FALSE`, because `sqrt(2)` is not stored exactly, and squaring it gives a number slightly different from 2. The comparison with a tolerance is `isTRUE(all.equal(sqrt(2)^2, 2))`, which gives `TRUE`.
7. `NA`. If both pieces of data are missing, there is no way to know whether they are equal. To ask whether a value is missing, use `is.na()`.
:::
