---
title: "Distributions: the shape of data"
subtitle: Curves with a name that answer without counting
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Measure the height of the students in a class and draw the histogram. Most of them are close to the mean; a few are very tall and a few are very short. Measure a thousand students, and the histogram gets smoother until it looks like a bell. Toss ten coins many times and write down how many heads come up: five is the most frequent, and ten heads almost never come up. These are patterns that appear in very different places, again and again, and that is why they have a name.

## The question

The previous chapter left us with a bell: the mass of the Adelies, around 3700 g and almost symmetric. What proportion of Adelies weighs more than 4500 g? You can count them, of course. But can you calculate it without counting, from the shape alone? And if you can, you can also calculate probabilities of things that haven't happened yet. For example: what is the probability of passing a test by answering at random?

## The idea

A **probability distribution** is a model of how the values of a variable are spread out. There are two kinds:

- **continuous** ones, such as the **normal**, are described by a density curve, and the probability of an interval is the **area** under the curve in that interval;
- **discrete** ones, such as the **binomial**, give a probability to each possible value: 0 correct answers, 1 correct answer, 2 correct answers…

The normal is fixed by two numbers: its **mean**, which says where the center of the bell is, and its **standard deviation**, which says how wide it is. The binomial counts the successes in a fixed number of independent trials, and it is fixed by the number of trials and the probability of success in each one.

In R, each distribution has **four functions**, all named in the same way: one letter in front of the name of the distribution.

:::{important} The four letters: `d`, `p`, `q`, `r`
| Letter | What it returns | Normal | Binomial |
|---|---|---|---|
| `d` | the density: the height of the curve (or the probability of a value, if it is discrete) | `dnorm()` | `dbinom()` |
| `p` | the cumulative probability: the area to the left, P(X ≤ x) | `pnorm()` | `pbinom()` |
| `q` | the quantile: the value that leaves a given probability to its left (the inverse of `p`) | `qnorm()` | `qbinom()` |
| `r` | random numbers that follow the distribution | `rnorm()` | `rbinom()` |

The scheme works for all of them: the uniform (`unif`), the Poisson (`pois`), the exponential (`exp`), Student's t (`t`)… You learn four letters, and they work for every one.
:::

## Building it

### 1 · How many Adelies weigh more than 4500 g?

This is the star program of the chapter. It calculates the mean and the standard deviation of the Adelies' mass, and with them it asks the normal for the proportion that goes over 4500 g. Then it counts the real Adelies, to compare.

:::{tip} Predict
The normal is a model, not the data. Do you think the proportion it calculates will match the one you get by counting? Will it be larger or smaller?
:::

```{code-cell} r
library(dplyr)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
adelies <- penguins |> filter(species == "Adelie")
m <- mean(adelies$body_mass_g)
s <- sd(adelies$body_mass_g)
pnorm(4500, mean = m, sd = s, lower.tail = FALSE)
mean(adelies$body_mass_g > 4500)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The normal versus the count","etiqueta":"pnorm","idea":"With just two numbers, the mean m and the standard deviation s, the normal calculates the proportion of Adelies above 4500 g. The last line counts them for real. Compare the two answers in the console."},"archivo":"datos/trazas/16-distributions-1.json"}
```

The 146 Adelies have a mean mass `m` of 3706.2 g and a standard deviation `s` of 458.6 g. With those two numbers, `pnorm()` gives the area of the bell:

- `pnorm(4500, mean = m, sd = s)` would be the area **to the left** of 4500, the proportion of Adelies that weigh 4500 g or less;
- `lower.tail = FALSE` asks for the area **to the right**, that of the ones that weigh more: **0.0417**, or 4.2%.

Counting them, `mean(adelies$body_mass_g > 4500)` gives **0.0479**: that is 7 out of 146. The normal falls a little short, but not by much: 4.2% of 146 is about 6 Adelies, and there are 7. A model made of two numbers gets it almost exactly right. And it would work just as well for any other weight, without counting again.

:::{note} The normal table, without a table
In high school, this calculation is done by standardizing and looking it up in the table: $z = (4500 - 3706.2)/458.6 = 1.73$, the table gives $P(Z \le 1.73) = 0.9582$, and the answer is $1 - 0.9582 = 0.0418$. `pnorm()` does the same without a table and without rounding $z$ to two decimals. That is why it gives 0.0417.
:::

### 2 · The curve on top of the histogram

Does the bell of the normal look like the real histogram? You can check by drawing the curve on top of it.

