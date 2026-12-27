---
title: "Deciding and repeating: if, for and while"
subtitle: Programs that choose a path and keep at it
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

The teacher no longer wants just numbers. Next to each grade she wants a word: “excellent” if it reaches 9, “pass” if it reaches 5 and “fail” if it doesn't. In the spreadsheet she writes a formula with an `IF` inside another `IF` and drags it down to the bottom.

Her colleague in Economics has a different question: if he leaves €1000 in the bank at 10% interest a year, how many years will it take to become €2000? He doesn't know how many times he will have to multiply. He knows when to stop.

## The question

So far, programs always do the same thing, line after line, from top to bottom. How do you write a program that chooses what to do depending on the data, and that repeats something as many times as needed?

## The idea

There are three pieces, and with them you can write any program:

- `if` and `else` **choose** between two paths depending on a condition;
- `for` **repeats** a block once for each element of a vector;
- `while` **repeats** a block as long as a condition is `TRUE`.

All three carry their block in curly braces, `{ }`. And R adds a fourth one, very much its own: `ifelse()` decides box by box over a whole vector, without writing any loop.

:::{important} `if` asks for a single `TRUE` or `FALSE`
The condition of an `if` has to be **one single** logical value. If you give it a vector, such as `grades >= 5`, R stops with an error (“the condition has length > 1”). To decide in each box of a vector, use `ifelse()`, or a `for` with an `if` inside.
:::

## Building it

### 1 · Choosing a path: `if`, `else if` and `else`

`if` checks its condition. If it is `TRUE`, it runs its block. If not, it moves on to the `else`, which can be another `if`. R tries the conditions **in order** and keeps the first one that is met.

```{code-cell} r
grade <- 6.5
if (grade >= 9) {
  "excellent"
} else if (grade >= 5) {
  "pass"
} else {
  "fail"
}
```

With a 6.5, the first condition is `FALSE` and the second is `TRUE`: the result is `"pass"`, and the last block isn't even looked at. The order matters. If the question about the 5 came first, a 9.5 would come out as “pass”.

:::{warning} The `else`, on the same line as the brace
Always write `} else {` on a single line. If you put the `else` on a new line, R may take the `if` as finished when it sees the closing brace, and an `else` on its own gives an error: “unexpected 'else'”.
:::

### 2 · Deciding over the whole vector: `ifelse()`

`ifelse(condition, yes, no)` does the same as the `IF` of a spreadsheet: it looks at the condition box by box, and in each one it puts the “yes” value or the “no” value.

```{code-cell} r
grades <- c(4.2, 7, 3.5, 9.1)
ifelse(grades >= 5, "pass", "fail")
ifelse(grades >= 9, "excellent", ifelse(grades >= 5, "pass", "fail"))
```

The first line gives `"fail" "pass" "fail" "pass"`. For three categories, you put one `ifelse()` inside another, like the nested `IF`s: the second line gives `"fail" "pass" "fail" "excellent"`.

### 3 · Repeating with `for`, deciding on each pass

`ifelse()` solves it in one line, but it hides what goes on inside. This is the key program of the chapter: a `for` visits the grades one by one and, on each pass, an `if` chooses the word.

:::{tip} Predict
How many conditions does R check with the grade 9.1? And with the grade 4.2?
:::

```{code-cell} r
grades <- c(4.2, 7, 3.5, 9.1)
words <- character(length(grades))
for (i in seq_along(grades)) {
  if (grades[i] >= 9) {
    words[i] <- "excellent"
  } else if (grades[i] >= 5) {
    words[i] <- "pass"
  } else {
    words[i] <- "fail"
  }
}
words
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A word for each grade","etiqueta":"for + if","idea":"The pointer goes along words. On each pass, R tries the conditions in order and keeps the first one that is met. Look at how many it checks with each grade.","foco":"words","puntero":"i","columnas":["i","grades[i]","words[i]"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/04-deciding-and-repeating-1.json"}
```

With the 9.1, **one** check is enough: the first one is already `TRUE`. With the 4.2, it takes **two**, and since neither is met, the program ends up in the `else`. `character(length(grades))` creates a vector of 4 empty strings, `""`, which the loop fills in. At the end, `words` is the same as the nested `ifelse()`.

