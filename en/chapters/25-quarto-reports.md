---
title: "Reports with Quarto: the analysis that writes itself"
subtitle: Text, code and results in a single document, generated again when the data changes
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

Every term a teacher prepares the report for her group: the class average, how many have passed, a chart with the grades. She does it like this: she calculates in R, copies the numbers into a text document, exports the chart as an image and pastes it in. An afternoon's work. And then a student contests an exam, the grade changes, and it all has to be done again: calculate, copy, export, paste. Worse still: if she forgets to change one number, the report says one thing and the data another.

A printed cookbook has the same problem: if you change the recipe, you have to print it again. But imagine a recipe that cooked itself when you opened it, with the ingredients you have in the fridge today. That is a **reproducible** report.

## The question

So far, the code has lived in one place (the console, a `.R` file) and the explanations in another. Can you write a single document that holds, **all at once**, the text that explains, the code that calculates and the results, numbers and charts? One that is generated again with a single command when the data changes, without copying anything by hand? And that works for Dream just as it does for Biscoe, changing only the name of the island?

## The idea

**Quarto** is a program that turns a `.qmd` document into a report: a web page, a PDF, a Word document, a set of slides. A `.qmd` has three ingredients:

- a **YAML header**, between two `---` lines, with the title, the format and other options;
- **text in Markdown**, the usual simple format: `##` for a heading, `**bold**`, lists with hyphens;
- **code blocks**, which start with ` ```{r} ` and end with ` ``` `. At the beginning of each block, the lines that start with `#|` are its **options**: whether the code is shown, whether it is run, what caption the chart has.

And inside the text, **inline code**: `` `{r} nrow(island)` `` is replaced by its value, 168, when the report is generated.

To generate it, Quarto hands the R code over to **knitr**, which runs the blocks one after another, in order, and collects what they write and what they draw. Then the program **pandoc** puts it all together in the format you asked for. From the terminal, the command is `quarto render report.qmd`; in RStudio or Positron, the **Render** button.

:::{important} A document starts from scratch
Every time Quarto generates a report, it opens a **new, empty R session** and runs the blocks **from top to bottom**. It sees nothing of what you have in your console. That is why a report is reproducible: everything it needs is written in it. And that is why, if it works, it will work just the same tomorrow, on another computer or with other data.
:::

## Building it

### 1 · A report that writes itself

This is the key document of the chapter: a report on the penguins of one island. It has the header, a block that prepares the data and shows nothing, a heading and a paragraph with inline code, a table of species, a chart with its caption and a final paragraph that refers to the chart.

:::{tip} Predict
There are four code blocks, but they don't all leave the same thing in the report. What goes into the report from the first block, the one with `#| include: false`? And from the chart block, which has `#| echo: false`? In what order do things appear?
:::

````qmd
---
title: "The penguins of an island"
lang: en
format: html
params:
  island: "Biscoe"
---

```{r}
#| include: false
library(dplyr)
library(ggplot2)
penguins <- read.csv("data/penguins.csv")
island <- filter(penguins, island == params$island)
```

## The island of `{r} params$island`

On the island of `{r} params$island`, `{r} nrow(island)` penguins were measured. These are their species:

```{r}
count(island, species)
```

```{r}
#| label: fig-mass
#| fig-cap: "Body mass by species"
#| echo: false
#| warning: false
ggplot(island, aes(species, body_mass_g)) +
  geom_boxplot()
```

The mean mass is `{r} round(mean(island$body_mass_g, na.rm = TRUE))` grams, and each species is distributed as in @fig-mass.
````

```{anywidget} ../widgets/informe.mjs
{"config":{"titulo":"A report that writes itself","etiqueta":"quarto render","idea":"Quarto reads the header, opens an empty R session and goes through the document from top to bottom. Each code block runs in that session; its options decide what goes into the report. The text goes through as it is, with the inline code already turned into its value."},"archivo":"datos/informes/25-quarto-reports-1.json"}
```

Step by step, this is how the report is built:

- **The header** gives the title, the language (`lang: en`; in the Spanish edition it is `lang: es`, and the report says “Figura” instead of “Figure”), the format (`html`) and a **parameter**, `island`, which is `"Biscoe"`. In the code you read it as `params$island`.
- **The first block** loads the packages, reads the data and keeps the penguins of the island. It has `#| include: false`: it runs, and `penguins` and `island` appear in the session, but **nothing goes into** the report.
- **The heading and the paragraph** are Markdown. Before passing them on to the report, Quarto calculates the inline code: `` `{r} nrow(island)` `` becomes 168. There isn't a single number written by hand in the `.qmd`.
- **The `count()` block** has no options: the code and the table it writes go into the report.
- **The chart block** has four options. `echo: false` leaves the chart without the code; `label: fig-mass` and `fig-cap` give it a number and a caption, “Figure 1: Body mass by species”; and `warning: false` removes a warning from ggplot2, which complains about one penguin with no mass data. Without that option, the warning would appear in the report, above the chart.
- **The last paragraph** calculates the mean mass, 4716 grams, and refers to the chart with `@fig-mass`, which becomes “Figure 1” in the report.