```{code-cell} r
library(dplyr)
library(tidyr)
library(ggplot2)
penguins <- read.csv("data/penguins.csv") |> drop_na()
adelies <- penguins |> filter(species == "Adelie")
m <- mean(adelies$body_mass_g)
s <- sd(adelies$body_mass_g)
ggplot(adelies, aes(x = body_mass_g)) +
  geom_histogram(aes(y = after_stat(density)), binwidth = 250) +
  stat_function(fun = dnorm, args = list(mean = m, sd = s), color = "#7A1F36", linewidth = 1)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The bell on top of the histogram","etiqueta":"dnorm · stat_function","idea":"The histogram, on a density scale, and on top of it the curve of the normal with the mean and the standard deviation of the Adelies. If the model is good, the curve follows the outline of the bars."},"archivo":"datos/trazas/16-distributions-2.json"}
```

Two details make the histogram and the curve comparable:

- `aes(y = after_stat(density))` changes the height of the bars: instead of counting penguins, each bar measures its **density**, so that the area of all of them together is 1, just like the area under the curve;
- `stat_function(fun = dnorm, args = list(mean = m, sd = s))` draws the function `dnorm()` with the mean and the standard deviation of the Adelies. `dnorm()` is the `d` of the normal: the height of the bell at each point.

The curve follows the outline of the bars well: centered on 3700 g, symmetric, and with tails that fade out toward 2800 and 4800 g. There is one more detail: the last bar, the one on the right, rises above the curve. There are a few more Adelies there than the normal expects, and that is why, in the previous section, the model fell a little short.

### 3 · The four functions

The four letters are easier to see with the **standard normal**, the one with mean 0 and standard deviation 1, which is the one R uses if you give it neither `mean` nor `sd`.

```{code-cell} r
dnorm(0)
pnorm(1.96)
qnorm(0.975)
pnorm(c(1, 2, 3)) - pnorm(c(-1, -2, -3))
set.seed(2026)
rnorm(3)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"d, p, q and r","etiqueta":"standard normal","idea":"Each line uses one letter. Notice that pnorm() and qnorm() are inverses: one goes from 1.96 to 0.975, and the other comes back. And that rnorm() gives the same numbers every time set.seed(2026) is repeated."},"archivo":"datos/trazas/16-distributions-3.json"}
```

- `dnorm(0)` is the **height** of the bell at the center: 0.399. It is not a probability: in a continuous distribution, the probability of an exact value is 0, and what has a probability is the intervals.
- `pnorm(1.96)` is the **area to the left** of 1.96: 0.975.
- `qnorm(0.975)` goes the opposite way: the value that leaves 97.5% of the area to its left, **1.96**. `p` goes from a value to a probability; `q`, from a probability to a value.
- Subtracting areas gives the probability of an interval, and with vectors you get three at once (chapter 2): between −1 and 1 there is **68.3%** of the area; between −2 and 2, **95.4%**; between −3 and 3, **99.7%**. This is the 68-95-99.7 rule: in any normal, almost everything falls less than three standard deviations from the mean.
- `rnorm(3)` gives three **random** numbers with a normal distribution: 0.521, −1.080 and 0.139. `set.seed(2026)` sets the **seed** of the generator: with the same seed, the same numbers always come out, and anyone can repeat your result.

### 4 · The binomial: passing a test at random

A test has 10 questions with 4 options each, and only one is correct. If you answer them all at random, each question is a trial with a probability of 0.25 of getting it right, and the number of correct answers follows a **binomial** with 10 trials and probability 0.25. What is the probability of getting 5 or more right?

```{code-cell} r
library(ggplot2)
correct <- data.frame(k = 0:10, p = dbinom(0:10, size = 10, prob = 0.25))
sum(correct$p)
pbinom(4, size = 10, prob = 0.25, lower.tail = FALSE)
ggplot(correct, aes(x = k, y = p)) +
  geom_col() +
  scale_x_continuous(breaks = 0:10)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Right by chance","etiqueta":"dbinom · pbinom","idea":"The table correct has the probability of each number of correct answers, from 0 to 10. The probabilities add up to 1, and the tallest bar is at 2: the most likely thing, when answering at random, is to get 2 right."},"archivo":"datos/trazas/16-distributions-4.json"}
```