### 4 · Repeating as long as it takes: `while`

`for` knows from the start how many passes it will make: one per element. When you don't know that, and you only know **when to stop**, use `while`. Before each pass it checks its condition. If it is `TRUE`, it makes the pass; if it is `FALSE`, the loop ends.

:::{tip} Predict
Every year the money is multiplied by 1.10. How many years does it take €1000 to reach €2000: fewer than 10 or more than 10?
:::

```{code-cell} r
money <- 1000
years <- 0
while (money < 2000) {
  money <- money * 1.10
  years <- years + 1
}
years
round(money, 2)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"When do the savings double?","etiqueta":"while","idea":"Before each pass, the while checks whether money is still below 2000. The loop doesn't know how many passes it will make: it stops the first time the condition is FALSE.","columnas":["years","money"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/04-deciding-and-repeating-2.json"}
```

It takes **8 years**: after the seventh there is €1948.72, still below 2000, and after the eighth, €2143.59. At that moment the condition becomes `FALSE` and the loop stops.

A `while` needs something inside the block to bring the condition closer to `FALSE`. If the interest were 0%, `money` would never change and the loop would never end: it is an **infinite loop**. In RStudio you stop it with the red button in the console, or with the Esc key.

### 5 · Stopping in time: `break` and `next`

Inside a loop there are two commands that change the path:

- `break` **cuts** the loop short right then, without making the remaining passes;
- `next` **skips** to the end of the current pass and moves on to the next one.

A sensor sends readings, and a negative reading means that it has broken down. From then on, nothing can be trusted:

```{code-cell} r
readings <- c(3, 8, -1, 5)
for (v in readings) {
  if (v < 0) {
    break
  }
  print(v)
}
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The sensor breaks down","etiqueta":"break","idea":"On the third pass, v is -1 and break cuts the loop short. The 5 never gets printed.","columnas":["v"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/04-deciding-and-repeating-3.json"}
```

The 3 and the 8 are printed. When the -1 arrives, `break` takes the program out of the loop, and the 5 is never looked at. With `next` instead of `break`, the -1 would be skipped and the 5 would be printed. `next` is the usual way to skip missing data: `if (is.na(v)) next`.

:::{div}
:class: afondo
### 6 · Three loop traps in R

**The empty vector.** `1:length(x)` looks the same as `seq_along(x)`, but it isn't when `x` is empty. `length(x)` is 0, and `1:0` is not “nothing”: it is the vector `1 0`, which counts backward. The loop makes two passes it shouldn't make.

```{code-cell} r
x <- c()
1:length(x)
seq_along(x)
for (i in 1:length(x)) {
  print(x[i])
}
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The loop that should never have started","etiqueta":"in depth · 1:length(x)","idea":"x is empty, but 1:length(x) is 1 0. The for makes two passes, with i = 1 and with i = 0, and prints NULL on each one. With seq_along(x) it would make none.","columnas":["i"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/04-deciding-and-repeating-4.json"}
```

`1:length(x)` gives `1 0`, and `seq_along(x)` gives `integer(0)`, an empty vector of integers. The loop prints `NULL` twice. With `seq_along()`, which is what this book uses to go through a vector by position, it wouldn't have made any passes.

**The `NA` in the condition.** `if (NA > 5)` doesn't know which path to take and stops: “missing value where TRUE/FALSE needed”. If the data may contain `NA`, check first with `is.na()`, as in the `next` of the previous section.

**`&&` versus `&`.** `&` and `|` work box by box and return a vector: they are the ones for filters. `&&` and `||` demand **a single** value on each side and return a single value: they are the ones for `if`. Also, `&&` doesn't look at the right-hand side if the left-hand side is already `FALSE`. That is why this condition is safe with an empty vector:

```r
x <- c()
length(x) > 0 && x[1] > 5    # FALSE: the right-hand side isn't even evaluated
length(x) > 0 &  x[1] > 5    # logical(0): an if with this gives an error
```

`if (length(x) > 0 & x[1] > 5)` stops with “argument is of length zero”. With `&&` it works.

