---
title: "Strings: working with text"
subtitle: Measure, cut, join, search and replace
kernelspec:
  name: ir
  display_name: R
---

```{anywidget} ../widgets/rutas.mjs
{}
```

## Starting point

A sign-up form collects the names just as each student types them: one all in lowercase, another all in capitals, another with an accidental space in front. Before the class lists can be made, someone has to go over them one by one: remove the extra spaces, put a capital at the beginning and check that nobody has signed up twice.

## The question

To R, `"marta"`, `"MARTA "` and `"Marta"` are three different pieces of text, and `==` confirms it. How do you work inside a piece of text (measure it, cut it, join it, search in it and change it) so that all three versions end up the same?

## The idea

A piece of text in R is called a **string**, because it is a string of characters, and a vector of type `character` stores one string in each box. R's text functions are **vectorized**: just as `grades + 0.5` works with all the grades, `toupper(students)` puts all the names in capitals at once.

There are only a few basic tools:

- **measure**: `nchar()` counts the characters;
- **change case**: `toupper()` and `tolower()`;
- **clean up**: `trimws()` removes the spaces at the beginning and at the end;
- **cut**: `substr(x, start, stop)` takes out a piece, counting the characters from 1;
- **join**: `paste()` joins strings with a space in between, and `paste0()` with nothing in between;
- **search and replace**: `grepl()` says whether a string contains a pattern, and `sub()` and `gsub()` replace it with another one.

:::{important} A space is a character too
`"Marta "` has six characters: the sixth is a space. You can't see it when it is printed, but `==` takes it into account. Many errors when matching up data come from invisible spaces, and `trimws()` is the first cleanup step.
:::

## Building it

### 1 · Measuring, cutting and joining

```{code-cell} r
x <- "Marta García"
nchar(x)
toupper(x)
substr(x, 1, 5)
paste("Hello,", x)
paste0("student_", 1:3)
paste(c("a", "b", "c"), collapse = "-")
```

`nchar(x)` gives `12`: eleven letters and a space. `toupper(x)` gives `"MARTA GARCÍA"`, accent and all. `substr(x, 1, 5)` takes out characters 1 to 5: `"Marta"`.

`paste()` joins with a space: `"Hello, Marta García"`. `paste0()` joins with nothing in between and recycles like any vectorized operation: `paste0("student_", 1:3)` gives `"student_1" "student_2" "student_3"`. With `collapse`, `paste()` does the opposite: it joins all the boxes of a vector into a single string, `"a-b-c"`.

To write numbers inside a string in a particular format, use `sprintf()`: `sprintf("%s got a %.2f", "Marta", 7.166667)` gives `"Marta got a 7.17"`. `%s` is where a string goes, and `%.2f` is where a number with two decimal places goes.

### 2 · Cleaning up a list of names

This is the key program of the chapter. It goes through the names on the form and leaves each one clean: with no spaces around it, with the first letter in uppercase and the rest in lowercase.

:::{tip} Predict
How many different names will be left at the end? What happens to `" Pau"`?
:::

```{code-cell} r
entries <- c("marta", "MARTA ", " Pau", "sara")
clean <- character(length(entries))
for (i in seq_along(entries)) {
  x <- trimws(entries[i])
  clean[i] <- paste0(toupper(substr(x, 1, 1)), tolower(substr(x, 2, nchar(x))))
}
clean
unique(clean)
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Clean names","etiqueta":"strings","idea":"Look at the quotes around each name: that is where you can see the extra spaces. On each pass, x is the name without spaces; then its first letter in uppercase is joined to the rest in lowercase.","foco":"clean","puntero":"i","columnas":["i","entries[i]","x","clean[i]"],"fila_en":"fin_iteracion"},"archivo":"datos/trazas/10-strings-1.json"}
```

Three things happen on each pass. `trimws()` removes the spaces around the name: `"MARTA "` becomes `"MARTA"` and `" Pau"` becomes `"Pau"`. `substr(x, 1, 1)` is the first letter, which changes to uppercase, and `substr(x, 2, nchar(x))` is the rest, which changes to lowercase. `paste0()` joins them.