At the end, pandoc turns it all into a web page, `report.html`. If a piece of data in the file is corrected tomorrow, all you have to do is run `quarto render report.qmd` again: the numbers, the table and the chart recalculate themselves.

### 2 · Each block, with its options

The `#|` options decide, block by block, what is run and what is seen. The four most used are:

| Option | It runs | The code goes in | What it writes goes in |
|---|---|---|---|
| none | yes | yes | yes |
| `#\| echo: false` | yes | no | yes |
| `#\| eval: false` | no | yes | no |
| `#\| include: false` | yes | no | no |

This report tries them all:

````qmd
---
title: "Block options"
lang: en
format: html
---

```{r}
grades <- c(6, 8, 4.5, 9)
mean(grades)
```

```{r}
#| echo: false
max(grades)
```

```{r}
#| eval: false
install.packages("quarto")
```

```{r}
#| include: false
passing <- sum(grades >= 5)
```

`{r} passing` out of `{r} length(grades)` students passed.
````

```{anywidget} ../widgets/informe.mjs
{"config":{"titulo":"What goes into the report","etiqueta":"#| options","idea":"The first block leaves code and result; the second, only the result; the third, only the code, because it isn't run; the fourth leaves nothing, but it creates passing, which the text uses afterward."},"archivo":"datos/informes/25-quarto-reports-2.json"}
```

- The first block, with no options, leaves its code and what it writes in the report: `[1] 6.875`.
- `echo: false` leaves only the result, `[1] 9`. It is the usual thing in a report for people who don't program: the results, without the code.
- `eval: false` does the opposite: the code goes into the report, but it **isn't run**. It is for showing code that is best not run when the report is generated, such as an installation.
- `include: false` is run and leaves nothing. But what it creates stays in the session: the final text uses `passing`, which is 3.

If almost all the blocks have the same option, you can write it just once in the header, for the whole document. With `execute:` and, below it, `echo: false`, no block shows its code, except the ones that say `#| echo: true`.

### 3 · A document starts from scratch

This report works in its author's console, but Quarto can't generate it:

````qmd
---
title: "The group's grades"
lang: en
format: html
---

The group's mean is `{r} mean(grades)`.

```{r}
grades <- c(6, 8, 4.5, 9)
```
````

```{anywidget} ../widgets/informe.mjs
{"config":{"titulo":"Quarto stops","etiqueta":"order","idea":"The paragraph uses grades before the block below creates it. In the author's console grades existed, because she had created it before; but Quarto starts with an empty session and goes through the document in order. When it gets to the paragraph, grades doesn't exist yet."},"archivo":"datos/informes/25-quarto-reports-3.json"}
```

The author had created `grades` in her console, so when she tried out the inline code, everything worked. But Quarto opens an **empty** session and goes through the document **in order**: when it gets to the paragraph, `grades` doesn't exist yet, because the block that creates it is further down. R gives the error “object 'grades' not found”, and Quarto stops without generating the report.

The fix is to put the block **before** the paragraph that uses it. And the lesson holds for any report: if it works in your console but not when you generate it, it is almost always because it uses something that isn't written in the document, or that is written further down. To check it beforehand, in RStudio you can restart R and run the blocks in order, from top to bottom, just as Quarto will.

### 4 · The same report for each island

The report from section 1 has a parameter, `island`. To generate it with another island you don't have to touch the `.qmd`: you change the value when you generate it. From the terminal:

```text
quarto render report.qmd -P island:Dream
```

And from R, with the quarto package:

```r
quarto::quarto_render("report.qmd", execute_params = list(island = "Dream"))
```

:::{dropdown} The document, once more
````qmd
---
title: "The penguins of an island"
lang: en
format: html
params:
  island: "Biscoe"
---

```{r}
#| include: false
library(dplyr)
library(ggplot2)
penguins <- read.csv("data/penguins.csv")
island <- filter(penguins, island == params$island)
```

## The island of `{r} params$island`

On the island of `{r} params$island`, `{r} nrow(island)` penguins were measured. These are their species:

```{r}
count(island, species)
```

```{r}
#| label: fig-mass
#| fig-cap: "Body mass by species"
#| echo: false
#| warning: false
ggplot(island, aes(species, body_mass_g)) +
  geom_boxplot()
```

The mean mass is `{r} round(mean(island$body_mass_g, na.rm = TRUE))` grams, and each species is distributed as in @fig-mass.
````
:::

