---
title: "Models: a line that predicts"
subtitle: Fitting, measuring the uncertainty and predicting
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In the Hooke's law experiment, you hang weights from a spring and measure how much it stretches. The points fall almost in a straight line, and with a ruler you draw the line that fits them best. Its slope tells you how stiff the spring is, and with the line you can predict the stretch for a weight nobody has hung yet. But if two students draw the line by eye, they get two slightly different lines. Which one is the right one?

## The question

In chapter 15, `geom_smooth(method = "lm")` drew a line through the penguins that went up about 50 grams for each millimeter of flipper. Where exactly does that line come from? How sure can we be of those 50 grams? And can we use it to predict how much a penguin will weigh when all we know is its flipper?

## The idea

A **linear model** describes one variable as a line in terms of another, plus an error:

$$\text{mass} = b_0 + b_1 \cdot \text{flipper} + \text{error}$$

$b_0$ is the intercept, $b_1$ the slope, and the error gathers everything the flipper doesn't explain. The right line is the **least squares** one: of all the possible lines, the one that makes the sum of the squares of the **residuals** smallest. The residuals are the vertical distances between each point and the line. It doesn't depend on anyone's steady hand: with the same data, the same line always comes out.

In R, the function is `lm()` (*linear model*), with a **formula**: `lm(body_mass_g ~ flipper_length_mm, data = penguins)` reads “the mass as a function of the flipper, with the data in `penguins`”. It is the same tilde as in `y ~ x` in `geom_smooth()` and in `facet_wrap(~island)`.

:::{important} One model, five questions
| Question | Function |
|---|---|
| Which line came out? | `coef(model)` |
| What does it predict for a new case? | `predict(model, newdata = ...)` |
| How far off is it for each piece of data? | `residuals(model)` |
| How much does it explain, and can you trust the slope? | `summary(model)` |
| Between which values is the real slope? | `confint(model)` |
:::

## Building it

### 1 · The penguins' line

This is the key program of the chapter. It fits the model, asks for its coefficients, predicts the mass of a penguin with a 200 mm flipper and measures how much the line explains.

:::{tip} Predict
Look at the chart in chapter 15. How much do you think a penguin with a 200 mm flipper weighs, more or less?
:::

```{code-cell} r
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
model <- lm(body_mass_g ~ flipper_length_mm, data = penguins)
coef(model)
predict(model, newdata = data.frame(flipper_length_mm = 200))
summary(model)$r.squared
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The penguins' line","etiqueta":"lm","idea":"lm() calculates the least squares line and stores it in model. Then each line asks it a question: its coefficients, its prediction for 200 mm of flipper and how much of the mass it explains."},"archivo":"datos/trazas/18-models-1.json"}
```

- `coef(model)` gives the line: an intercept of **−5872.1** g and a slope of **50.15** g per millimeter. It is the line from chapter 15, with its numbers.
- `predict()` calculates the mass for a flipper of 200 mm: $-5872.09 + 50.1533 \cdot 200 = $ **4158.6** g. `newdata` has to be a data frame with a column that has the same name as the one in the formula.
- `summary(model)$r.squared` is the **coefficient of determination**, $R^2$: **0.762**. The flipper explains 76% of the variation in mass between penguins; the remaining 24% depends on other things. In a line with a single variable, $R^2$ is the square of the correlation: $0.873^2 = 0.762$.

The intercept makes no sense on its own: it is the mass of a penguin with a 0 mm flipper, which would weigh −5872 g. The line only holds near the data, between 172 and 231 mm of flipper. Predicting outside that range is **extrapolating**, and a line doesn't know that the mass can't be negative.

### 2 · Why that line: least squares

What is special about the slope 50.15? The function `ss()` calculates the sum of the squares of the residuals for any slope (with the intercept that makes the line pass through the center of the data). We try it with five slopes:

```{code-cell} r
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
x <- penguins$flipper_length_mm
y <- penguins$body_mass_g
ss <- function(b1) {
  b0 <- mean(y) - b1 * mean(x)
  sum((y - b0 - b1 * x)^2)
}
sapply(c(40, 45, 50.15, 55, 60), ss)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The line that is least wrong","etiqueta":"least squares","idea":"sapply() calls ss() with five slopes. Each call calculates the intercept b0 and the sum of the squares of the residuals. The smallest is the one for 50.15, the slope from lm()."},"archivo":"datos/trazas/18-models-2.json"}
```

