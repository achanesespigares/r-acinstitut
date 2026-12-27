# consola.R · la consola final de cada visualizador, frente a lo que escribe R al ejecutar el mismo programa sin grabador.
# Desde la raíz del repositorio (los capítulos 24-4 y 24-5 en español salen distintos por la versión de testthat):
#     LC_ALL=es_ES.UTF-8 LANGUAGE=es Rscript en/comprobaciones/consola.R datos/trazas .
#     LC_ALL=en_US.UTF-8 LANGUAGE=en Rscript en/comprobaciones/consola.R en/datos/trazas en/_obra     (tras construye.py)
suppressMessages(library(jsonlite))
arg <- normalizePath(commandArgs(TRUE)); setwd(arg[2]); mal <- 0
lineas <- function(x) { x <- unlist(strsplit(paste(x, collapse = "\n"), "\n")); trimws(x[nzchar(trimws(x))], "right") }
trazas <- Sys.glob(file.path(arg[1], "*.json"))
for (f in trazas) {
  t <- fromJSON(f, simplifyVector = FALSE)
  programa <- tempfile(fileext = ".R")
  writeLines(c("options(keep.source = TRUE); set.seed(1); invisible(pdf(NULL))", t$codigo), programa, useBytes = TRUE)
  R <- function(err) lineas(suppressWarnings(system2("R", c("--vanilla", "--quiet", "--no-echo", "-f", programa), stdout = TRUE, stderr = err)))
  salida <- R(FALSE); todo <- R(TRUE)             # message() va a la consola en el visualizador y a stderr en R
  visor <- lineas(t$pasos[[length(t$pasos)]]$salida); u <- unique(c(salida, visor))
  falta <- setdiff(salida, visor); sobra <- setdiff(visor, todo)
  repite <- u[table(factor(visor, u)) > table(factor(todo, u))]
  if (length(c(falta, sobra, repite))) {
    mal <- mal + 1
    cat("✗", basename(f), "\n   falta:", head(falta, 4), "\n   sobra:", head(sobra, 4), "\n   repetido:", head(repite, 4), "\n")
  }
}
cat(length(trazas), "visualizadores;", mal, "distintos de R\n")
