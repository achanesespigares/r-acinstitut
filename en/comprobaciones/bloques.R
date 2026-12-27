# bloques.R · ejecuta todos los bloques de R de un capítulo, uno detrás de otro, y apunta de cada uno si da error y lo que escribe.
# Lo llama bloques.py:  Rscript bloques.R entrada.json salida.json   (la entrada es una lista de textos)
suppressMessages(library(jsonlite))
a <- commandArgs(trailingOnly = TRUE)
bloques <- unlist(fromJSON(a[1], simplifyVector = FALSE))
saltar <- "install\\.packages|quarto_render|quarto::|usethis::|devtools::|pkgdown|shinyApp\\(|runApp|View\\(|debugonce|renv::|testServer|eventReactive|rstudioapi|snapshot|readline|Sys\\.sleep"
env <- new.env(parent = globalenv())
invisible(grDevices::pdf(NULL))
out <- lapply(bloques, function(b) {
  if (grepl(saltar, b)) return(list(estado = "sin ejecutar", salida = "", error = ""))
  set.seed(1)
  ex <- tryCatch(parse(text = b), error = function(e) e)
  if (inherits(ex, "error")) return(list(estado = "no se lee", salida = "", error = conditionMessage(ex)))
  err <- character(0); avisos <- 0
  setTimeLimit(elapsed = 60, transient = TRUE)
  txt <- utils::capture.output(for (e in ex) {
    r <- tryCatch(withCallingHandlers({ v <- withVisible(eval(e, env)); if (v$visible) print(v$value); NULL },
                                      warning = function(w) { avisos <<- avisos + 1; invokeRestart("muffleWarning") },
                                      message = function(m) invokeRestart("muffleMessage")), error = function(e) e)
    if (inherits(r, "error")) err <- c(err, conditionMessage(r))
  })
  setTimeLimit()
  list(estado = if (length(err)) "error" else "bien", salida = paste(txt, collapse = "\n"), error = paste(err, collapse = " | "), avisos = avisos)
})
writeLines(as.character(toJSON(out, auto_unbox = TRUE)), a[2], useBytes = TRUE)