And one R habit: if an operation can be vectorized, you don't write a loop. `ifelse(grades >= 5, ...)` goes through the vector internally, just like the `for` in section 3, but in compiled code. With millions of boxes it is much faster. Loops are left for what can't be vectorized: a `while` like the one for the savings, where each pass depends on the previous one.
:::

:::{admonition} The same idea in three languages
:class: seealso
| | R | Python | Julia |
|---|---|---|---|
| Choose | `if (x > 0) { … } else if (x < 0) { … } else { … }` | `if x > 0:` … `elif x < 0:` … `else:` … | `if x > 0` … `elseif x < 0` … `else` … `end` |
| Go through | `for (v in x) { … }` | `for v in x:` … | `for v in x` … `end` |
| As long as | `while (cond) { … }` | `while cond:` … | `while cond` … `end` |

The three pieces are the same in all three languages. What changes is how you mark where the block ends: R uses curly braces, Python uses indentation and Julia closes each block with `end`. R's `else if` is `elif` in Python and `elseif`, all one word, in Julia.
:::

## Connections

- In part III, `case_when()` from dplyr does what the nested `ifelse()` does, but it reads better when there are many categories.
- A **simulation** repeats an experiment, such as tossing a coin, thousands of times, with a `for` or with functions that vectorize it.
- `which()`, `any()` and `all()`, from the previous chapter, are the conditions of many `if`s: `if (any(grades < 5))` asks whether there is any failing grade.

## What is still missing

The block that writes “excellent”, “pass” or “fail” works. But if you need it in three programs, do you copy it three times? And what if tomorrow you need a 6 to pass? You would have to change it in all three places without forgetting any. You need to give a name to a piece of code and reuse it: you need [**functions**](05-functions.md).

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   x <- 7
   if (x %% 2 == 0) "even" else "odd"
   ```

2. **The thermometer.** With `t <- c(-2, 15, 31)`, write a line with `ifelse()` that gives `"ice"` below 0, `"hot"` above 30 and `"normal"` for the rest.

3. **Adding with a loop.** Write a `for` that adds up the numbers from 1 to 10 in a variable `total`. Check the result with `sum(1:10)`.

4. **Savings at 5%.** Change the savings program to an interest rate of 5%. How many years does it take €1000 to reach €2000?

5. **The Collatz conjecture.** Start with `n <- 6`. As long as `n` is not 1: if it is even, divide it by 2; if it is odd, change it to `3 * n + 1`. Count the steps with a `while`. How many are there?

6. **The first failing grade.** With `grades <- c(6, 7.5, 4, 9)`, write a `for` that prints the position of the first failing grade and leaves the loop with `break`. Which line, with a function from chapter 3, gives the same result?

:::{div}
:class: afondo
7. **The empty loop.** Predict what this program prints and fix it so that it prints nothing.

   ```r
   x <- c()
   for (i in 1:length(x)) {
     print(x[i])
   }
   ```

8. **Two “ands”.** With `x <- c()`, what do `length(x) > 0 && x[1] > 5` and `length(x) > 0 & x[1] > 5` give? Which of the two can you put in an `if` without getting an error?
:::

## Answers

1. `"odd"`: 7 divided by 2 leaves a remainder of 1, so the condition is `FALSE` and the `else` runs.
2. `ifelse(t < 0, "ice", ifelse(t > 30, "hot", "normal"))`, which gives `"ice" "normal" "hot"`.
3. With `total <- 0` and `for (k in 1:10) total <- total + k`, `total` is `55`, the same as `sum(1:10)`.
4. With `money * 1.05`, it takes **15 years**: at the end there is €2078.93.
5. **8 steps**: 6, 3, 10, 5, 16, 8, 4, 2, 1.
6. `for (i in seq_along(grades)) { if (grades[i] < 5) { print(i); break } }` prints `3`. In a single line, `which(grades < 5)[1]`.

:::{div}
:class: afondo
7. It prints `NULL` twice: `1:length(x)` is `1 0`. With `for (i in seq_along(x))` the loop makes no passes.
8. The first one gives `FALSE`, because `&&` doesn't even look at the right-hand side. The second gives `logical(0)`, an empty vector, and in an `if` it gives the error “argument is of length zero”. In an `if`, use the one with `&&`.
:::
