---
title: "Performance: measure before you speed up"
subtitle: Where the time goes, and how to stop losing it
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

There is more than one way to put a library of a thousand books in order. One puts each new book in its place and, to make room for it, moves all the ones that come after: with the first few books it goes well, but at the end each book means moving hundreds. Another begins by deciding how many shelves are needed and leaves the space ready, so each book goes straight to its slot. Both end up with the library in order, but one takes an afternoon and the other, a week. And before you look for a better method, it's worth timing the one you have: maybe the time isn't going where you think.

## The question

By now we know how to do the same calculation in many ways: with a loop, with `map()`, with an operation on vectors, with `Reduce()`, with functions that call themselves. They all give the same result. With 333 penguins you don't notice the difference; with ten million rows, it can be the difference between a second and an hour. How do you measure how long a piece of code takes? Where does the time go? And what can you do to make it faster?

## The idea

The golden rule is to **measure before you speed up**: intuition is often wrong about which part of a program is the slow one. There are three tools:

- `system.time(expr)` measures how long an expression takes;
- `bench::mark()` compares several versions of the same calculation: it repeats them many times, checks that they give the same result and says how long each one takes and how much memory it asks for;
- a **profiler**, `Rprof()` or the profvis package, says which functions a long program spends its time in.

And the most common reasons why an R program is slow are also few:

- **asking for memory over and over**: growing a vector element by element means copying the whole thing at each step;
- **loops where there could be vectors**: each pass of a loop is interpreted by R step by step; an operation on vectors is done in one go by the compiled code underneath R;
- **repeating work**: calculating the same thing many times. There, what you have to change is the algorithm, not the code.

:::{important} The times in this chapter
Times change from one computer to another, and from one day to another on the same computer. The ones in this chapter were measured with `bench::mark()` on the computer where the book was written. What matters isn't the milliseconds but the **proportions**: if one version is ten times faster than another, it still will be on your computer, more or less. That is why the viewers show how each version works, with little data, and the times are given separately.
:::

## Building it

### 1 · Growing a vector, or reserving it

This is the key program of the chapter. Two loops calculate the same squares. The first one makes the vector longer and longer with `c()`; the second creates it first, full of zeros, and then fills in each box.

:::{tip} Predict
With 5 elements, both loops take the same time, none at all. With 100,000, how many times slower do you think the first one is: twice, ten times, a thousand times?
:::

```{code-cell} r
n <- 5
growing <- c()
for (i in 1:n) {
  growing <- c(growing, i^2)
}
reserved <- numeric(n)
for (i in 1:n) {
  reserved[i] <- i^2
}
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Growing or reserving","etiqueta":"memory","idea":"In the first loop, growing is created again on each pass, one element longer: R copies the previous ones and adds one. In the second, reserved has its five boxes from the start, and each pass changes only one."},"archivo":"datos/trazas/23-performance-1.json"}
```

- In the first loop, `growing <- c(growing, i^2)` doesn't add an element to the vector that was there: it **creates a new one**, one element longer, copies the previous ones into it and puts the new one at the end. The viewer tells you so on each pass: “`growing` is created again, one element longer: R copies the previous 2 elements into a new vector and adds 9 at the end”.
- In the second, `numeric(n)` creates a vector with five zeros in one go. Each pass changes **one box**, without copying anything: “`reserved[2]` changes: it was 0 and now it is 4”.

With five elements there is no difference. But the version that grows copies 1 element on the second pass, 2 on the third, 3 on the fourth… With $n$ elements it copies about $n^2/2$ in total: with 100,000, about five billion copies. Measured with `bench::mark()`:

| Version | Time, with n = 100,000 | Memory asked for |
|---|---|---|
| growing the vector with `c()` | 7 s | 37 GB |
| reserving with `numeric(n)` and filling in | 3.4 ms | 0.8 MB |
| `(1:n)^2`, with vectors | 0.25 ms | 1.1 MB |

Growing the vector is about **2000 times** slower than reserving it, and it asks for a total of 37 GB of memory for a result that takes up less than 1 MB. And the version with vectors, without a loop, is another 14 times faster.

### 2 · Loops and vectors