At the end, `clean` is `"Marta" "Marta" "Pau" "Sara"`, and `unique()` leaves **three** different names: the two Martas were the same person.

The loop helps you see the steps, but you don't need it: since the functions are vectorized, the same cleanup can be done with the whole vector, without a loop. `x <- trimws(entries)` and then `paste0(toupper(substr(x, 1, 1)), tolower(substr(x, 2, nchar(x))))` give the same result.

### 3 · Splitting a string

`strsplit(x, separator)` cuts each string wherever the separator appears. Since each string may give a different number of pieces, the result is a **list**, with a vector of pieces for each string:

```{code-cell} r
students <- c("García, Marta", "Puig, Pau")
parts <- strsplit(students, ", ")
last_names <- sapply(parts, function(p) p[1])
first_names <- sapply(parts, function(p) p[2])
```

```{anywidget} ../widgets/traza-r.mjs
{"config":{"titulo":"Last name, first name","etiqueta":"strsplit","idea":"strsplit() returns a list: one box per student, with their pieces inside. sapply() takes out of each box the piece it is asked for."},"archivo":"datos/trazas/10-strings-2.json"}
```

`parts` is a list with two elements, and each one is a vector with two pieces: `"García" "Marta"` and `"Puig" "Pau"`. `sapply()` applies a small function to each element of the list (chapter 7): the first one keeps piece 1 and the second keeps piece 2. That gives `last_names`, `"García" "Puig"`, and `first_names`, `"Marta" "Pau"`.

### 4 · Searching and replacing with patterns

`grepl(pattern, x)` says, for each string, whether it contains the pattern: it returns a logical vector, ready to be used as a filter. `sub()` replaces the first match of the pattern, and `gsub()` replaces all of them.

```{code-cell} r
students <- c("Marta", "Pau", "Sara", "Mireia")
grepl("^M", students)
students[grepl("a$", students)]
sub("a", "o", "banana")
gsub("a", "o", "banana")
gsub("[0-9]", "", "R2D2")
```

The pattern is a **regular expression**, a small language for describing text. A few pieces go a long way:

| Piece | Means | Example |
|---|---|---|
| `^` | the beginning of the text | `"^M"`: starts with M |
| `$` | the end of the text | `"a$"`: ends in a |
| `.` | any character | `"M.r"`: Mar, Mir, Mor… |
| `[ ]` | one of these characters | `"[0-9]"`: a digit |
| `+` | the previous thing, one or more times | `"[0-9]+"`: a whole number |

With them, `grepl("^M", students)` gives `TRUE FALSE FALSE TRUE`, because Marta and Mireia start with M, and `students[grepl("a$", students)]` gives the ones that end in “a”: `"Marta" "Sara" "Mireia"`. `sub("a", "o", "banana")` gives `"bonana"`, and `gsub()` gives `"bonono"`. `gsub("[0-9]", "", "R2D2")` deletes the digits: `"RD"`.

::::{div}
:class: afondo
### 5 · Regular expressions and characters

**The dot that isn't a dot.** In a regular expression, `.` means “any character”. That is why `gsub(".", "", "3.5")` doesn't remove the dot: it deletes everything and gives `""`. If you want to search for the text exactly as it is, without a regular expression, add `fixed = TRUE`: `gsub(".", "", "3.5", fixed = TRUE)` gives `"35"`.

**Classes and groups.** `\\d` is any digit and `\\w`, any letter, digit or underscore. They are written with two backslashes because, inside R's quotes, the backslash is special too. Parentheses form **groups**, and in the replacement `\\1` and `\\2` are what each group found:

```r
sub("(\\w+), (\\w+)", "\\2 \\1", "García, Marta")    # "Marta García": the groups trade places
gsub("\\d+", "#", "room 12, floor 3")                # "room #, floor #"
```

To take out what matches a pattern, instead of replacing it, use `regmatches()` with `gregexpr()`: with the pattern `"[0-9]+"`, `"room 12, floor 3"` gives `"12"` and `"3"`.

