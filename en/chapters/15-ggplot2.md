---
title: "ggplot2: drawing in layers"
subtitle: A chart is built like a sentence, piece by piece
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

In the physics lab, you always make a graph in the same order. First you decide which quantity goes on each axis, and you draw the axes with their scale. Then you mark the points, one per measurement. If the points line up, you draw the line that fits them best. At the end you write the title and the units. Each step is drawn on top of the previous one, and nobody starts with the line.

## The question

At the end of the previous chapter, there were questions left that a table doesn't answer well: does a penguin's mass grow with the length of its flipper? Are there odd penguins, far from the others? Do the three species separate or mix? To see it, you have to draw 333 penguins. How do you explain a drawing to R without telling it, point by point, where each thing goes?

## The idea

The **ggplot2** package builds charts following the **grammar of graphics**, an idea by the statistician Leland Wilkinson: every statistical chart, however different it may look, is described with the same pieces. The three essential ones are:

- the **data**: a data frame, with one row per observation (the tidy data from the previous chapter);
- the **aesthetics**, inside `aes()`: which column goes to each visual property, such as the horizontal position (`x`), the vertical position (`y`), the color or the size;
- the **geometries**, the `geom_…()` functions: which mark is drawn, such as points, bars, lines or boxes.

The pieces are added with `+`, like the layers of the lab graph. More pieces can come afterward: titles (`labs()`), panels (`facet_wrap()`), scales (`scale_…()`) and themes (`theme_…()`).

:::{important} One chart, three questions
1. What **data** is drawn?
2. Which **column** goes to each visual property?
3. With what **mark** is each row drawn?

`ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g)) + geom_point()` answers all three: the penguins; the flipper horizontally and the mass vertically; one point per penguin.
:::

## Building it

### 1 · A chart, layer by layer

This is the key program of the chapter. It removes the rows with any missing data (with `drop_na()`, from the previous chapter) and draws the mass against the flipper in four steps.

:::{tip} Predict
The first line of the chart, `ggplot(...)`, doesn't have any `geom_…()` yet. If R drew the chart right there, what would you see?
:::

```{code-cell} r
library(ggplot2)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g)) +
  geom_point(aes(color = species)) +
  geom_smooth(method = "lm", formula = y ~ x, color = "black") +
  labs(x = "Flipper length (mm)", y = "Body mass (g)", color = "Species")
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"A chart, layer by layer","etiqueta":"ggplot","idea":"Look at the drawing after each +. ggplot() only prepares the canvas with the axes; geom_point() puts one point per penguin, colored by species; geom_smooth() adds the line; labs() changes the titles. No layer erases the previous ones."},"archivo":"datos/trazas/15-ggplot2-1.json"}
```

Layer by layer:

- `ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g))` prepares the **canvas**: the data and which column goes to each axis. R already knows the scale, flipper lengths from 172 to 231 mm and masses from 2700 to 6300 g, and it draws the axes. But there is no mark yet: the canvas comes out empty.
- `geom_point(aes(color = species))` draws **one point per row**: 333 points. Its `aes()` connects another column, `species`, to the color, and ggplot2 adds the legend by itself.
- `geom_smooth(method = "lm", formula = y ~ x, color = "black")` calculates the **line** that best fits the points and draws it with a gray band of uncertainty. `formula = y ~ x` says “`y` as a function of `x`”; if you don't write it, ggplot2 uses it anyway and tells you so with a message.
- `labs()` changes the titles of the axes and of the legend. It doesn't touch any data.

The chart answers the three questions at once. The mass **grows** with the flipper: the line goes up about 50 grams for each millimeter of flipper. There are few odd penguins: almost all of them are close to the cloud of their species. And the species **do separate**: the gentoos form a cloud of their own, at the top right, while the Adelies and the chinstraps mix at the bottom left.

:::{note} The `+` goes at the end of the line
A chart that takes several lines must end each line with `+`. That way R knows that the sentence goes on. If you put the `+` at the beginning of the next line, R takes the chart as finished on the previous line, draws it without that layer and then complains with ``Cannot use `+` with a single argument``. ggplot2's message helps: it asks whether you accidentally put the `+` on a new line.
:::

:::{warning} Inside or outside `aes()`
- **Inside** `aes()` goes whatever depends on a column: `aes(color = species)` paints each point according to its species.
- **Outside** `aes()` goes whatever is the same for all of them: `color = "black"` paints the whole line black.