Why is `sum(x)` faster than a loop that keeps adding? Both do the same additions, but in different ways.

```{code-cell} r
x <- c(4, 8, 15, 16, 23, 42)
total <- 0
for (v in x) {
  total <- total + v
}
total
sum(x)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Six passes or one line","etiqueta":"vectorizing","idea":"The loop makes six passes, and on each one R has to read the line, look up total and v, check their types and do one addition. sum(x) does all six additions in one go, inside a function written in C."},"archivo":"datos/trazas/23-performance-2.json"}
```

- The loop makes **one pass per element**. On each pass, R reads the instruction, looks up `total` and `v`, checks what type they are, adds and stores the result. All that work of interpreting is repeated six times, or a million.
- `sum(x)` is **a single call**. The additions are done by a function written in C, the language R itself is built in, which goes through the vector without asking anything at each step.

With a million numbers, the loop takes about 14 ms and `sum()`, 1 ms: about **14 times** less. That is why in R people prefer to **vectorize**: to write operations on whole vectors (chapter 2), with `sum()`, `mean()`, `cumsum()`, `ifelse()` and company. Loops aren't bad, and they are often the clearest way to write something; but if a loop does to each element something that already exists for vectors, it is worth changing it.

And `map()`? `map()` and `vapply()` also call an R function for each element, so they take about as long as a loop: with 100,000 elements, `map_dbl(1:1e5, \(i) i^2)` takes about 45 ms, and `(1:1e5)^2`, 0.2 ms. `map()` makes the code clearer (chapter 20), not faster.

### 3 · Repeating work

There are slow programs you can't fix by reserving memory or vectorizing, because the problem is the **algorithm**. The classic example is the Fibonacci sequence, where each number is the sum of the two before it: 1, 1, 2, 3, 5, 8, 13… Written just as it is defined, with a function that calls itself (chapter 5):

```{code-cell} r
fib <- function(n) {
  if (n <= 2) return(1)
  fib(n - 1) + fib(n - 2)
}
fib(5)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The same calculation, over and over","etiqueta":"recursion","idea":"Count the frames: fib(5) calls fib(4) and fib(3); fib(4) calls fib(3) again… Calculating fib(5) takes 9 calls, and fib(3) is calculated twice from scratch."},"archivo":"datos/trazas/23-performance-3.json"}
```

`fib(5)` needs `fib(4)` and `fib(3)`. But `fib(4)` in turn needs `fib(3)` and `fib(2)`: `fib(3)` is calculated **twice**, each time from scratch. The viewer shows the frames piling up and being taken down: it takes **9 calls** to get to 5.

Each number costs about as much as the two before it put together, so the number of calls grows like the sequence itself. `fib(30)` takes **1,664,079** calls, and each `fib(n)` takes about 1.6 times longer than the one before. No coding trick fixes that; you have to stop repeating work.

### 4 · Remembering what has already been calculated

The solution is to **memorize** each result the first time it is calculated, and look it up afterward. It is called *memoization*, and in R you write it with a vector outside the function and the double arrow from chapter 19:

```{code-cell} r
memo <- c(1, 1)
fib_memo <- function(n) {
  if (n <= length(memo) && !is.na(memo[n])) return(memo[n])
  r <- fib_memo(n - 1) + fib_memo(n - 2)
  memo[n] <<- r
  r
}
fib_memo(5)
memo
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Calculating each number once","etiqueta":"memoization","idea":"memo stores the numbers already calculated. Each time fib_memo() calculates a new one, it writes it down with <<-. When it needs it again, it reads it from memo and calls nobody: fib(5) needs only 7 calls."},"archivo":"datos/trazas/23-performance-4.json"}
```

- `memo` starts with the first two numbers, 1 and 1.
- `fib_memo(n)` first checks whether `memo[n]` already exists; if it does, it returns it without calculating anything.
- If not, it calculates it with the usual two calls, **writes it down** in `memo` with `memo[n] <<- r` and returns it.

`fib(5)` takes 7 calls instead of 9, and at the end `memo` holds `1 1 2 3 5`. The real difference shows up with large numbers: `fib(30)` takes **57** calls instead of 1,664,079. On the book's computer, `fib(25)` takes about 40 ms without a memory and about 0.06 ms with one: about **700 times** less. No code optimization gives you as much as replacing an algorithm that repeats work with one that doesn't.

