---
title: "Dates: the calendar inside R"
subtitle: Days you can add, subtract and sort
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

The teacher's planner has the due dates for the term. Today is November 1, and the first thing he wants to know is how many days are left until each due date and which ones have already gone by. On a paper calendar he would count with his finger, box by box. And if a student asks what day of the week the last one falls on, he starts counting again.

## The question

At the end of the previous chapter, `"10/1/2024" < "9/12/2023"` gave `TRUE`: as text, a date is just a row of characters. How do you explain to R that a date is a day on the calendar, which can be added to, subtracted and sorted?

## The idea

R has a data type for days: the **`Date`** class. On the inside, a date is **a number**: the days that have gone by since January 1, 1970. January 10, 2024 is day 19732. That is why dates can be sorted, compared and subtracted like the numbers they are. When R shows them, it translates them into the form people understand, `"2024-01-10"`.

- **From text to date**: `as.Date()` reads text. If it isn't in the year-month-day format, you tell it how to read it with `format`.
- **From date to text**: `format()` writes it any way you like.
- **Calculating**: a date plus a number is another date, and one date minus another is a **time difference** (`difftime`), in days.

:::{important} Year-month-day
The format `2024-01-10` is the international standard ISO 8601, and it is the one R understands without help. It has one advantage: sorted as text, it is also in date order. `10/1/2024` is ambiguous: in Spain, as in most of the world, the day goes first, and in the United States it would be October 1. That is why you have to tell R the format: without it, R reads a different date, and without a warning.
:::

## Building it

### 1 · Creating and writing dates

```{code-cell} r
d <- as.Date("2024-01-10")
d
as.numeric(d)
as.Date("10/1/2024", format = "%d/%m/%Y")
format(d, "%d/%m/%Y")
format(d, "%Y")
weekdays(d)
```

`d` is shown as `"2024-01-10"`, but `as.numeric(d)` reveals the number it stores: `19732`. To read `"10/1/2024"`, the format `"%d/%m/%Y"` explains that the day comes first, then the month and finally the year with four digits. The result is the same date.

`format()` goes the opposite way: `format(d, "%d/%m/%Y")` gives `"10/01/2024"`, and `format(d, "%Y")` gives the year, `"2024"`. The most used pieces are:

| Piece | Means | For January 10, 2024 |
|---|---|---|
| `%d` | the day, with two digits | `10` |
| `%m` | the month, with two digits | `01` |
| `%Y` | the year, with four digits | `2024` |
| `%y` | the year, with two digits | `24` |
| `%B` | the name of the month | `January` |
| `%A` | the name of the day of the week | `Wednesday` |

`weekdays(d)` gives the day of the week: `"Wednesday"`. The names of the days and the months come out in the language of your R installation. In the lab, which uses the browser's R, they come out in English.

### 2 · Counting the days left

This is the key program of the chapter. It calculates how many days are left until each due date, counting from today.

:::{tip} Predict
Today is November 1. What sign will the result have for the due date of October 15? What number does R store, on the inside, for November 1, 2024?
:::

```{code-cell} r
due <- as.Date(c("2024-10-15", "2024-11-04", "2024-12-20"))
today <- as.Date("2024-11-01")
left <- integer(length(due))
for (i in seq_along(due)) {
  left[i] <- as.integer(due[i] - today)
}
left
due[left >= 0]
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"How many days are left?","etiqueta":"dates · on the inside","idea":"Above each date, in small type, is the number R stores: the days since January 1, 1970. Subtracting two dates is subtracting those two numbers.","foco":"left","puntero":"i","columnas":["i","due[i]","left[i]"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/11-dates-1.json"}
```

Above each date you can see its number. `today` is day 20028, and the first due date, 20011. That is why `due[1] - today` gives `-17`: that date was 17 days ago. For the other two there are `3` and `49` days left. `as.integer()` turns the time difference into a normal number.

The filter on the last line is the one from chapter 3: `due[left >= 0]` keeps the dates that haven't gone by yet, `"2024-11-04" "2024-12-20"`. Without a loop, `as.integer(due - today)` does the subtraction with all three dates at once.

### 3 · Sorting and measuring

Now we can fix the problem from the previous chapter. With the dates read as dates, sorting and measuring work as you would expect:

```{code-cell} r
text_dates <- c("10/1/2024", "9/12/2023", "25/3/2024")
dates <- as.Date(text_dates, format = "%d/%m/%Y")
sort(text_dates)
sort(dates)
diff(sort(dates))
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"From text to date","etiqueta":"as.Date","idea":"text_dates holds strings, and they are sorted like words. dates holds days: each box stores its number, and sorting them means sorting those numbers."},"archivo":"datos/trazas/11-dates-2.json"}
```

`sort(text_dates)` gives `"10/1/2024" "25/3/2024" "9/12/2023"`, in alphabetical order: December 9, 2023 ends up last. `sort(dates)` gives `"2023-12-09" "2024-01-10" "2024-03-25"`, the order of the calendar. `diff()` subtracts each date from the next one: between the first and the second there are 32 days, and between the second and the third, 75.

Other useful operations:

- `seq(d, by = "week", length.out = 4)` gives four dates in a row, one per week. `by = "day"`, `"month"` or `"year"` work too.
- `difftime(end, start, units = "weeks")` measures the difference in the unit you want: between January 10 and March 1, 2024 there are 7.285714 weeks.
- `range()`, `min()` and `max()` give the first and the last date, and comparisons (`dates > as.Date("2024-01-01")`) give logical vectors, as always.

