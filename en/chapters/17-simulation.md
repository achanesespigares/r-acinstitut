---
title: "Simulation: repeating to find out"
subtitle: When there is no formula, you count
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

What is the probability of getting at least one six when you roll four dice? You can calculate it with a formula. But you can also roll the four dice a thousand times, write down in how many of them a six comes up, and divide by a thousand. By hand it takes an afternoon; a computer does it in a fraction of a second, and can repeat it a million times. The idea has the name of a casino, the **Monte Carlo method**: the mathematician Stanisław Ulam came up with it in the 1940s, while playing solitaire.

## The question

The previous chapter ended with two questions that no distribution with a name can answer. In a class of 30 students, what is the probability that two of them have their birthday on the same day? If a test takes away points for each wrong answer, what grade do you get on average by answering at random, and what is the probability of passing? Can you answer without a formula?

## The idea

**Simulating** means repeating a random experiment many times on the computer and counting how many times the thing you care about happens. By the law of large numbers, the more times you repeat it, the closer the proportion you get is to the real probability.

:::{important} The recipe for a simulation
1. **One experiment.** Write the experiment once, with random numbers: `sample()` to draw from a set of values, `rbinom()`, `rnorm()` or `runif()` for the distributions from the previous chapter.
2. **Many times.** Repeat it with `replicate(10000, experiment)`. If the experiment is a single `r…()` function, just ask it for 10,000 numbers at once.
3. **Count.** Summarize the results. The proportion of times something happens is the mean of a logical vector, `mean(results)`, because `TRUE` counts as 1 and `FALSE` as 0 (chapter 2).

And before you start, `set.seed()`, so that anyone can repeat your exact numbers.
:::

A simulation doesn't give the exact answer but an **estimate**, with an error that can be measured. That error goes down with the square root of the number of repetitions: to divide it by 10, you need 100 times more repetitions.

## Building it

### 1 · The birthday problem

This is the star program of the chapter. It draws the birthdays of a class of 30, checks whether any of them is repeated, and then repeats the experiment with 10,000 classes.

:::{tip} Predict
In a class of 30 students, what do you think the probability is that at least two have their birthday on the same day? Write down a number before you go on.
:::

```{code-cell} r
set.seed(2026)
birthdays <- sample(1:365, size = 30, replace = TRUE)
any(duplicated(birthdays))
shared <- replicate(10000, any(duplicated(sample(1:365, size = 30, replace = TRUE))))
mean(shared)
1 - prod((365:336) / 365)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The birthday problem","etiqueta":"sample · replicate","idea":"birthdays is a made-up class: 30 birthdays drawn from the 365 days of the year. shared stores, for 10,000 classes, whether any day is repeated in each one. Its mean is the proportion of classes with a shared birthday."},"archivo":"datos/trazas/17-simulation-1.json"}
```

Step by step:

- `sample(1:365, size = 30, replace = TRUE)` draws 30 days of the year: the birthdays of a made-up class. `replace = TRUE` lets a day come up more than once, which is exactly what we are looking for. The model assumes that all days are equally likely, and it ignores February 29.
- `duplicated(birthdays)` marks with `TRUE` the days that had already come up before, and `any()` says whether there are any. In this class, there are: two students have their birthday on day 12 of the year, January 12.
- `replicate(10000, ...)` repeats the whole experiment with 10,000 different classes and stores in `shared` a logical vector with a `TRUE` or a `FALSE` per class.
- `mean(shared)` gives the proportion of classes with a repeated birthday: **0.7116**.

More than 70%. Almost everyone bets on quite a bit less, because they think of their own birthday. But nobody has to share a birthday with you: any two students will do, and in a class of 30 there are 435 possible pairs.

The last line is the exact formula. The probability that the 30 birthdays are all different is $\frac{365}{365} \cdot \frac{364}{365} \cdots \frac{336}{365}$, and what we want is the opposite: **0.7063**. The simulation is off by five thousandths. We didn't need to know the formula to get that close.

### 2 · A test that takes points away

A test has 10 questions with 4 options. Each correct answer adds 1 point and each wrong one takes away 0.25. If a student answers everything at random, what grade do they get on average, and what is the probability of reaching 5?