The five sums, in millions of grams squared: 57.9 with slope 40, 52.9 with 45, **51.2** with 50.15, 52.7 with 55 and 57.5 with 60. The smallest is the one for 50.15: no other line is less wrong, measured this way. `lm()` doesn't try slopes one by one: it calculates the slope in one go with a formula, $b_1 = \dfrac{\text{cov}(x, y)}{\text{var}(x)}$, and `cov(x, y) / var(x)` gives exactly 50.15.

Why squares? Because that way positive and negative residuals don't cancel out, large errors count for more than small ones, and the best line comes out of a simple formula.

The **residuals** are what the model doesn't explain. The first penguin in the table has a 181 mm flipper and weighs 3750 g; the line predicts 3205.6 g for it, so its residual is **+544.4** g: it weighs more than its flipper would suggest. Least squares residuals always add up to 0, and their spread, `sigma(model)`, is **393.3** g: it is the typical error of a prediction, how far off the line is for an ordinary penguin.

### 3 · How sure can we be of the slope?

The slope comes from 333 penguins. With another 333, it would come out somewhat different. `summary()` and `confint()` say how much it could change, and the bootstrap from chapter 17 lets you check it without formulas.

```{code-cell} r
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
model <- lm(body_mass_g ~ flipper_length_mm, data = penguins)
summary(model)$coefficients
confint(model)
set.seed(2026)
slopes <- replicate(10000, coef(lm(body_mass_g ~ flipper_length_mm, data = penguins[sample(nrow(penguins), replace = TRUE), ]))[2])
quantile(slopes, c(0.025, 0.975))
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"The uncertainty of the slope","etiqueta":"summary · confint · bootstrap","idea":"The table of coefficients gives, for each one, its estimate, its standard error, the t value and the p-value. confint() gives the 95% interval with a formula; the bootstrap calculates it by resampling the penguins 10,000 times."},"archivo":"datos/trazas/18-models-3.json"}
```

The table of coefficients has one row per coefficient and four columns:

- `Estimate`: the estimate, 50.15 g/mm for the slope;
- `Std. Error`: its **standard error**, 1.54 g/mm, how much the slope would change from one sample to another;
- `t value`: the estimate divided by its standard error, 32.6. The slope is more than 32 standard errors away from 0;
- `Pr(>|t|)`: the **p-value**, the probability of finding a slope at least this far from 0 if the flipper had nothing to do with the mass. Here it is 3 · 10⁻¹⁰⁵, practically 0: the relationship is not a coincidence.

`confint(model)` gives the 95% **confidence interval**: the real slope is, with high confidence, between **47.1** and **53.2** g/mm. The bootstrap resamples the 333 penguins 10,000 times, fits the line in each sample and gives the middle 95% of the slopes: from **47.3** to **53.0**. Two very different paths, a formula and a simulation, arrive at almost the same place.

:::{note} Student's t
The interval from `confint()` doesn't use the normal but **Student's t**, a bell with thicker tails that takes into account that the standard error is also an estimate. With a lot of data, the t can hardly be told apart from the normal. It is the same idea that is behind `t.test()`: for the mean mass of the Adelies, `t.test(adelies$body_mass_g)` gives an interval from 3631.1 to 3781.2 g, and the bootstrap in chapter 17 gave 3633.0 to 3782.4 g.
:::

### 4 · Predicting, with its uncertainty

A prediction without a margin of error says little. `predict()` gives two very different intervals, depending on the question:

```{code-cell} r
library(tidyr)
library(ggplot2)
penguins <- read.csv("data/penguins.csv") |> drop_na()
model <- lm(body_mass_g ~ flipper_length_mm, data = penguins)
new_penguin <- data.frame(flipper_length_mm = 200)
predict(model, newdata = new_penguin, interval = "confidence")
predict(model, newdata = new_penguin, interval = "prediction")
ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g)) +
  geom_point(color = "grey60") +
  geom_smooth(method = "lm", formula = y ~ x) +
  geom_vline(xintercept = 200, linetype = "dashed")
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Two intervals","etiqueta":"predict","idea":"The confidence interval says where the line is: it is narrow. The prediction interval says where one particular penguin will fall: it is much wider. The gray band of geom_smooth() is the first one."},"archivo":"datos/trazas/18-models-4.json"}
```

Both are centered on 4158.6 g, but they answer different questions:

- `interval = "confidence"`: how much do penguins with a 200 mm flipper weigh **on average**? Between **4116.1** and **4201.1** g. It is narrow, because with 333 penguins we know very well where the line is.
- `interval = "prediction"`: how much will **one** particular penguin with a 200 mm flipper weigh? Between **3383.6** and **4933.5** g. It is much wider, because the variation from one penguin to another, the 393 g of `sigma(model)`, is added to the uncertainty of the line.