::::{div}
:class: afondo
### 4 · What the calendar hides

**Leap years and uneven months.** R knows the calendar: `as.Date("2024-03-01") - 1` gives `"2024-02-29"`, and the same calculation in 2023 gives `"2023-02-28"`. But “one month later” isn't always clear. `seq(as.Date("2024-01-31"), by = "month", length.out = 3)` gives January 31, **March 2** and March 31: since February 31 doesn't exist, R moves on to the day you would reach by counting from February 1.

**Dates that don't exist.** `as.Date("2023-02-29")` gives an error, because that day didn't exist. With an explicit format, `as.Date("2023-02-29", format = "%Y-%m-%d")` gives `NA`, without an error. If you read many dates, count the `NA` values afterward: each one is a badly written date.

**The origin.** Day 0 is January 1, 1970, and before that the numbers are negative. It is the same reference almost every computer uses. `as.numeric(as.Date("1970-01-10"))` gives `9`.

**Dates with a time.** For the time of day, R has the class `POSIXct`, which stores the **seconds** since January 1, 1970 and needs to know the time zone:

```r
t1 <- as.POSIXct("2024-11-20 08:30:00", tz = "Europe/Madrid")
t1 + 3600                                  # one hour later: "2024-11-20 09:30:00 CET"
format(t1, tz = "UTC", usetz = TRUE)       # the same time in UTC: "2024-11-20 07:30:00 UTC"
```

Time zones and daylight saving time are the most famous source of errors when working with times. If you only need days, use `Date`.

**Age in years.** Dividing the days by 365.25 gives a good approximation: `floor(as.numeric(today - born) / 365.25)`. For the exact age you have to compare the month and the day of the birthday with today's.

:::{tip} To find out more
**lubridate** is the tidyverse package for dates. It reads dates without writing formats (`dmy("10/1/2024")` understands day-month-year) and adds real months, with `%m+%`, without the jumps of January 31.
:::
::::

:::{admonition} The same idea in three languages
:class: seealso
| | R | Python | Julia |
|---|---|---|---|
| Create | `as.Date("2024-01-10")` | `date(2024, 1, 10)` | `Date(2024, 1, 10)` |
| Read a text | `as.Date(x, format = "%d/%m/%Y")` | `datetime.strptime(x, "%d/%m/%Y")` | `Date(x, dateformat"d/m/y")` |
| Difference | `d2 - d1` (a `difftime`) | `d2 - d1` (a `timedelta`) | `d2 - d1` (a `Day`) |

R and Julia store a date as a number of days from a reference day; Python stores the year, the month and the day. Python has it in the `datetime` module and Julia in `Dates`, both built in. R's format pieces (`%d`, `%m`, `%Y`) are the same as Python's, which come from the C language.
:::

## Connections

- Data with dates forms **time series**: the sales of each day, the temperature of each hour. Grouping by month is `cut(dates, "month")` or `format(dates, "%Y-%m")`, and by week, `cut(dates, "week")`; then you summarize by group as in chapter 9.
- **ggplot2** understands dates and labels the horizontal axis with months or years.
- **lubridate** makes everything in this chapter easy.

## What is still missing

This chapter closes part II: you can now store and handle numbers, text, categories, dates, lists, matrices and tables. But we have typed all the data by hand, inside the program. Real data comes in files: a CSV downloaded from a public website, an Excel sheet from the school office, thousands of rows that nobody is going to type in. That is where part III begins: [**reading data**](12-reading-data.md).

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   d <- as.Date("2024-03-01")
   d - 1
   ```

2. **Christmas.** Write a line that reads `"25/12/2024"` as a date.

3. **The end of the school year.** How many days are there from November 20, 2024 to June 20, 2025?

4. **The Mondays of the term.** Write a line that gives the first four dates of a series that starts on Monday, September 16, 2024 and moves forward week by week.

5. **Sorting text.** With `x <- c("3/2/2024", "1/12/2023")`, day first, write a line that gives the two dates in order.

6. **The age.** With `born <- as.Date("2009-05-10")` and `today <- as.Date("2024-11-20")`, calculate the age in years with the approximation of 365.25 days.

:::{div}
:class: afondo
7. **The origin.** What do `as.numeric(as.Date("1970-01-10"))` and `as.Date(0)` give?

8. **One month later.** Which dates does `seq(as.Date("2024-01-31"), by = "month", length.out = 3)` give? Why isn't the second one in February?
:::

## Answers

1. `"2024-02-29"`: 2024 is a leap year.
2. `as.Date("25/12/2024", format = "%d/%m/%Y")`, which gives `"2024-12-25"`.
3. `as.Date("2025-06-20") - as.Date("2024-11-20")` gives `Time difference of 212 days`.
4. `seq(as.Date("2024-09-16"), by = "week", length.out = 4)`, which gives September 16, 23 and 30, and October 7.
5. `sort(as.Date(x, format = "%d/%m/%Y"))`, which gives `"2023-12-01" "2024-02-03"`.
6. `floor(as.numeric(today - born) / 365.25)`, which gives `15`.

:::{div}
:class: afondo
7. `9`, because January 10 is nine days after day 0. And `"1970-01-01"`, day 0.
8. `"2024-01-31" "2024-03-02" "2024-03-31"`. February 31 doesn't exist, so R counts 31 days from February 1 and gets to March 2.
:::