```{code-cell} r
set.seed(2026)
correct <- rbinom(10000, size = 10, prob = 0.25)
grades <- correct - 0.25 * (10 - correct)
mean(grades)
mean(grades >= 5)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"10,000 students at random","etiqueta":"rbinom","idea":"You don't need replicate() here: rbinom() gives the correct answers of 10,000 students at once, and a single operation with vectors calculates their 10,000 grades."},"archivo":"datos/trazas/17-simulation-2.json"}
```

This time you don't need `replicate()`. The number of correct answers of a student who answers at random is a binomial with 10 trials and probability 0.25 (chapter 16), and `rbinom(10000, ...)` gives the correct answers of **10,000 students** at once. The grade is an operation with vectors (chapter 2): the correct answers minus 0.25 for each wrong one, and the wrong ones are `10 - correct`.

- The mean grade is **0.62**. The penalty of 0.25 isn't enough to cancel out the guessing: when you answer at random, each question adds, on average, $0.25 \cdot 1 - 0.75 \cdot 0.25 = 0.0625$ points, and the 10 questions, 0.625.
- The probability of passing is **0.0196**: 196 of the 10,000 simulated students pass. To reach 5 you need 6 correct answers, and the previous chapter calculates it exactly: `pbinom(5, size = 10, prob = 0.25, lower.tail = FALSE)` gives 0.0197.

The simulation agrees with the formula, and it has one advantage too: if the rules of the test change (a minimum grade, a maximum number of questions you can answer, a different penalty per question), you only have to change one line. The formula you would have to work out again.

### 3 · An experiment with a loop

Some experiments can't be written in a single line. How many times do you have to roll a die until a six comes up? It depends on luck, and the experiment is a `while` loop (chapter 4): roll as long as the six doesn't come up.

```{code-cell} r
set.seed(8)
rolls <- 0
die <- 0
while (die != 6) {
  die <- sample(1:6, size = 1)
  rolls <- rolls + 1
}
rolls
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Rolling until you get a six","etiqueta":"while","idea":"On each pass, the die is rolled with sample(1:6, size = 1) and one roll is added. The while asks again whether die is different from 6; the first time the six comes up, it stops.","columnas":["rolls","die"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/17-simulation-3.json"}
```

With this seed, the six comes up on the **fifth** roll. To find out how many rolls it takes **on average**, you put the experiment in a function (chapter 5) and repeat it:

```r
until_six <- function() {
  rolls <- 0
  die <- 0
  while (die != 6) {
    die <- sample(1:6, size = 1)
    rolls <- rolls + 1
  }
  rolls
}
set.seed(2026)
r <- replicate(10000, until_six())
mean(r)        # 6.0688
max(r)         # 57
mean(r >= 20)  # 0.032
```

On average it takes about **6** rolls, which is what intuition says for something that happens once out of every 6 times. But the mean hides a lot: in one of the 10,000 rounds it took 57 rolls, and in 3.2% of the rounds, 20 or more. The simulation gives the whole distribution, not just the mean.

### 4 · How many repetitions do you need?

A simulation with few repetitions misleads you. To see it, you can draw how the birthday estimate changes as classes are added.

```{code-cell} r
library(ggplot2)
set.seed(2026)
shared <- replicate(10000, any(duplicated(sample(1:365, size = 30, replace = TRUE))))
path <- data.frame(n = 1:10000, estimate = cumsum(shared) / (1:10000))
ggplot(path, aes(x = n, y = estimate)) +
  geom_line() +
  geom_hline(yintercept = 0.7063, color = "#7A1F36") +
  scale_x_log10()
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The estimate settles down","etiqueta":"cumsum · geom_line","idea":"Each point on the line is the proportion of classes with a shared birthday, counting only the first n. At the beginning it jumps a lot; with thousands of classes, it sticks to the exact answer, the burgundy line."},"archivo":"datos/trazas/17-simulation-4.json"}
```

`cumsum(shared)` counts the shared birthdays so far, and dividing by `1:10000` gives the estimate after each number of classes. The horizontal axis is on a logarithmic scale (`scale_x_log10()`), so that you can see the first classes and the last ones well at the same time.