The memoise package does it for you: `fast_fib <- memoise::memoise(fib)` returns a version of any function that remembers its results (a closure, chapter 19).

::::{div}
:class: afondo
### 5 · Memory, profiles and other languages

**How much space each thing takes.** `object.size()` says how much memory an object takes up. Not all types take up the same:

```{code-cell} r
integers <- 1:1000
reals <- as.numeric(integers)
strings <- as.character(integers)
object.size(integers)
object.size(reals)
object.size(strings)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A thousand numbers, three sizes","etiqueta":"in depth · object.size","idea":"The same thousand numbers take up about 4 KB as integers, 8 KB as reals (each one uses 8 bytes) and 64 KB as text, because each different text is stored separately."},"archivo":"datos/trazas/23-performance-5.json"}
```

A thousand integers take up 4048 bytes: 4 bytes each, plus a header. As reals, 8048: 8 bytes each. As text, 64,048, because each different string is stored separately, in a table, and the vector only stores where each one is. With a thousand identical strings, `rep("a", 1000)`, it is only 8104 bytes: the text is stored once. That is why a column of categories takes up less as a factor (chapter 6) than as text, if it repeats a lot.

**Copy on modify.** R copies an object when it is modified through another name (chapter 19). `tracemem(x)` tells you each time `x` is copied: after `y <- x`, the first time `y[1]` changes, R makes the copy and `tracemem()` announces it. Copies are the hidden cause of many slow programs with large tables.

**The profiler.** In a long program, `Rprof("profile.out")` starts writing down, every few milliseconds, which function is running; `Rprof(NULL)` stops it, and `summaryRprof("profile.out")` sums up which functions the time went to. More convenient: `profvis::profvis({ ... })` draws it as an interactive chart, line by line.

**C++ with Rcpp.** When a loop can't be vectorized, you can write it in C++ and call it from R with the Rcpp package:

```r
Rcpp::cppFunction("double sum_cpp(NumericVector x) {
  double total = 0;
  for (int i = 0; i < x.size(); i++) total += x[i];
  return total;
}")
sum_cpp(runif(1e6))
```

The first time, it has to be compiled, which takes a few seconds. After that, the C++ sum of a million numbers takes about 2.5 ms, five times less than the R loop (12.5 ms). And `sum()` still takes less than 1 ms: the functions in base R are already written in C and highly polished. Rcpp is for what R doesn't come with.

**In parallel.** If a calculation can be split into independent pieces, they can be split among the processor's cores: `parallel::mclapply(1:4, f, mc.cores = 2)` is like `lapply()`, but with two processes at once (on Windows, `parLapply()`). With pure functions (chapter 20), the result is the same. Splitting up the work has a cost, so it only pays off with pieces that take quite a while.

**R already cheats, in a good way.** `1:1e6` doesn't store a million numbers: R writes down only the beginning and the end, and generates each number when it is needed. `lobstr::obj_size(1:1e6)` says 680 bytes, even though `object.size()` counts the 4 MB it would take up. It is called ALTREP, and it is one of the reasons why it is better to measure than to assume.
::::

:::{admonition} The same idea in three languages
:class: seealso
Adding a million numbers with a loop or with the library function. In R, in Python and in Julia:

```r
total <- 0; for (v in x) total <- total + v      # slow: R interprets each pass
sum(x)                                            # fast: C on the inside
```

```python
total = 0
for v in x: total += v                            # slow
np.sum(x)                                         # fast: NumPy, in C
```

```julia
total = 0.0; for v in x; total += v; end          # fast, inside a function
sum(x)                                            # just as fast
```

R and Python are **interpreted** languages: a loop runs step by step, and the fast way is to leave it to functions written in C (the ones in base R, the ones in NumPy). Julia **compiles** each function to machine code the first time it is used: there, a well-written loop, inside a function, is as fast as `sum()`. It is Julia's reason for being, and one of the reasons why this collection has a book devoted to it.
:::

## Connections