**Characters and bytes.** R stores text in UTF-8, the encoding almost everything uses today, and in UTF-8 a letter such as “ë” takes up two bytes. `nchar("Zoë")` counts characters and gives `3`; `nchar("Zoë", type = "bytes")` counts bytes and gives `4`. Since R works with characters, `toupper("café")` gives `"CAFÉ"`. If you ever see strange letters, such as `Ã©` instead of `é`, the file was read with the wrong encoding.

:::{tip} To find out more
In part III you will meet **stringr**, the tidyverse package for strings. All its functions start with `str_` (`str_detect()`, `str_replace_all()`, `str_split()`…) and always take the text as their first argument, which makes them easier to remember. On the inside they use the same regular expressions.
:::
::::

:::{admonition} The same idea in three languages
:class: seealso
| | R | Python | Julia |
|---|---|---|---|
| Join | `paste0(a, b)` | `a + b` | `a * b` |
| Uppercase | `toupper(x)` | `x.upper()` | `uppercase(x)` |
| Replace them all | `gsub("a", "o", x)` | `x.replace("a", "o")` | `replace(x, "a" => "o")` |
| Length | `nchar(x)` | `len(x)` | `length(x)` |

In Python and in Julia, a string is a single value, and to work with many you have to go through them. In R, the text functions work with whole vectors. A curiosity: Julia joins strings with `*`, because in mathematics addition is reserved for commutative operations, and joining strings isn't one.
:::

## Connections

- In part III, cleaning up text columns is the first thing you do with real data: names, zip codes, misspelled categories. **stringr** and regular expressions will be your everyday tools.
- `sprintf()` and `paste()` are the basis of automatic reports: sentences that write themselves with each student's numbers.
- Regular expressions aren't unique to R: the same pieces work in Python, in Julia, in text editors and on the command line.

## What is still missing

The form also had the sign-up date, stored as text, with the day first and then the month, as in Spain: `"10/1/2024"`, `"9/12/2023"`. Try comparing them: `"10/1/2024" < "9/12/2023"` gives `TRUE`, because it compares character by character, and the “1” comes before the “9”. With dates as text you can't sort, or subtract to find out how many days have gone by, or know what day of the week it was. You need a data type that understands the calendar: [**dates**](11-dates.md).

## Exercises

1. **What does it print?** First on paper and then in R.

   ```r
   nchar("Good night")
   toupper("r")
   ```

2. **Joining.** What do `paste("Hello", "Marta")`, `paste0("Hello", "Marta")` and `paste(c("x", "y", "z"), collapse = "")` give?

3. **Initials.** With `students <- c("Marta", "Pau", "Sara")`, write a line that gives their initials.

4. **They start with A.** With `x <- c("Ana", "Berta", "Alba")`, what does `grepl("^A", x)` give? Write the line that counts how many start with A.

5. **Codes without hyphens.** Write a line that turns `"AB-12-34"` into `"AB1234"`.

6. **A sentence with numbers.** With `sprintf()`, write the sentence `"Marta: 7.17"` from `"Marta"` and `7.166667`.

:::{div}
:class: afondo
7. **The dot.** What do `gsub(".", "", "3.5")` and `gsub(".", "", "3.5", fixed = TRUE)` give? Why are they different?

8. **The two dots on the e.** What do `nchar("Zoë")` and `nchar("Zoë", type = "bytes")` give?
:::

## Answers

1. `10`, because the space counts too. And `"R"`.
2. `"Hello Marta"`, `"HelloMarta"` and `"xyz"`.
3. `substr(students, 1, 1)`, which gives `"M" "P" "S"`. Since `substr()` is vectorized, no loop is needed.
4. `TRUE FALSE TRUE`. To count, `sum(grepl("^A", x))`, which gives `2`.
5. `gsub("-", "", "AB-12-34")`. With `sub()`, only the first hyphen would be removed.
6. `sprintf("%s: %.2f", "Marta", 7.166667)`, which gives `"Marta: 7.17"`.

:::{div}
:class: afondo
7. The first gives `""`: the dot is a regular expression that means “any character”, and it deletes everything. The second gives `"35"`: with `fixed = TRUE`, the dot is a dot.
8. `3` characters and `4` bytes: in UTF-8, the “ë” takes up two bytes.
:::
