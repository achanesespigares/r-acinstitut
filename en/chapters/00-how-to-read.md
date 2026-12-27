---
title: How to read this book
---

Every chapter follows the same path, that of the genetic-constructive method:

1. An everyday **starting point**.
2. The **question** that makes it general.
3. The smallest **idea** that holds it up.
4. **Building it** with code.
5. The **connections** with other topics.
6. **What is still missing**: something the chapter leaves open, which leads to the next one.

## The two routes

Whatever isn't essential goes in sections marked **In depth**, with a black label and a line down the left side. If you follow the core route, you can hide them with the switch at the beginning of each chapter. That way, what you read never skips a step.

```{anywidget} ../widgets/rutas.mjs
{}
```

:::{div}
:class: afondo
This is an “In depth” section. If you choose the core route, it disappears from the page.
:::

## The viewers

Below the key programs there is a viewer. This is how you use it:

- **Step ▶** runs the next line; **◀** goes back; **Play** moves on by itself.
- The line marked with **▶** is the one that has just run.
- In **Memory**, each variable appears as a row of boxes numbered **from 1**, because in R everything is a vector. A single number is a vector of length 1. The boxes that have just changed are highlighted in burgundy.
- When the program evaluates a condition, you see it in three stages: the expression, the expression with the values it has at that moment, and the result (`TRUE` or `FALSE`).
- If R gives a **warning**, it appears in an amber box: the calculation is done, but something doesn't add up.
- The **trace table** fills in by itself, one row per pass of the loop.

## The lab

In the [lab](lab.md) you can write your own R program and watch it in the same viewer. R runs inside the browser, with nothing to install.

## The same idea in three languages

Some chapters have a box with the same problem solved in R, in Python and in Julia. It lets you see what is particular to R and what all languages share.