In the chart, the gray band of `geom_smooth()` is the **confidence** interval: where the line is, not where the penguins fall. That is why almost all the points are outside it. Confusing the two intervals is one of the most common mistakes when reading a model.

### 5 · More than one variable

The mass doesn't depend on the flipper alone. In `lm()`, you add variables to the formula with `+`. And if one of them is text, such as the species or the sex, R treats it as a factor (chapter 6).

```{code-cell} r
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
full <- lm(body_mass_g ~ flipper_length_mm + species + sex, data = penguins)
coef(full)
summary(full)$r.squared
predict(full, newdata = data.frame(flipper_length_mm = 200, species = "Adelie", sex = c("female", "male")))
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Flipper, species and sex","etiqueta":"lm with several variables","idea":"Now there is one coefficient for each numeric variable and one for each level of the factors, except the first, which is the reference. The prediction compares a female and a male Adelie with the same flipper."},"archivo":"datos/trazas/18-models-5.json"}
```

There are five coefficients. The one for each level of a factor compares it with the **reference level**, the first in alphabetical order: Adelie for the species and female for the sex.

- `flipper_length_mm`: **20.0** g per millimeter, for the same species and sex.
- `speciesChinstrap`: **−87.6** g compared with an Adelie with the same flipper and the same sex; `speciesGentoo`: **+836.3** g.
- `sexmale`: **+530.4** g compared with a female of the same species and the same flipper.

$R^2$ goes up from 0.762 to **0.867**: with species and sex, the model explains almost 87% of the variation. And the slope of the flipper goes down from 50 to 20 g/mm. It is not a contradiction: in the simple model, the flipper also got the credit for the species and the sex, because gentoos and males have both longer flippers and more mass. Now each variable has its own coefficient, and the flipper keeps only its own share.

The prediction shows it in numbers: with a 200 mm flipper, a female Adelie would weigh **3639.2** g, and a male, **4169.5** g, exactly 530.4 g more.

::::{div}
:class: afondo
### 6 · Beyond the line

**One line per species.** With `+`, the three species share the slope of the flipper and are only shifted up or down. With `*`, each species has its own slope: `lm(body_mass_g ~ flipper_length_mm * species, data = penguins)` adds the **interaction** terms `flipper_length_mm:speciesChinstrap` and `flipper_length_mm:speciesGentoo`. The slopes come out as 32.7 g/mm in Adelies, 34.6 in chinstraps (32.7 + 1.9) and 54.2 in gentoos (32.7 + 21.5): one line for each cloud of color in the chart from chapter 15. In gentoos, each millimeter of flipper goes with much more mass.

**Looking at the residuals.** A linear model assumes that the residuals have no shape: that they don't follow any curve, that their spread is similar over the whole range and that they are roughly normal (chapter 16). `plot(model)` draws four charts to check it, and with ggplot2 you can make the main one: `ggplot(data.frame(fitted = fitted(model), residual = residuals(model)), aes(fitted, residual)) + geom_point() + geom_hline(yintercept = 0)`. If the points form a curve, the relationship is not a line.

**A single factor with two levels is a t-test.** `lm(body_mass_g ~ sex, data = penguins)` gives an intercept of 3862.3 g, the mean mass of the females, and a coefficient `sexmale` of 683.4 g, the difference from the mean of the males (4545.7 g). Its p-value is the same as that of `t.test(body_mass_g ~ sex, data = penguins, var.equal = TRUE)`. Many classic tests are linear models in disguise.

**Correlation is not causation.** The model says that penguins with longer flippers weigh more, not that lengthening a penguin's flipper would make it heavier. The two things grow together because a larger penguin has more of everything. A model with observed data describes associations; to talk about causes you need an experiment, or much more careful reasoning.

**Extrapolating is dangerous.** `predict(model, newdata = data.frame(flipper_length_mm = c(0, 260)))` gives −5872 g and 7168 g. No penguin in the study had a flipper outside the range from 172 to 231 mm, and the line knows nothing about what happens beyond it.
::::

:::{admonition} The same idea in three languages
:class: seealso
The model of the mass as a function of the flipper. In R, in Python with statsmodels and in Julia with GLM:

```r
lm(body_mass_g ~ flipper_length_mm, data = penguins)
```

```python
smf.ols("body_mass_g ~ flipper_length_mm", data=penguins).fit()
```

```julia
lm(@formula(body_mass_g ~ flipper_length_mm), penguins)
```