```{anywidget} ../widgets/informe.mjs
{"config":{"titulo":"One document, three reports","etiqueta":"parameters","idea":"Change the island with the buttons: it is the same .qmd, generated with another value of params$island. The number of penguins, the table, the chart and the mean mass change by themselves.","parametros":{"island":["Biscoe","Dream","Torgersen"]}},"archivo":"datos/informes/25-quarto-reports-4.json"}
```

With Dream, the report says that there are 124 penguins, of two species, Adelie and Chinstrap, with a mean mass of 3713 grams. With Torgersen, 52 penguins, all Adelie, and 3706 grams. No number is written in the `.qmd`: they all come from the data.

With a loop, you generate all three at once, each in its own file:

```r
for (i in c("Biscoe", "Dream", "Torgersen")) {
  quarto::quarto_render("report.qmd", execute_params = list(island = i),
                        output_file = paste0("report-", i, ".html"))
}
```

It is the idea of functions (chapter 5), applied to documents: a report with parameters is a template that is filled in with each value.

::::{div}
:class: afondo
### 5 · Tables, formats, cache and projects

**Real tables.** In the report from section 1, `count()` writes the table as in the console, in a typewriter font. For a report, a formatted table is better: `knitr::kable()` turns a data frame into a Markdown table, which pandoc draws as a real table. With `label: tbl-…` and `tbl-cap`, it has a number and a caption, which Quarto puts above it:

````qmd
---
title: "Mass by species"
lang: en
format: html
---

```{r}
#| echo: false
#| label: tbl-mass
#| tbl-cap: "Mean mass by species"
penguins <- read.csv("data/penguins.csv")
mass <- aggregate(body_mass_g ~ species, data = penguins, FUN = mean)
knitr::kable(mass, digits = 0, col.names = c("Species", "Mean mass (g)"))
```

The gentoos are by far the heaviest (@tbl-mass).
````

```{anywidget} ../widgets/informe.mjs
{"config":{"titulo":"A table with a number and a caption","etiqueta":"in depth · kable","idea":"knitr::kable() writes the table in Markdown, and in the report it is a real table, with its caption above it: “Table 1: Mean mass by species”. The text refers to it with @tbl-mass."},"archivo":"datos/informes/25-quarto-reports-5.json"}
```

`digits = 0` rounds to whole grams: 3701, 3733 and 5076. For more elaborate tables, with colors, groups of rows or footnotes, there are the packages gt and flextable.

**Other formats.** The same `.qmd` works for other formats: just change `format:` in the header, or use `quarto render report.qmd --to docx`. Some useful ones:

- `html`, a web page, with the charts inside;
- `docx`, a Word document, for whoever has to edit it afterward;
- `typst`, a PDF made with Typst, a modern typesetting system that Quarto already includes, with nothing else to install;
- `pdf`, a PDF made with LaTeX (you have to install it; `quarto install tinytex` installs a light version);
- `revealjs`, a set of slides for the browser: each `##` heading starts a slide.

You can list several under `format:`, and `quarto render` generates them all.

**While you write.** `quarto preview report.qmd` opens the report in the browser and generates it again every time you save the file. And with `#| echo: fenced`, a block is shown with its fences and its options, just as it is written: that is what you want for showing Quarto to others.

**Not repeating what takes a long time.** If a block takes a long time (a model, a simulation with thousands of repetitions), `#| cache: true` makes knitr store its result and not run it again as long as the code of the block doesn't change. You have to use it carefully: if the data in the file changes but the code doesn't, the cache knows nothing about it, and the report shows old results.

**Many documents together.** A Quarto **project**, with a file `_quarto.yml`, brings together several documents: a website, a blog or a whole book, with its table of contents and its cross-references. The articles of many scientific journals, and many books about R, are written this way. This very book is made with a cousin of Quarto, MyST, which works with the same idea: text, code and results in a single document.

**Where it comes from.** Before Quarto, people in R used R Markdown, with `.Rmd` files and the same knitr underneath. Quarto, published by Posit in 2022, is its successor: it works just the same with R, with Python and with Julia, and it doesn't need R for documents that don't use it. Old `.Rmd` files still work, and Quarto can render them too.
::::

:::{admonition} The same idea in three languages
:class: seealso
A single `.qmd` can have blocks of R, of Python or of Julia. What changes is who runs the code:

````text
```{r}
island <- subset(penguins, island == "Biscoe")
```
On Biscoe there are `{r} nrow(island)` penguins.
````

````text
```{python}
island = penguins[penguins["island"] == "Biscoe"]
```
On Biscoe there are `{python} len(island)` penguins.
````

````text
```{julia}
island = filter(:island => ==("Biscoe"), penguins)
```
On Biscoe there are `{julia} nrow(island)` penguins.
````