If you swap them, it goes wrong. With `geom_point(aes(color = "blue"))`, ggplot2 thinks `"blue"` is a column with a single value: all the points come out in the first color of its palette, a salmon pink, and a legend appears that says “blue”. And with `geom_point(color = species)`, without `aes()`, R looks for a variable `species` outside the table and stops: `object 'species' not found`.
:::

### 2 · One variable: bars and histograms

To see how a single variable is spread out, one aesthetic is enough. If the variable is text, such as `species`, the rows for each value are counted. If it is numeric, such as the mass, the values are divided into intervals.

```{code-cell} r
library(ggplot2)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
ggplot(penguins, aes(x = species)) +
  geom_bar()
ggplot(penguins, aes(x = body_mass_g)) +
  geom_histogram(aes(fill = species), binwidth = 250)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Bars and a histogram","etiqueta":"geom_bar · geom_histogram","idea":"geom_bar() does the counting by itself: you don't need count(). geom_histogram() cuts the mass into intervals of 250 g and raises a bar in each one. The fill by species shows which species each piece of the mountain belongs to."},"archivo":"datos/trazas/15-ggplot2-2.json"}
```

- `geom_bar()` **counts** by itself: you don't need `count()`. Three bars come out, with 146 Adelies, 68 chinstraps and 119 gentoos.
- `geom_histogram(binwidth = 250)` cuts the mass axis into **intervals** of 250 grams and in each one raises a bar as tall as the number of penguins that fall in it. The interval with the most penguins is the one from 3375 to 3625 g, with 47.
- `aes(fill = species)` fills each bar by species, stacking the pieces. Without the fill you would see a single mountain, with the tallest bars between 3250 and 4000 g and a long tail to the right. With the fill you can see whose tail it is: the gentoos'.

You choose the width of the intervals, `binwidth`, by eye, and it changes the drawing. With very narrow intervals, the histogram comes out jagged; with very wide ones, the shape is erased. Try several before settling on one.

### 3 · Comparing groups: boxes and bars

To compare the mass between species there are two classic charts. The **box plot** summarizes each group in five numbers. The **bar chart** draws a table that is already summarized, such as `summary_table` from chapter 13.

```{code-cell} r
library(ggplot2)
library(dplyr)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
ggplot(penguins, aes(x = species, y = body_mass_g)) +
  geom_boxplot()
summary_table <- penguins |>
  group_by(species, sex) |>
  summarise(average = mean(body_mass_g), .groups = "drop")
ggplot(summary_table, aes(x = species, y = average, fill = sex)) +
  geom_col(position = "dodge")
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Boxes and bars","etiqueta":"geom_boxplot · geom_col","idea":"In each box, the line is the median, and the box covers the middle half of the penguins. Then geom_col() draws summary_table just as it is: one bar per row, and position = \"dodge\" puts the ones for females and males side by side."},"archivo":"datos/trazas/15-ggplot2-3.json"}
```

In the **box plot**:

- the line inside is the **median**: 3700 g in Adelies and in chinstraps, 5050 g in gentoos;
- the box goes from the first quartile to the third and covers **the middle half** of the penguins: in the Adelies, from 3362.5 to 4000 g;
- the whiskers reach the most extreme penguin that isn't too far from the box, and the ones beyond that are drawn on their own, as **outliers**. Only the chinstraps have any: two.

In the **bar chart**, `geom_col()` doesn't count anything: it draws **one bar per row**, with the height given in the `average` column. That is the difference from `geom_bar()`, which counts the rows. `position = "dodge"` puts the bars for females and males **side by side**; without it, they would be stacked one on top of the other, and the total height would be the sum of the two means, which doesn't mean anything.

The two charts complement each other. The bars say that the males weigh more in all three species; the box also shows how much the penguins vary within each species.

### 4 · Panels

When a chart shows too much at once, you can split it into **panels**, one for each value of a variable. All the panels share the axes, so you can compare them at a glance.

```{code-cell} r
library(ggplot2)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g, color = species)) +
  geom_point() +
  facet_wrap(~island)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"One panel per island","etiqueta":"facet_wrap","idea":"facet_wrap(~island) splits the chart into three panels, one per island, with the same axes. That way you can see which species live on each island."},"archivo":"datos/trazas/15-ggplot2-4.json"}
```

This time the color goes in the `aes()` of `ggplot()`, not in that of the geometry: that way it holds for **all** the layers of the chart. `facet_wrap(~island)` reads “one panel for each island”. The tilde `~` is the one from R's formulas, the same as in `y ~ x`.