- With **1** class, the estimate is 1: that class had a shared birthday, and there is no more information.
- With **10**, you get 0.70; with **100**, 0.65, still far from the answer.
- With **1000**, 0.707, and with **10,000**, 0.7116, now very close to the burgundy line, the exact answer.

The standard error of a proportion estimated with $n$ repetitions is $\sqrt{p(1-p)/n}$. With $p = 0.7$ and 10,000 repetitions, that is 0.0046: the difference between 0.7116 and 0.7063 is just about that size. To gain one more decimal of precision you would need a million classes.

::::{div}
:class: afondo
### 5 · Resampling the data: the *bootstrap*

Simulation also lets you measure the uncertainty of real data. The mean mass of the 146 Adelies is 3706.2 g. But if the researchers had measured another 146 Adelies, the mean would have come out somewhat different. How different?

The ***bootstrap*** answers without formulas. It treats the sample as if it were the population: it draws 146 Adelies from it **with replacement** (some will come up twice and others not at all), calculates their mean, and repeats. The variation of those means imitates the variation there would be between different samples.

```{code-cell} r
library(dplyr)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
adelies <- penguins |> filter(species == "Adelie")
set.seed(2026)
averages <- replicate(10000, mean(sample(adelies$body_mass_g, replace = TRUE)))
quantile(averages, c(0.025, 0.975))
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Resampling 10,000 times","etiqueta":"in depth · bootstrap","idea":"Each value of averages is the mean of a made-up sample, drawn from the 146 Adelies with replacement. The middle 95% of those means is the confidence interval."},"archivo":"datos/trazas/17-simulation-5.json"}
```

`sample(x, replace = TRUE)` without `size` draws as many values as `x` has, with replacement. The middle 95% of the 10,000 means goes from **3633.0** to **3782.4** g: it is a 95% **confidence interval** for the mean mass of the Adelies. In the chapter on models, the classic formula, `t.test(adelies$body_mass_g)`, will give 3631.1 to 3781.2 g, almost the same. The advantage of the bootstrap is that it works the same way with any statistic: the median, a correlation, the slope of a line.

**Random numbers aren't random.** R generates **pseudorandom** numbers: a formula, the Mersenne-Twister algorithm (`RNGkind()` tells you so), that produces a sequence that looks random but is completely determined by its starting point, the seed. That is why `set.seed()` makes the results repeatable. Without a seed, R starts from the time and the process number, and each run gives different numbers.

**Vectorize or repeat.** `rbinom(10000, ...)` is much faster than `replicate(10000, rbinom(1, ...))`, because it does all the work in one go. `replicate()` is for when the experiment doesn't fit into a single `r…()` function, like the ones with the birthdays or the die.
::::

:::{admonition} The same idea in three languages
:class: seealso
The birthday problem with 10,000 classes of 30, in R, in Python with NumPy and in Julia:

```r
mean(replicate(10000, any(duplicated(sample(1:365, size = 30, replace = TRUE)))))
```

```python
classes = np.random.default_rng(2026).integers(1, 366, size=(10000, 30))
np.mean([len(set(c)) < 30 for c in classes])
```

```julia
mean(length(unique(rand(1:365, 30))) < 30 for _ in 1:10_000)
```

NumPy draws a matrix of 10,000 rows in one go, one row per class, and in each row it compares how many different days there are with the 30 students. Julia writes the experiment inside a generator, `for _ in 1:10_000`, and takes its mean (with `using Statistics`). In Python you get 0.7066; each language has its own random number generator, so the same seed doesn't give the same numbers, but they all come close to 0.7063.
:::

## Connections

- The `r` functions of the **distributions** in the previous chapter are the engine of simulation, and simulation lets you check their formulas.
- In **models**, the bootstrap will give the uncertainty of the slope of a line, and it will be compared with the one `lm()` calculates.
- The loops from chapter 4, the functions from chapter 5 and the mean of a logical vector from chapter 2 are exactly the pieces of a simulation.
- Outside statistics, simulating is the way to study what has no formula: lines at a supermarket, epidemics, investment portfolios, the traffic of a city.

## What is still missing