All three use the same formula, which was born in S and R and copied by the others: in Python, statsmodels reads it from a string (`import statsmodels.formula.api as smf`); in Julia, it is GLM's `@formula` macro. And all three give −5872.1 and 50.15.
:::

## Connections

- `lm()` is the door to **generalized linear models**, with `glm()`: logistic regression predicts a probability (will they pass?) instead of a quantity.
- The model is an R **object**: a list with class `lm`. That is why `print(model)` and `summary(model)` show different things about the same object. How that works internally is the subject of the chapter on objects, in part IV.
- Confidence intervals and p-values are those of the **hypothesis tests** of classical statistics, and the bootstrap from chapter 17 lets you check them without formulas.
- The **distributions** from chapter 16 are at the center: the errors are assumed to be normal, and Student's t gives the intervals.

## What is still missing

This chapter closes part III: reading data, transforming it, drawing it and modeling it. But there is something we have been using for a while without asking how it works. In `lm(body_mass_g ~ flipper_length_mm, data = penguins)`, in `aes(x = flipper_length_mm)` or in `filter(species == "Adelie")`, we write column names without quotes, as if they were variables. But `flipper_length_mm` isn't a variable of the program: if you write it on its own, R says `object 'flipper_length_mm' not found`. So how do those functions find it? Where does R look for names? The answer is [**environments**](19-environments.md), and with them begins part IV, R on the inside.

## Exercises

1. **The bill.** Fit a model of the mass as a function of the bill length. What is the slope? What is its $R^2$? Does it predict better or worse than the flipper?

2. **By hand.** With the coefficients from section 1, calculate by hand the mass the model predicts for a penguin with a 190 mm flipper. Check the result with `predict()`.

3. **A residual.** The third penguin in the table has a 195 mm flipper and weighs 3250 g. What does the model predict for it? What is its residual? Does it weigh more or less than its flipper would suggest?

4. **The zero slope.** If the flipper had nothing to do with the mass, what would the real slope be? Is that value inside the interval from `confint()`? What does that mean?

5. **Two intervals.** Explain in your own words why the prediction interval for 200 mm (from 3383.6 to 4933.5 g) is much wider than the confidence interval (from 4116.1 to 4201.1 g).

6. **The reference level.** In the model from section 5, how much more would a male gentoo weigh than a female Adelie with the same flipper?

:::{div}
:class: afondo
7. **Slopes by species.** With the interaction model from section 6, what is the slope of the flipper in chinstraps? Is it the same as the one you get by fitting a line to the chinstraps alone?

8. **A single factor.** In `lm(body_mass_g ~ sex, data = penguins)`, what do the intercept and the coefficient `sexmale` mean? Check it with `tapply(penguins$body_mass_g, penguins$sex, mean)`.
:::

## Answers

1. `lm(body_mass_g ~ bill_length_mm, data = penguins)` gives a slope of 86.8 g per millimeter of bill and an $R^2$ of 0.347. It predicts quite a bit worse than the flipper, which explained 76%: the bill explains only 35% of the variation in mass.
2. $-5872.09 + 50.153 \cdot 190 = 3657.0$ g. `predict(model, newdata = data.frame(flipper_length_mm = 190))` gives the same result.
3. The model predicts $-5872.09 + 50.1533 \cdot 195 = 3907.8$ g for it. Its residual is $3250 - 3907.8 = -657.8$ g: it weighs quite a bit less than its flipper would suggest.
4. It would be 0. The interval from `confint()`, from 47.1 to 53.2, is very far from 0, so the relationship between the flipper and the mass is not a coincidence. It is the same thing the p-value says, practically 0.
5. The confidence interval takes into account only where the line is, which with 333 penguins is measured very well. The prediction interval adds the variation from one penguin to another: two penguins with the same flipper can weigh hundreds of grams more or less than each other, and that doesn't shrink with more data.
6. $836.3 + 530.4 = 1366.7$ g: the coefficient for gentoo plus the one for male, because both are compared with the reference, Adelie and female.

:::{div}
:class: afondo
7. $32.69 + 1.88 = 34.6$ g per millimeter: the slope for Adelies plus the interaction term for chinstraps. It is the same as the slope you get by fitting a line to the chinstraps alone.
8. The intercept, 3862.3 g, is the mean mass of the females, the reference level. The coefficient `sexmale`, 683.4 g, is how much more the males weigh on average: 4545.7 − 3862.3. `tapply()` gives 3862.3 for the females and 4545.7 for the males.
:::