With R, Quarto uses **knitr**; with Python, a **Jupyter** kernel, the same as `.ipynb` notebooks; with Julia, Jupyter too, or Julia's own engine if the header says `engine: julia`. Inline code is written the same way in all three, with the name of the language in braces. And in all three cases, the document starts with a new session and moves on in order. The Julia example uses the DataFrames package.
:::

## Connections

- A report with parameters is a **function** (chapter 5) for documents: the same `.qmd` with another value of `params` gives another report.
- The data is the **penguins** from part III, and the report uses what you learned there: reading with `read.csv()` (chapter 12), filtering and counting with dplyr (chapter 13) and drawing with ggplot2 (chapter 15).
- “A document starts from scratch” is the idea of **environments** (chapter 19): Quarto runs the document in a new environment, which doesn't see the one in your console.
- A report that is generated again with the new data is a **test** that the analysis still works, like the ones in chapter 24: if something breaks, Quarto stops and says where.
- In chapter 26, the functions and the data of an analysis are packaged, and a **package** can carry its own Quarto documents, vignettes, which explain how to use it.

## What is still missing

We can now write functions that let us know when something goes wrong, test them and present the results in a report that writes itself. But the functions still live inside each project: if we write `final_grade()` for one report and want to use it in another, we copy it and paste it. And if one day we fix it, we have to remember to fix all the copies. With reports we got rid of copying numbers; how do we get rid of copying functions? How do you put functions, their tests and their documentation together in something that can be installed with one command, like dplyr or ggplot2, and that anyone can use? Those are [**packages**](26-packages.md), the next chapter.

## Exercises

1. **What goes in?** A block has `#| echo: false` and, inside, `summary(c(4, 6, 8))`. What appears in the report? And if the option were `#| eval: false`?

2. **Inline code.** Write a sentence for the report from section 1 that says how long the longest flipper on the island is, without writing the number by hand. What value do you get with Biscoe?

3. **It works in my console.** A classmate has a report that begins with `library(ggplot2)` and then draws with `ggplot(my_data, ...)`. It works in their console; when the report is generated, Quarto stops with “object 'my_data' not found”. What happened, and how do you fix it?

4. **Another island.** Write the terminal command that generates the report from section 1 for Torgersen. What number of penguins will the first paragraph give? And which species will be in the table?

5. **No code in sight.** The report is for the school's management team, who don't program. What would you write in the header so that no block shows its code, without touching the blocks one by one?

6. **The report that doesn't warn.** In the chart block from section 1, we remove `#| warning: false`. What changes in the report for Biscoe? And in the one for Dream? Hint: the warning is about penguins with no mass data; see how many there are on each island with `tapply(penguins$body_mass_g, penguins$island, function(x) sum(is.na(x)))`.

:::{div}
:class: afondo
7. **The table, by hand.** Which three numbers does the table in section 5 show? And what would change with `digits = 1`?

8. **A misleading cache.** The block that reads the file and calculates the table in section 5 has `#| cache: true`. Someone corrects the mass of a penguin in the CSV file and generates the report again, without touching the `.qmd`. What mean mass will the table show? How do you avoid it?
:::

## Answers

1. With `echo: false`, only what `summary()` writes, the summary of the three numbers: minimum 4, median 6, mean 6, maximum 8, with their quartiles. With `eval: false`, only the code, `summary(c(4, 6, 8))`, with no result, because it isn't run.
2. For example: “The longest flipper measures `` `{r} max(island$flipper_length_mm, na.rm = TRUE)` `` mm.” With Biscoe you get 231. You need `na.rm = TRUE` because one penguin doesn't have that piece of data.
3. Your classmate created `my_data` in the console, but the report doesn't create it in any block. Quarto starts with an empty session and doesn't see the console. The fix is to write in a block, before the chart, how you get `my_data`: for example, `my_data <- read.csv("data/penguins.csv")`.
4. `quarto render report.qmd -P island:Torgersen`. It will say that 52 penguins were measured, and the table will have a single row: Adelie, 52.
5. In the header:

   ```yaml
   execute:
     echo: false
   ```

   All the blocks show their results and none of them their code, except the ones that say `#| echo: true`.
6. In the report for Biscoe, ggplot2's warning that it has removed a row with no data appears above the chart: on Biscoe there is one penguin with no mass data. In the one for Dream nothing changes, because every penguin there has its mass recorded. On Torgersen there is also one with no data, so the warning appears.

:::{div}
:class: afondo
7. Adelie 3701, Chinstrap 3733 and Gentoo 5076 grams. With `digits = 1`: 3700.7, 3733.1 and 5076.0.
8. The old one: knitr sees that the code of the block hasn't changed, doesn't run it and uses the stored result. To avoid it, you can delete the cache before generating the report, or not put `cache: true` in a block that reads data that may change. knitr also has the option `cache.extra`, which makes the cache depend on something else, such as the date the file was last modified.
:::