- **Vectorizing** is the idea from chapter 2, “in R everything is a vector”, seen from the side of speed.
- Memoization uses a variable outside the function and `<<-`, from chapter 19, or a **closure**, as memoise does.
- The pure functions from chapter 20 are the ones you can **parallelize** without fear.
- In part V, **tests** check that a fast version gives the same as the slow one, which is what `bench::mark()` does before it measures.

## What is still missing

This chapter closes part IV, R on the inside: environments, functions, objects, code and speed. But so far we have written programs for ourselves, and they have almost always worked the first time. In the real world, programs are used by other people, they receive data we didn't expect, and they fail. A function that divides by zero, a table without the column you were counting on, a file that doesn't exist. How do you write a program that, when something goes wrong, says so clearly instead of failing silently, or carrying on with a wrong result? And how do you check that a function does what it should, today and after you change it? Those are [**errors and tests**](24-errors-and-testing.md), the first step toward working like a professional.

## Exercises

1. **Measuring it yourself.** Copy the three versions from section 1 into functions and compare them with `bench::mark()` for `n <- 10000`. Do the proportions hold on your computer?

2. **How many copies?** If a vector grows with `c()` until it has 1000 elements, about how many elements does R copy in total? And with 2000? What happens to the time when you double the size?

3. **Vectorizing.** Rewrite without a loop: `r <- numeric(length(x)); for (i in seq_along(x)) r[i] <- if (x[i] > 0) x[i] else 0`. Hint: `ifelse()` or `pmax()`.

4. **Counting calls.** How many calls does it take to calculate `fib(6)` with the version without a memory? Use the fact that the number of calls for `fib(n)` is 1 plus those for `fib(n - 1)` plus those for `fib(n - 2)`, with 1 call for `fib(1)` and for `fib(2)`.

5. **The memory stays.** After running `fib_memo(5)`, how many calls does `fib_memo(6)` make? Why so few?

6. **Don't guess.** A program reads a file, cleans the data with dplyr, fits twenty models and draws a chart, and it takes a minute. Before you change anything, what would you do to find out which part to speed up?

:::{div}
:class: afondo
7. **Texts and factors.** Create `shades <- sample(c("red", "green", "blue"), 1e5, replace = TRUE)` and compare `object.size(shades)` with `object.size(factor(shades))`. Which one takes up less, and why?

8. **Is C++ worth it?** Rcpp took a few seconds to compile the sum, and after that it did it in 2.5 ms against the 12.5 ms of the R loop. How many sums of a million numbers do you have to do for it to pay off? And if you use `sum()`?
:::

## Answers

1. The proportions should be similar: growing the vector, much slower; reserving, fast; with vectors, faster still. With `n <- 10000`, the version that grows is much less dramatic than with 100,000, because the cost grows with the square of `n`: with ten times fewer elements, about a hundred times fewer copies.
2. About $1000^2/2 = 500{,}000$ elements copied; with 2000, about 2 million. When you double the size, the copies, and with them the time, are multiplied by four: the cost is quadratic.
3. `r <- ifelse(x > 0, x, 0)` or, shorter and faster, `r <- pmax(x, 0)`.
4. 15 calls: `fib(3)` makes 3; `fib(4)`, $1 + 3 + 1 = 5$; `fib(5)`, $1 + 5 + 3 = 9$; and `fib(6)`, $1 + 9 + 5 = 15$.
5. 3 calls: `fib_memo(6)`, which needs `fib_memo(5)` and `fib_memo(4)`, and both are already in `memo`, so each one returns its value without calling anyone. Afterward, `memo` also holds the 8.
6. Measure. Wrap the program in `profvis::profvis({ ... })`, or measure each part with `system.time()`, and see where the time goes. Maybe the twenty models take 55 seconds and everything else, 5; then speeding up the reading of the file would be almost no use.

:::{div}
:class: afondo
7. The factor takes up less, about 400 KB against about 800 KB: each box of the factor is an integer of 4 bytes, and the three strings are stored just once, in the levels. The vector of strings stores in each box a reference of 8 bytes to its text.
8. Each sum saves about 10 ms compared with the R loop. If compiling takes about 7 seconds, you need about 700 sums to win that time back. Compared with `sum()` it never pays off: `sum()` is already faster than the C++ version, and there is nothing to compile.
:::