The panels show what the table of zeros said in the previous chapter. On Torgersen there are only Adelies; on Biscoe, Adelies and gentoos; on Dream, Adelies and chinstraps. And the Adelies are the same on all three islands: their cloud falls in the same place in the three panels, around a flipper length of 190 mm and a mass of 3700 g.

::::{div}
:class: afondo
### 5 · What a chart without color hides

A scatter plot without groups can mislead you. This chart draws the depth of the bill against its length, first with one line for all the penguins and then with one line for each species:

```{code-cell} r
library(ggplot2)
library(tidyr)
penguins <- read.csv("data/penguins.csv") |> drop_na()
ggplot(penguins, aes(x = bill_length_mm, y = bill_depth_mm)) +
  geom_point(aes(color = species)) +
  geom_smooth(method = "lm", formula = y ~ x, color = "black") +
  geom_smooth(aes(color = species), method = "lm", formula = y ~ x)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"One line or three","etiqueta":"in depth · Simpson","idea":"The black line, for all the penguins together, goes down. The three colored lines, one per species, go up. Both things are true at once: it is Simpson's paradox."},"archivo":"datos/trazas/15-ggplot2-5.json"}
```

The black line **goes down**: with all the penguins together, the longer the bill, the less deep it is (the correlation is −0.23). But the three colored lines **go up**: within each species, the longer, the deeper (correlations of 0.39 in Adelies and 0.65 in chinstraps and gentoos). Both things are true at once. Gentoos have a long, shallow bill, and Adelies a short, deep one: when you put them together, the difference between species hides the relationship within each one. This is **Simpson's paradox**, and you only see it when you color by group.

**A chart is an object.** `ggplot()` doesn't draw anything: it returns an object of class `ggplot`, which holds the data, the aesthetics, the layers and the theme. R draws it when it prints it, like any other value. That is why you can store it and keep working on it:

```r
p <- ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g)) + geom_point()
p + theme_minimal()                                   # the same chart, with another theme
ggsave("flipper.png", p, width = 16, height = 10, units = "cm", dpi = 300)
```

`p$layers` is the list of layers: here, just one. `labs()`, themes and scales are not layers: they change other parts of the object.

**Your own scales.** Each aesthetic has its scale, and `scale_…()` changes it. With `scale_color_manual(values = c(Adelie = "#7A1F36", Chinstrap = "#C9A227", Gentoo = "#2E6E8E"))`, each species has the color you choose; with `scale_y_log10()`, the vertical axis switches to a logarithmic scale.

**The order of the bars** is that of the factor's levels (chapter 6). With text, ggplot2 sorts alphabetically; for another order, turn the column into a factor with the levels in the order you want: `mutate(species = factor(species, levels = c("Gentoo", "Adelie", "Chinstrap")))`.

**`+` is not `|>`.** The pipe passes data from one function to the next; `+` adds layers to a chart. You can start with a pipe and finish with layers, `penguins |> filter(island == "Dream") |> ggplot(aes(x = species)) + geom_bar()`, but between layers it is always `+`. If you write `|>`, ggplot2 complains, `` `mapping` must be created by `aes()` ``, and asks whether you meant `+`.
::::

:::{admonition} The same idea in three languages
:class: seealso
The chart of the flipper and the mass, colored by species. In R with ggplot2, in Python with plotnine and in Julia with AlgebraOfGraphics:

```r
ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g, color = species)) + geom_point()
```

```python
ggplot(penguins, aes("flipper_length_mm", "body_mass_g", color="species")) + geom_point()
```

```julia
draw(data(penguins) * mapping(:flipper_length_mm, :body_mass_g, color = :species) * visual(Scatter))
```

plotnine copies the grammar of ggplot2 almost word for word; the difference is that in Python the names of the columns go in quotes. AlgebraOfGraphics uses the same pieces, data, aesthetics and geometry, but combines them with `*`. In Python, the most common libraries are matplotlib and seaborn. matplotlib doesn't follow the grammar: there you say directly what to draw, not how to translate columns into marks.
:::

## Connections