- `dbinom(0:10, size = 10, prob = 0.25)` gives the probability of **each** number of correct answers, from 0 to 10. In a discrete distribution, the `d` is indeed a probability. The most likely thing is to get **2** right (0.282), and getting 8 or more is so unlikely that you can't even see the bar.
- `sum(correct$p)` is **1**: some number of correct answers between 0 and 10 has to come up.
- `pbinom(4, ..., lower.tail = FALSE)` gives the probability of **more than 4** correct answers, that is, of 5 or more: **0.0781**. Passing by answering at random happens fewer than 8 times out of every 100.
- In the chart, `scale_x_continuous(breaks = 0:10)` puts a mark at each whole number of correct answers. Without it, ggplot2 would put marks at 2.5, 5 and 7.5, which make no sense for counting correct answers.

:::{warning} With discrete ones, watch out for “or more”
`pbinom(4, ...)` is P(X ≤ 4), and with `lower.tail = FALSE` it is P(X > 4), which for whole numbers is the same as P(X ≥ 5). For “5 or more” you write a **4**, not a 5. With `pbinom(5, ..., lower.tail = FALSE)` you would get P(X ≥ 6). With continuous ones this doesn't happen: P(X > 4500) and P(X ≥ 4500) are equal, because an exact value has probability 0.
:::

::::{div}
:class: afondo
### 5 · Is it really normal?

The curve fits the histogram, but a histogram depends on the width of the intervals. A finer test is the **quantile plot**, or Q-Q plot: it sets each piece of data against the value it would have if the distribution were exactly normal. If it is, the points fall on a line.

```{code-cell} r
library(dplyr)
library(tidyr)
library(ggplot2)
penguins <- read.csv("data/penguins.csv") |> drop_na()
adelies <- penguins |> filter(species == "Adelie")
ggplot(adelies, aes(sample = body_mass_g)) +
  geom_qq() +
  geom_qq_line()
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The Q-Q plot","etiqueta":"in depth · geom_qq","idea":"Each point is an Adelie: horizontally, where it would fall if the mass were normal; vertically, its real mass. The closer they are to the line, the more normal the distribution is."},"archivo":"datos/trazas/16-distributions-5.json"}
```

The aesthetic here is `sample`, not `x`: the chart sorts the data and sets it against the quantiles of the standard normal. In the center, the points follow the line. On the left they are above it: the lightest Adelies weigh more than the normal would say, so that tail is shorter than the bell's. The steps are there because the masses are rounded to 25 g. The Shapiro-Wilk test, `shapiro.test(adelies$body_mass_g)`, gives a p-value of 0.042: with 146 pieces of data, it detects that the mass is **not exactly** normal. And even so, section 1 showed that the model gets it right almost to the unit. No real data is exactly normal; the useful question is whether the normal is a good enough approximation for what you want to calculate.

**Density is not probability.** `dnorm(0, sd = 0.1)` is 3.99, more than 1. It is not an error: a very narrow bell has to be very tall for its area to still be 1. Heights can go over 1; areas, never.

**The binomial, approximated by the normal.** With many trials, the binomial looks like a normal with the same mean, $np$, and the same standard deviation, $\sqrt{npq}$. The usual rule is to use it when $np > 5$ and $nq > 5$, and with the **continuity correction**: since the binomial jumps from one whole number to the next, “30 or more” becomes “more than 29.5”. With a test of 100 questions with 4 options, $np = 25$ and $nq = 75$:

```r
pbinom(29, size = 100, prob = 0.25, lower.tail = FALSE)                 # exact: 0.1495
pnorm(29.5, mean = 25, sd = sqrt(100 * 0.25 * 0.75), lower.tail = FALSE)  # with the correction: 0.1493
pnorm(30, mean = 25, sd = sqrt(100 * 0.25 * 0.75), lower.tail = FALSE)    # without the correction: 0.1241
```

With the correction, the approximation is right to the third digit; without it, it is off by 2.5 points. With R you no longer need the approximation to calculate, because `pbinom()` gives the exact value, but it explains why so many things end up being normal.

**Other distributions with a name.** The **Poisson** counts rare events in an interval, such as the emails that arrive in an hour; the **exponential** measures the waiting time between them; **Student's t** is a normal with thicker tails, and it will appear in the chapter on models. All of them with their four letters: `dpois()`, `pexp()`, `qt()`…
::::

:::{admonition} The same idea in three languages
:class: seealso
The proportion of Adelies above 4500 g according to the normal. In R, in Python with SciPy and in Julia with Distributions:

```r
pnorm(4500, mean = 3706.2, sd = 458.6, lower.tail = FALSE)
```

```python
from scipy.stats import norm
norm.sf(4500, loc=3706.2, scale=458.6)
```

```julia
using Distributions
ccdf(Normal(3706.2, 458.6), 4500)
```