In chapter 15, a line passed between the penguins and went up about 50 grams for each millimeter of flipper. But where exactly does that line come from? How sure can we be of those 50 grams? And, above all, can we use it to predict how much a penguin will weigh when all we know is its flipper? Fitting a line to some data, measuring its uncertainty and predicting with it means building a [**model**](18-models.md).

## Exercises

1. **The magic number.** Repeat the birthday simulation with a class of 23. What probability do you get? Compare it with the formula, `1 - prod((365:343) / 365)`.

2. **A fair penalty.** Repeat the simulation of the test, but taking away a third of a point for each wrong answer: `grades <- correct - (10 - correct) / 3`. What is the mean grade? Why?

3. **Ruling out one option.** A student can rule out one option in each question, and chooses at random among the other three. With the penalty of 0.25, what mean grade do they get? Is it worth answering, or is it better to leave the questions blank?

4. **Two dice.** Simulate 10,000 rolls of two dice with `replicate()` and estimate the probability that they add up to 7. What is it exactly?

5. **A six on average.** Without simulating, why does the mean number of rolls until you get a six have to be close to 6?

6. **Without a seed.** Run `mean(rbinom(100, size = 10, prob = 0.25))` twice without `set.seed()`. Do you get the same numbers? What changes if you put `set.seed(1)` in front of each one?

:::{div}
:class: afondo
7. **Monty Hall.** In a game show there are three doors, and behind one of them there is a car. You choose one; the host, who knows where the car is, opens one of the two that are left, with a goat behind it, and offers to let you switch. If you switch, you win exactly when your first choice was a goat. Simulate it: `replicate(10000, { prize <- sample(1:3, 1); choice <- sample(1:3, 1); prize != choice })`. Is it worth switching?

8. **The median.** Do the bootstrap of the **median** of the Adelies' mass. What 95% interval do you get? Why do the resampled medians jump in steps of 25 g?
:::

## Answers

1. With `set.seed(2026)` and 10,000 classes of 23, you get 0.5052. The formula gives 0.5073. With only 23 students, it is already more likely that two of them share a birthday than that they don't: that is why 23 is the problem's famous number.
2. The mean comes out as practically 0: −0.003 with `set.seed(2026)`. With 4 options and a penalty of a third, each question answered at random adds, on average, $0.25 \cdot 1 - 0.75 \cdot \frac{1}{3} = 0$. It is the penalty that makes guessing neither win nor lose anything.
3. `correct <- rbinom(10000, size = 10, prob = 1/3)` and the same formula for the grade: the mean is 1.66 points with `set.seed(2026)`. It is worth answering: each question adds, on average, $\frac{1}{3} - \frac{2}{3} \cdot 0.25 = \frac{1}{6}$ of a point, more than the 0 you get by leaving it blank.
4. `mean(replicate(10000, sum(sample(1:6, 2, replace = TRUE)) == 7))` gives 0.1654 with `set.seed(2026)`. Exactly, it is $\frac{6}{36} = \frac{1}{6} = 0.1667$: there are 6 pairs that add up to 7 among the 36 possible ones.
5. Because the six comes up, on average, once out of every 6 rolls. In 6000 rolls there will be about 1000 sixes, separated on average by 6 rolls. The long waits (up to 57 in the simulation) are balanced by the sixes that come up on the first roll.
6. Without a seed, each run gives a different number, because each time R starts from a different place in its sequence. With `set.seed(1)` in front, both give exactly the same number.

:::{div}
:class: afondo
7. With `set.seed(2026)`, switching wins 67.4% of the time. Exactly, $\frac{2}{3}$: your first choice is right once out of every 3 times, and switching wins the other 2. It is worth switching. It is one of the problems where intuition fails the most, and the simulation settles it in one line.
8. `replicate(10000, median(sample(adelies$body_mass_g, replace = TRUE)))` and then `quantile(..., c(0.025, 0.975))`: with `set.seed(2026)`, from 3550 to 3800 g. The masses are rounded to 25 g, and with 146 pieces of data, an even number, the median is the mean of the two middle values; that is why it takes only a few values, in multiples of 12.5 g, and almost always of 25 g.
:::