- In the chapter on **models**, the line from `geom_smooth(method = "lm")` will come out of `lm()`, with its numbers: the slope of about 50 grams per millimeter and the strength of the relationship.
- The histogram is the door to **distributions**, in the next chapter: the shape of the mountain has a name.
- **dplyr and tidyr** prepare the data and ggplot2 draws it. Almost every chart begins with a pipe that filters, summarizes or lengthens the table.
- The **factors** from chapter 6 decide the order of the bars and of the panels, and the **dates** from chapter 11 give axes with months and years.

## What is still missing

Draw the histogram of the Adelies alone, `penguins |> filter(species == "Adelie") |> ggplot(aes(x = body_mass_g)) + geom_histogram(binwidth = 250)`, and you get a bell shape: many penguins around 3700 g, fewer and fewer as you move away on both sides, and almost symmetric. Is it a coincidence? If a known curve described that bell, you could answer questions like this one without counting penguins one by one: what proportion of Adelies weighs more than 4500 g? The curves that describe how data is spread out are [**distributions**](16-distributions.md).

## Exercises

1. **Mapping or setting.** Write the chart of the flipper and the mass with all the points in gray. Does `color = "grey50"` go inside or outside `aes()`? What would come out with the other option?

2. **The width of the intervals.** Draw the histogram of the mass, without fill, with `binwidth = 50` and with `binwidth = 1000`. What is lost in each case?

3. **Penguins per island.** Draw with `geom_bar()` how many penguins there are on each island, with the bars filled by species. Which island has the most penguins?

4. **The lost `+`.** What happens if you write the chart like this? What does R draw, and what message comes out?

   ```r
   ggplot(penguins, aes(x = species))
     + geom_bar()
   ```

5. **Flippers by species.** Draw a box plot of the flipper length by species. Which species has the highest median, and what is it?

6. **Long for drawing.** In the previous chapter, `long` had one row per species and year, with the columns `species`, `year` and `n`. Draw with `geom_col()` how many penguins were measured each year, with the bars filled by species. Why can't it be done with the wide table `by_year`?

:::{div}
:class: afondo
7. **Simpson.** In section 5, why does the line for all the penguins go down if the three lines for the species go up? Which species has the shortest bill, and which one the least deep?

8. **Layers and non-layers.** `p <- ggplot(penguins, aes(x = flipper_length_mm, y = body_mass_g)) + geom_point() + geom_smooth(method = "lm", formula = y ~ x) + labs(x = "Flipper")`. What is `length(p$layers)`? Why isn't it 3?
:::

## Answers

1. Outside: `geom_point(color = "grey50")`, because the color is the same for all the points and doesn't depend on any column. Inside, `geom_point(aes(color = "grey50"))`, the points would come out in the first color of the palette, a salmon pink, with a legend that says “grey50”.
2. With `binwidth = 50`, the histogram comes out jagged: there are few penguins in each interval, and the shape is lost in the noise. With `binwidth = 1000`, a few wide bars are left and the shape is lost: the gentoos' tail melts into the rest.
3. `ggplot(penguins, aes(x = island)) + geom_bar(aes(fill = species))`. Biscoe, with 163 penguins: 44 Adelies and 119 gentoos. Then come Dream, with 123, and Torgersen, with 47.
4. R takes the chart as finished on the first line and draws it: a canvas with the species on the horizontal axis and no bars. Then it runs `+ geom_bar()` on its own and stops with ``Cannot use `+` with a single argument``, which asks whether you accidentally put the `+` on a new line.
5. `ggplot(penguins, aes(x = species, y = flipper_length_mm)) + geom_boxplot()`. The gentoos, with a median of 216 mm, against 190 mm in the Adelies and 196 mm in the chinstraps.
6. `ggplot(long, aes(x = year, y = n, fill = species)) + geom_col()`. Each aesthetic needs **one** column: to put the year on the horizontal axis, the year has to be a column. In `by_year` it is spread over the names of three columns, `2007`, `2008` and `2009`. With the table from the previous chapter, 110 penguins were measured in 2007, 114 in 2008 and 120 in 2009.

:::{div}
:class: afondo
7. Because the species occupy different places on the chart. Adelies have the shortest bill (38.8 mm on average) and a deep one (18.3 mm); gentoos, a long one (47.6 mm) and the least deep (15.0 mm). The line for all of them goes from the Adelies' cloud, at the top left, to the gentoos', at the bottom right, and that is why it goes down. Within each cloud, on the other hand, the relationship goes up.
8. 2. Only `geom_point()` and `geom_smooth()` are layers: they draw marks. `labs()` changes the titles, which are stored in another part of the object, `p$labels`.
:::