All three give 0.0417. In Python and in Julia, the distribution is an object with its methods: `cdf` is R's `p`, `pdf` is the `d`, and `ppf` or `quantile` is the `q`. And the area on the right has a name of its own: `sf` (*survival function*) in SciPy and `ccdf` (the complementary cumulative) in Julia.
:::

## Connections

- The `r` functions are the engine of **simulation**, in the next chapter: with `rnorm()`, `rbinom()` or `sample()` you repeat an experiment thousands of times in a second.
- In the chapter on **models**, the errors of a line are assumed to be normal, and Student's t will say whether a slope is really different from zero.
- The normal and binomial problems from **high school and from college entrance exams** are solved with `pnorm()`, `qnorm()` and `pbinom()`, without tables. They are good for checking solutions done by hand.
- `ggplot2` draws any curve with `stat_function()`, and `after_stat(density)` puts the histogram on the same scale.

## What is still missing

For the normal and the binomial there is a formula, and an R function that calculates it. But many questions don't fit any distribution with a name. If a test takes away points for each wrong answer, what grade do you get on average by answering at random, and what is the probability of passing? In a class of 30, what is the probability that two students have their birthday on the same day? There is a way to answer without a formula: repeat the experiment thousands of times with random numbers and count how many times it happens. That is [**simulation**](17-simulation.md).

## Exercises

1. **The males.** Repeat section 1 with the male Adelies only. What proportion goes over 4500 g according to the normal? And by counting them?

2. **The heaviest 10%.** From what mass on do you find the heaviest 10% of Adelies, according to the normal? Use `qnorm()`. Compare it with `quantile(adelies$body_mass_g, 0.9)`.

3. **The 68-95-99.7 rule.** What proportion of Adelies is less than one standard deviation from the mean? And less than two, and three? Hint: `mean(abs(adelies$body_mass_g - m) <= s)`.

4. **A longer test.** A test has 20 questions with 4 options. What is the probability of getting 10 or more right by answering at random?

5. **They add up to 1.** Why is `sum(dbinom(0:10, size = 10, prob = 0.25))` exactly 1? Would the sum of `dnorm()` at many points be 1?

6. **Few or many.** With `set.seed(1)`, calculate the mean of `rnorm(5, mean = m, sd = s)`. Repeat with `set.seed(1)` and 10,000 numbers. Which one gets closer to `m`, and why?

:::{div}
:class: afondo
7. **More than 1.** `dnorm(0, sd = 0.1)` is 3.99. How can a density go over 1, if probabilities can't?

8. **Continuity correction.** In the test of 100 questions from section 5, why is 29.5 used in the normal approximation of “30 or more”, and not 30?
:::

## Answers

1. The 73 males have a mean of 4043.5 g and a standard deviation of 346.8 g. `pnorm(4500, mean = 4043.5, sd = 346.8, lower.tail = FALSE)` gives 0.094, and counting them you get 0.096: 7 out of 73. Among the males, going over 4500 g is twice as frequent as among all the Adelies, because the 7 Adelies over 4500 g are males.
2. `qnorm(0.9, mean = m, sd = s)` gives 4293.9 g. The real quantile, `quantile(adelies$body_mass_g, 0.9)`, is 4325 g: the model is off by about 30 g.
3. 65.8% less than one standard deviation away, 96.6% less than two and 100% less than three. The rule says 68.3%, 95.4% and 99.7%: the Adelies follow it quite well.
4. `pbinom(9, size = 20, prob = 0.25, lower.tail = FALSE)` gives 0.0139, a little more than once out of every 100. With more questions, passing at random is much harder than with 10 (0.0781).
5. Because 0, 1, …, 10 are all the possible results, and one of them has to come up. The sum of `dnorm()` isn't: densities are heights, and what is 1 is the area under the curve, not the sum of heights.
6. With 5 numbers, the mean comes out as 3765.5 g, 59 g away from `m`; with 10,000, it comes out as 3703.2 g, only 3 g away. With more data, the large and small values balance out better, and the mean gets closer to that of the distribution. This is the law of large numbers, which the next chapter will use in depth.

:::{div}
:class: afondo
7. Because density is not a probability: it is a height. What must be 1 at the most is the area under the curve. A normal with standard deviation 0.1 is very narrow, and for its area to be 1 it has to be very tall.
8. Because the binomial takes only whole values, and the normal is continuous. The value 30 of the binomial is spread, in the normal, over the interval from 29.5 to 30.5; to include the whole of 30, “30 or more” starts at 29.5. With 30 you would lose half of that bar, and that is why without the correction you get 0.1241 instead of 0.1495.
:::
