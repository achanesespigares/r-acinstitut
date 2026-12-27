---
title: The R lab
subtitle: Write your program and watch it think
---

Write any R program here and press **Run step by step**. R runs inside your browser, with nothing to install, and the program appears in the same viewer as the rest of the book: the line that is running, the vectors with their boxes, the conditions with their values, the console and the warnings.

```{anywidget} ../widgets/traza-r.mjs
{"config":{"tipo":"laboratorio","titulo":"The R lab"}}
```

## How it works

- **The first time**, the browser downloads R (webR, the version of R for browsers), and that takes a few seconds. After that, it stays in the cache.
- **Your code is saved** in this browser: if you close the page and come back, it is still there.
- If the program goes through a vector with `for (i in seq_along(v))`, the lab draws `v` large with the pointer `i`, and the trace table shows `i` and `v[i]` on each pass.
- A program that never ends is stopped after 2000 steps or 15 seconds.
- If you write functions, the viewer goes into them: each call opens its own frame with its arguments and its variables, and when it finishes you see what it returns and which line the program goes back to. This also works with functions that call themselves.
- R writes its messages in the language of its installation, and in the browser that is usually English. When there is an error, the lab adds a hint in plain words.
