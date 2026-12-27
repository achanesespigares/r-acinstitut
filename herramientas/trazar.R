# trazar.R · genera las trazas de los visualizadores de un capítulo del libro de R
#
# Uso (desde la raíz del libro, con el locale español para que los avisos de R salgan en español):
#   LANG=es_ES.UTF-8 LC_ALL=es_ES.UTF-8 Rscript herramientas/trazar.R capitulos/*.md
#
# Busca cada directiva {anywidget} que carga traza-r.mjs, toma la celda {code-cell} r que la precede,
# ejecuta ese código paso a paso y escribe la traza en el cuerpo JSON de la directiva. La parte
# "config" la escribes tú y se conserva tal cual. Si cambias el código, vuelve a ejecutar el script.
#
# Cómo se ejecuta paso a paso: el programa se reescribe antes de ejecutarlo. Detrás de cada línea se
# añade una llamada que fotografía las variables y la pantalla; en cada vuelta de un for se fotografía
# la cabecera, y cada condición de un if o un while se fotografía con su resultado. Las funciones del
# alumno también se recorren paso a paso: cada llamada abre su marco (sus argumentos y sus variables
# locales), y al salir se anota lo que devuelve y la línea a la que vuelve el programa.
#
# Claves de "config":
#   titulo, etiqueta, idea   textos del visualizador
#   foco                     (opcional) vector que se dibuja grande, con su puntero
#   puntero                  (opcional) variable que señala la casilla del foco (i, k…)
#   columnas                 expresiones de la tabla de traza, p. ej. ["i", "x[i]", "total"]
#   fila_en                  "cada_linea" o "fin_iteracion"
#   ocultar                  (opcional) variables que no se dibujan
suppressMessages(library(jsonlite))

LIMITE <- 2000
# Dónde se guardan las imágenes de los gráficos. En el libro, como archivos PNG (las líneas de la traza
# quedan cortas y MyST las procesa rápido); en el laboratorio (NULL), dentro de la traza.
CARPETA_GRAFICOS <- NULL
SIN_VALOR <- structure(list(), class = "sin_valor")   # marca de «la función no ha terminado bien»

# ── Cómo se describe un valor ────────────────────────────────────────────
un_valor <- function(e) {
  if (is.na(e)) return("NA")
  if (inherits(e, c("Date", "POSIXt"))) return(format(e))
  if (inherits(e, "difftime")) return(format(as.numeric(e), digits = 7))
  if (is.character(e)) return(encodeString(e, quote = '"'))   # como lo escribe R, con las comillas de dentro escapadas
  if (is.logical(e)) return(if (e) "TRUE" else "FALSE")
  format(e, digits = 7)
}

# Clases de paquetes que se describen a su manera (o impresas); cualquier otra clase es «propia» del programa
CLASES_CONOCIDAS <- c("data.frame", "factor", "Date", "POSIXt", "difftime", "lm", "glm", "htest", "ggplot", "table",
                      "formula", "noquote", "numeric_version", "summaryDefault")

# Objetos de referencia (R6): cada uno recibe un número la primera vez que se ve, para que se note
# cuándo dos nombres apuntan al mismo objeto. traza() vacía la lista al empezar.
REFERENCIAS <- new.env(); REFERENCIAS$vistos <- list()
num_referencia <- function(x) {
  for (k in seq_along(REFERENCIAS$vistos)) if (identical(REFERENCIAS$vistos[[k]], x)) return(k)
  REFERENCIAS$vistos[[length(REFERENCIAS$vistos) + 1]] <- x
  length(REFERENCIAS$vistos)
}

# Una expresión como árbol: una llamada es su función y sus argumentos; un símbolo, un nombre; lo demás, constantes
arbol <- function(e, prof = 0) {
  if (prof > 8) return(list(k = "c", x = "…"))
  if (is.call(e)) {
    hijos <- as.list(e)[-1]
    nh <- names(hijos)
    return(list(k = "f", x = paste(deparse(e[[1]], width.cutoff = 60L), collapse = ""),
                h = lapply(seq_along(hijos), function(i) {
                  a <- if (identical(hijos[[i]], quote(expr = ))) list(k = "c", x = "") else arbol(hijos[[i]], prof + 1)
                  if (!is.null(nh) && nzchar(nh[i])) a$n <- nh[i]
                  a
                })))
  }
  if (is.symbol(e)) return(list(k = "s", x = as.character(e)))
  list(k = "c", x = paste(deparse(e), collapse = ""))
}

describe <- function(x, prof = 0) {
  if (is.function(x)) return(list(t = "function", r = firma(x)))
  if (inherits(x, "formula")) return(list(t = "formula", r = paste(deparse(unclass(x)[1:length(x)], width.cutoff = 60L), collapse = "")))
  if (is.language(x) && !inherits(x, "formula"))   # código guardado: una llamada (call) o un símbolo (name)
    return(list(t = class(x)[1], r = paste(deparse(x, width.cutoff = 60L), collapse = "\n"), arbol = arbol(x)))
  if (inherits(x, "R6ClassGenerator"))       # el molde de una clase R6: su nombre, sus campos y sus métodos
    return(list(t = "R6ClassGenerator", r = paste0("clase ", x$classname,
      "\ncampos: ", paste(names(x$public_fields), collapse = ", "),
      "\nmétodos: ", paste(paste0(names(x$public_methods), "()"), collapse = ", "))))
  if (inherits(x, "R6")) {                   # un objeto R6: sus campos (no sus métodos) y su número de objeto
    campos <- Filter(function(n) !is.function(get(n, envir = x)) && !startsWith(n, "."), sort(ls(x)))
    el <- lapply(campos, function(n) list(nombre = n, v = describe(get(n, envir = x), prof + 1)))
    return(list(t = "R6", el = el, clase = as.list(setdiff(class(x), "R6")), ref = num_referencia(x)))
  }
  if (inherits(x, "ggplot")) return(list(t = "ggplot"))   # un gráfico: se dibuja aparte, como imagen
  if (is.data.frame(x) && ncol(x) <= 15) {
    # un data frame: sus columnas, cada una descrita como el vector (o factor) que es, y los nombres de las
    # filas. Si es grande, solo las primeras filas (nf sigue siendo el total).
    nf <- nrow(x); m <- if (nf > 12) 8 else nf
    h <- x[seq_len(m), , drop = FALSE]
    cols <- lapply(names(x), function(n) list(nombre = n, v = describe(h[[n]], prof + 1)))
    out <- list(t = "data.frame", nf = nf, cols = cols, filas = as.list(rownames(x)[seq_len(m)]))
    if (inherits(x, "tbl_df")) out$tibble <- TRUE
    g <- attr(x, "groups")                    # una tabla agrupada (group_by): por qué columnas y cuántos grupos
    if (inherits(x, "grouped_df") && is.data.frame(g)) { out$grupos <- as.list(setdiff(names(g), ".rows")); out$ngrupos <- nrow(g) }
    return(out)
  }
  propia <- !is.null(attr(x, "class", exact = TRUE)) && !inherits(x, CLASES_CONOCIDAS)   # una clase S3 del programa
  if (is.list(x) && !is.data.frame(x) && (is.null(attr(x, "class", exact = TRUE)) || propia) && prof < 4 && length(x) <= 30) {
    # una lista: cada elemento con su nombre (o su posición) y su valor, que puede ser otra lista
    nom <- names(x)
    el <- lapply(seq_along(x), function(i) {
      e <- list(v = describe(x[[i]], prof + 1))
      if (!is.null(nom) && !is.na(nom[i]) && nzchar(nom[i])) e$nombre <- nom[i]
      e
    })
    out <- list(t = "list", el = el)
    if (propia) out$clase <- as.list(class(x))
    return(out)
  }
  if (inherits(x, "Date")) {                 # una fecha: el día, y por dentro los días desde el 1-1-1970
    num <- as.numeric(x)
    return(list(t = "Date", v = as.list(ifelse(is.na(x), "NA", format(x))), k = as.list(ifelse(is.na(num), "NA", format(num, scientific = FALSE, trim = TRUE)))))
  }
  if (inherits(x, "difftime"))               # una diferencia de tiempos, con su unidad
    return(list(t = "difftime", v = as.list(vapply(unclass(x), un_valor, "", USE.NAMES = FALSE)), u = units(x)))
  if (is.factor(x)) {                       # un factor: las etiquetas, los códigos enteros y los niveles
    etq <- as.character(x); cod <- as.integer(x)
    out <- list(t = "factor", v = as.list(ifelse(is.na(etq), "NA", etq)), k = as.list(ifelse(is.na(cod), "NA", as.character(cod))),
                niveles = as.list(levels(x)))
    if (is.ordered(x)) out$ord <- TRUE
    return(out)
  }
  if (is.atomic(x) && is.null(dim(x))) {
    # un vector largo (más de 30 elementos): solo los 20 primeros, y nv con la longitud total
    n <- length(x); xs <- if (n > 30) unclass(x)[seq_len(20)] else unclass(x)
    out <- list(t = if (propia) typeof(x) else class(x)[1], v = as.list(vapply(xs, un_valor, "", USE.NAMES = FALSE)))
    if (propia) out$clase <- as.list(class(x))
    if (!is.null(names(x))) out$n <- as.list(names(xs))
    if (n > 30) out$nv <- n
    return(out)
  }
  if (is.array(x) && length(dim(x)) %in% 2:3 && is.atomic(x) && length(x) <= 400) {
    # una matriz o un array de 3 dimensiones: los valores (por columnas, como los guarda R), las
    # dimensiones, el tipo de los elementos y los nombres de filas y columnas, si los tiene
    out <- list(t = if (length(dim(x)) == 2) "matrix" else "array", tipo = typeof(x), d = as.list(dim(x)),
                v = as.list(vapply(as.vector(x), un_valor, "", USE.NAMES = FALSE)))
    dn <- dimnames(x)
    if (!is.null(dn)) out$dn <- lapply(dn, function(n) if (is.null(n)) list() else as.list(n))
    return(out)
  }
  list(t = class(x)[1], r = paste(utils::capture.output(print(x)), collapse = "\n"))
}

# La firma de una función: function(x, ...). Las primitivas (max, round) no tienen formals; args() sí
firma <- function(f) paste0("function(", paste(names(formals(if (is.primitive(f)) args(f) else f)), collapse = ", "), ")")

corto <- function(x) {                       # para la tabla de traza
  if (is.null(x)) return("NULL")
  if (inherits(x, "formula")) return(paste(deparse(unclass(x)[1:length(x)]), collapse = ""))
  if (is.function(x)) return(firma(x))
  if (is.data.frame(x)) return(paste0("una tabla de ", nrow(x), " filas"))
  if (!is.null(attr(x, "class", exact = TRUE)) && !inherits(x, CLASES_CONOCIDAS)) return(paste0("un objeto de clase ", class(x)[1]))
  # un vector largo, abreviado: sus tres primeros valores y cuántos tiene
  if (is.atomic(x) && is.null(dim(x)) && length(x) > 12)
    return(paste0(paste(vapply(x[1:3], un_valor, "", USE.NAMES = FALSE), collapse = " "), " … (", length(x), " valores)"))
  if (is.atomic(x) && is.null(dim(x)) && length(x) <= 12) {
    v <- vapply(x, un_valor, "", USE.NAMES = FALSE)
    return(if (length(v) == 1) v else paste(v, collapse = " "))
  }
  paste(utils::capture.output(print(x)), collapse = " ")
}

# ── La condición con sus valores: x[i] > 3  →  7 > 3 ─────────────────────
sustituye <- function(e, env) {
  valor_simple <- function(v) is.atomic(v) && is.null(dim(v)) && length(v) == 1
  rec <- function(e) {
    if (is.symbol(e)) {
      nom <- as.character(e)
      if (nzchar(nom) && exists(nom, envir = env, inherits = FALSE)) {
        # un argumento que no se ha dado, como el y de missing(y), se queda con su nombre
        v <- tryCatch({ v <- get(nom, envir = env); if (valor_simple(v)) str2lang(un_valor(v)) }, error = function(err) NULL)
        if (!is.null(v)) return(v)
      }
      return(e)
    }
    if (is.call(e)) {
      f <- as.character(e[[1]])[1]
      if (f %in% c("[", "[[", "length", "sum", "max", "min", "nchar")) {
        v <- tryCatch(eval(e, env), error = function(err) NULL)
        if (!is.null(v) && valor_simple(v)) return(str2lang(un_valor(v)))
      }
      for (j in seq_along(e)[-1]) if (!is.null(e[[j]])) e[[j]] <- rec(e[[j]])
    }
    e
  }
  paste(deparse(rec(e), width.cutoff = 500L), collapse = " ")
}

# ── Reescribir el programa ───────────────────────────────────────────────
# Una función del alumno: su cuerpo se reescribe igual que el programa, y al entrar y al salir se
# fotografía su espacio de memoria (el marco). La última línea, si es una expresión, se deja sin paso
# propio: su valor es lo que la función devuelve, y eso lo cuenta el paso de salida.
es_funcion <- function(x) is.call(x) && identical(x[[1]], as.name("function"))
instrumenta <- function(fn, nombre, linea) {
  b <- fn[[3]]
  if (!(is.call(b) && identical(b[[1]], as.name("{")))) b <- call("{", b)
  refs <- attr(b, "srcref")
  partes <- list(as.name("{"), call(".entra", nombre, linea), quote(on.exit(.sale())))
  n <- length(b)
  for (j in seq_along(b)[-1]) {
    l <- if (!is.null(refs) && length(refs) >= j) refs[[j]][1] else linea
    x <- b[[j]]
    control <- is.call(x) && as.character(x[[1]])[1] %in% c("for", "while", "if", "repeat", "<-", "=", "<<-", "{", "return", "print", "cat", "message")
    partes[[length(partes) + 1]] <- if (j == n && !control) call("{", call(".va", l), anonimas(x, l)) else reescribe(x, l, 1)
  }
  fn[[3]] <- as.call(partes)
  fn
}

# ¿Es un gráfico de ggplot2 hecho con capas (ggplot(...) + geom_...() + ...)?
es_gg <- function(x) {
  while (is.call(x) && identical(x[[1]], as.name("+"))) x <- x[[2]]
  is.call(x) && as.character(x[[1]])[1] %in% c("ggplot", "::")  && (as.character(x[[1]])[1] == "ggplot" || identical(x[[1]][[3]], as.name("ggplot")))
}
lado_derecho <- function(e) if (is.call(e) && as.character(e[[1]])[1] %in% c("<-", "=") && length(e) == 3) e[[3]] else e
# Cuántas tuberías |> tiene el texto de una sentencia (sin contar las que haya dentro de comillas)
cuenta_tuberias <- function(txt) {
  t2 <- gsub('"[^"]*"|\'[^\']*\'', "", txt)
  if (grepl("(=|\\()\\s*_\\s*[,)]", t2)) return(-1)      # con el comodín _ no se desenrolla
  lengths(regmatches(t2, gregexpr("\\|>", t2)))
}
GRAFICOS_BASE <- c("plot", "hist", "barplot", "boxplot", "pie", "curve", "lines", "points", "abline", "text", "legend",
                   "title", "mtext", "axis", "grid", "polygon", "segments", "arrows", "rect", "matplot", "pairs",
                   "stripchart", "dotchart", "mosaicplot", "image", "contour")

reescribe <- function(e, linea, nivel, txt = NULL) {
  if (nivel == 0 && !is.null(txt)) {
    d <- lado_derecho(e)
    if (es_gg(d)) return(call("{", call(".va", linea), call(".grafico", call("quote", e), linea), call(".paso", linea)))
    np <- cuenta_tuberias(txt)
    tiene_magrittr <- is.call(d) && identical(d[[1]], as.name("%>%"))
    if (np > 0 || (np == 0 && tiene_magrittr))
      return(call("{", call(".va", linea), call(".tuberia", call("quote", e), linea, np), call(".paso", linea)))
  }
  if (is.call(e)) {
    f <- as.character(e[[1]])[1]
    if (f %in% c("<-", "=") && length(e) == 3 && is.symbol(e[[2]]) && es_funcion(e[[3]]))
      e[[3]] <- instrumenta(e[[3]], as.character(e[[2]]), linea)
    # una función anónima pasada como argumento (sapply(v, \(x) ...), map(), Filter(), Reduce()...):
    # también se instrumenta, y cada llamada abre su marco, «anónima(x = ...)»
    else if (!f %in% c("for", "while", "if", "function", "{")) e <- anonimas(e, linea)
    # on.exit() del alumno: se suma al del trazador (que cierra el marco) y va delante, para no borrarlo
    if (f == "on.exit") { e$add <- TRUE; if (is.null(e$after)) e$after <- FALSE }
    if (f == "for") {
      e[[4]] <- call("{", call(".cabecera", linea), cuerpo(e[[4]], linea, nivel + 1), call(".fin_vuelta", linea))
      return(call("{", call(".va", linea), e, call(".fin_bucle", linea)))
    }
    if (f == "while") {
      e[[2]] <- call(".cond", linea, e[[2]], deparse1(e[[2]]))
      e[[3]] <- call("{", cuerpo(e[[3]], linea, nivel + 1), call(".fin_vuelta", linea))
      return(call("{", call(".va", linea), e, call(".fin_bucle", linea)))
    }
    if (f == "if") {
      e[[2]] <- call(".cond", linea, e[[2]], deparse1(e[[2]]))
      e[[3]] <- cuerpo(e[[3]], linea, nivel + 1)
      if (length(e) == 4) {
        otro <- e[[4]]
        if (is.call(otro) && identical(otro[[1]], as.name("if"))) {
          # else if: su línea es la de la llave que abre su bloque (} else if (...) {)
          r <- attr(otro[[3]], "srcref")
          l2 <- if (!is.null(r)) r[[1]][1] else linea
          e[[4]] <- reescribe(otro, l2, nivel + 1)
        } else e[[4]] <- cuerpo(otro, linea, nivel + 1)
      }
      # en el programa principal, R enseña el valor de la rama: if (nota >= 5) "aprobado"
      return(call("{", call(".va", linea), if (nivel == 0) call(".valor_si", e) else e))
    }
    if (f == "{") return(cuerpo(e, linea, nivel))
    if (f %in% c("break", "next")) return(call("{", call(".va", linea), call(".paso", linea), e))   # se fotografía antes de saltar
  }
  if (nivel == 0) return(call("{", call(".va", linea), call(".muestra", e), call(".paso", linea)))
  # dentro de un bloque, la sentencia conserva su valor (lo necesita la última línea de una función) y si R
  # lo enseñaría: una función que acaba en print(), cat() o invisible() no se vuelve a escribir en la consola.
  # Va con .Internal() y una promesa porque withVisible(e) añadiría una llamada, y los errores que salen
  # directamente de la sentencia dirían «Error in withVisible(...)»
  call("{", call(".va", linea), call("delayedAssign", ".sentencia", e), quote(.valor <- .Internal(withVisible(.sentencia))),
       call(".paso", linea), quote(.devuelve(.valor)))
}

anonimas <- function(e, linea) {
  if (!is.call(e) || es_funcion(e)) return(e)
  if (identical(e[[1]], as.name("quote"))) return(e)   # el código citado no se toca
  e <- vigila(e)
  for (j in seq_along(e)[-1]) {
    if (is.null(e[[j]]) || identical(e[[j]], quote(expr = ))) next   # x[, 1]: argumento vacío
    nm <- names(e)[j]                        # list(suma = function() ...): la función se llama como su argumento
    e[[j]] <- if (es_funcion(e[[j]])) instrumenta(e[[j]], if (!is.null(nm) && nzchar(nm)) nm else "anónima", linea) else anonimas(e[[j]], linea)
  }
  e
}

# tryCatch(), try() y withCallingHandlers(): su expresión se ejecuta dentro de .vigila(), que pone un
# manejador propio, más interior que los del alumno. Así cada error o aviso se apunta en el momento en que
# salta (el paso «señal»), con las llamadas todavía abiertas, antes de que tryCatch() lo atrape. Si un
# error o un aviso sale directamente de la expresión, su llamada sería la de .vigila(): se cambia por la que
# habría puesto R sin trazador (repl), para que try() y print(e) escriban lo mismo que en una sesión normal.
vigila <- function(e) {
  f <- as.character(e[[1]])[1]
  if (!f %in% c("tryCatch", "withCallingHandlers", "try") || length(e) < 2) return(e)
  nm <- names(e); j <- if (!is.null(nm) && "expr" %in% nm) which(nm == "expr")[1] else
    which(if (is.null(nm)) rep(TRUE, length(e)) else !nzchar(nm))[-1][1]
  if (is.na(j) || is.null(e[[j]])) return(e)
  repl <- if (f == "tryCatch") quote(doTryCatch(return(expr), name, parentenv, handler)) else e
  repl_aviso <- if (f == "try") quote(doTryCatch(return(expr), name, parentenv, handler)) else repl
  e[[j]] <- call(".vigila", e[[j]], call("quote", repl), call("quote", repl_aviso))
  e
}

# El camino de vuelta: quita de una llamada las marcas del trazador. Un error que da R dentro de un if o de un
# while lleva en su llamada el código entero de la sentencia, y tiene que ser el del alumno.
limpia <- function(e) {
  if (!is.call(e)) return(e)
  es <- function(x, m) is.call(x) && is.symbol(x[[1]]) && as.character(x[[1]]) == m
  if (es(e, ".cond")) return(limpia(e[[3]]))
  if (es(e, ".vigila") || es(e, ".muestra") || es(e, ".valor_si")) return(limpia(e[[2]]))
  if (es(e, "{") && length(e) > 1) {
    if (es(e[[2]], ".va")) {                                      # { .va(l); sentencia; ... }
      if (es(e[[3]], "delayedAssign")) return(limpia(e[[3]][[3]]))
      return(if (es(e[[3]], ".paso")) e[[4]] else limpia(e[[3]]))  # .paso() delante: break o next
    }
    if (es(e[[2]], ".cabecera")) return(limpia(e[[3]]))           # el cuerpo de un for
    if (es(e[[length(e)]], ".fin_vuelta")) return(limpia(e[[2]])) # el de un while
    if (es(e[[2]], ".entra")) e <- e[-(2:3)]                      # el de una función
  }
  for (j in seq_along(e)) if (is.call(e[[j]])) e[[j]] <- limpia(e[[j]])
  e
}

cuerpo <- function(b, linea, nivel) {
  if (!(is.call(b) && identical(b[[1]], as.name("{")))) return(reescribe(b, linea, nivel))
  refs <- attr(b, "srcref")
  partes <- list(as.name("{"))
  for (j in seq_along(b)[-1]) {
    l <- if (!is.null(refs) && length(refs) >= j) refs[[j]][1] else linea
    partes[[length(partes) + 1]] <- reescribe(b[[j]], l, nivel)
  }
  as.call(partes)
}

# ── Ejecutar y fotografiar ───────────────────────────────────────────────
traza <- function(codigo, config) {
  pasos <- list(); filas <- list(); avisos <- character(0)
  REFERENCIAS$vistos <- list()
  set.seed(1)                                # lo que el programa sortee sin semilla propia sale igual en cada generación
  vueltas <- list(); actual <- NA_integer_
  ocultar <- unlist(config$ocultar)
  columnas <- unlist(config$columnas)
  por_linea <- identical(config$fila_en, "cada_linea")

  ayudas <- new.env(parent = globalenv())
  env <- new.env(parent = ayudas)
  pantalla <- textConnection("salida_txt", "w", local = TRUE)
  on.exit(close(pantalla))
  lee_pantalla <- function() paste(c(textConnectionValue(pantalla), ""), collapse = "\n")

  orden <- character(0)                      # las variables, en el orden en que aparecen
  pila <- list()                             # las llamadas en curso: un marco por llamada
  nmarcos <- 0
  aqui <- function() if (length(pila)) pila[[length(pila)]]$env else env
  # Los entornos de todas las llamadas que ha habido, para poder nombrar el entorno de una clausura
  entornos <- list()
  nombre_entorno <- function(e) {
    if (identical(e, env)) return("Programa principal")
    for (r in entornos) if (identical(e, r$env)) return(r$llamada)
    if (exists("self", envir = e, inherits = FALSE) && inherits(get("self", envir = e), "R6"))   # el método de un objeto R6
      return(paste0("objeto nº ", num_referencia(get("self", envir = e))))
    nm <- environmentName(e)
    if (nzchar(nm)) nm else "otro entorno"
  }
  # Las promesas que no se pudieron evaluar (por ejemplo, una condición sobre columnas): no se vuelven a
  # intentar, porque R avisaría «restarting interrupted promise evaluation» y, además, no es asunto nuestro
  fallidas <- list()
  senales <- list()                          # los errores y avisos ya contados con su paso «señal»
  callando <- 0                              # > 0 mientras el trazador hace sus fotos: sus avisos no cuentan
  como_promesa <- function(n, donde) {
    # un argumento que no se ha dado y no tiene valor por omisión
    if (tryCatch(identical(eval(call("substitute", as.name(n)), donde), quote(expr = )), error = function(e2) FALSE))
      return(list(t = "sin valor", r = "(todavía sin valor)"))
    ex <- tryCatch(eval(call("substitute", as.name(n)), donde), error = function(e2) NULL)
    if (!is.null(ex) && !identical(ex, as.name(n)))
      list(t = "promesa", r = paste(deparse(ex, width.cutoff = 60L), collapse = "\n"), arbol = arbol(ex))
    else list(t = "sin valor", r = "(todavía sin valor)")
  }
  lee <- function(n, donde) {
    for (f in fallidas) if (f$n == n && identical(f$env, donde)) return(como_promesa(n, donde))
    lee2(n, donde)
  }
  lee2 <- function(n, donde) tryCatch({
      x <- get(n, envir = donde)
      d <- describe(x)
      # una función que no se creó en el programa principal recuerda el entorno donde nació
      if (is.function(x) && !is.primitive(x) && !identical(environment(x), env)) d$ent <- nombre_entorno(environment(x))
      d
    }, error = function(err) {
      # una promesa que no se puede evaluar: el código del argumento, que la función no ha evaluado
      d <- como_promesa(n, donde)
      if (d$t == "promesa") fallidas[[length(fallidas) + 1]] <<- list(n = n, env = donde)
      d
    })
  foto <- function() {
    nombres <- setdiff(ls(env), ocultar)
    orden <<- c(orden, setdiff(nombres, orden))
    nombres <- intersect(orden, nombres)
    estado <- lapply(nombres, lee, donde = env)
    names(estado) <- nombres
    estado
  }
  foto_marcos <- function() lapply(seq_along(pila), function(k) {
    m <- pila[[k]]
    nombres <- ls(m$env)
    pila[[k]]$orden <<- c(m$orden, setdiff(nombres, m$orden))
    nombres <- intersect(pila[[k]]$orden, nombres)
    vars <- lapply(nombres, lee, donde = m$env)
    names(vars) <- nombres
    out <- list(id = m$id, nombre = m$nombre, llamada = m$llamada, desde = m$desde, vars = vars, padre = nombre_entorno(m$padre))
    # si el padre es el entorno de una llamada que ya terminó (una clausura), se enseñan sus variables
    activos <- vapply(pila, function(q) identical(q$env, m$padre), NA)
    if (!identical(m$padre, env) && !any(activos) && any(vapply(entornos, function(r) identical(r$env, m$padre), NA))) {
      pn <- ls(m$padre); pv <- lapply(pn, lee, donde = m$padre); names(pv) <- pn
      out$pvars <- pv
    }
    out
  })
  anota <- function(paso) {
    callando <<- callando + 1; on.exit(callando <<- callando - 1)
    if (length(pasos) >= LIMITE && paso$tipo != "error") stop("el programa da demasiados pasos (más de ", LIMITE, ")")
    paso$estado <- foto()
    if (length(pila)) paso$marcos <- foto_marcos()
    paso$salida <- lee_pantalla()
    paso$nfilas <- length(filas)
    if (length(avisos)) { paso$avisos <- as.list(avisos); avisos <<- character(0) }
    pasos[[length(pasos) + 1]] <<- paso
  }
  fila <- function() {
    donde <- aqui()
    filas[[length(filas) + 1]] <<- as.list(vapply(columnas, function(cx)
      tryCatch(corto(eval(str2lang(cx), donde)), error = function(err) ""), ""))
  }

  ayudas$.va <- function(l) actual <<- l
  ayudas$.devuelve <- function(v) if (v$visible) v$value else invisible(v$value)
  ayudas$.paso <- function(l) {
    if (por_linea) fila()
    paso <- list(linea = l, tipo = "linea")
    if (!is.null(img_pendiente)) { paso$imagen <- img_pendiente; img_pendiente <<- NULL }
    anota(paso)
  }
  # ── Gráficos: cada uno se guarda como imagen PNG dentro de la traza ──
  img_pendiente <- NULL; lienzo <- NULL
  imagen <- function(dibuja) {
    actual_dev <- grDevices::dev.cur()
    f <- tempfile(fileext = ".png")
    grDevices::png(f, width = 720, height = 450, res = 110)
    tryCatch(dibuja(), finally = { grDevices::dev.off(); if (actual_dev > 1) grDevices::dev.set(actual_dev) })
    if (!is.null(CARPETA_GRAFICOS)) {
      dir.create(CARPETA_GRAFICOS, recursive = TRUE, showWarnings = FALSE)
      nombre <- paste0(unname(tools::md5sum(f)), ".png")
      file.copy(f, file.path(CARPETA_GRAFICOS, nombre), overwrite = TRUE)
      return(paste0(CARPETA_GRAFICOS, "/", nombre))
    }
    paste0("data:image/png;base64", ",", jsonlite::base64_enc(readBin(f, "raw", file.info(f)$size)))
  }
  on.exit(if (!is.null(lienzo) && lienzo %in% grDevices::dev.list()) grDevices::dev.off(lienzo), add = TRUE)
  ayudas$.muestra <- function(e) {
    ex <- substitute(e)
    if (is.call(ex) && as.character(ex[[1]])[1] %in% GRAFICOS_BASE) {
      # un gráfico de R base: se dibuja en un lienzo propio y se fotografía (lines(), abline()… añaden al anterior)
      if (is.null(lienzo) || !(lienzo %in% grDevices::dev.list())) {
        grDevices::png(tempfile(fileext = ".png"), width = 600, height = 380, res = 96); lienzo <<- grDevices::dev.cur()
        grDevices::dev.control("enable")
      } else grDevices::dev.set(lienzo)
      eval(ex, env)
      dibujo <- grDevices::recordPlot()
      img_pendiente <<- imagen(function() grDevices::replayPlot(dibujo))
      return(invisible())
    }
    v <- withVisible(eval(ex, env))
    if (v$visible) {
      if (inherits(v$value, "ggplot")) { g <- v$value; img_pendiente <<- imagen(function() print(g)) }
      else {                                  # print() se llama desde el entorno del programa: así encuentra sus métodos S3
        caja <- new.env(parent = env); assign(".v", v$value, envir = caja)
        eval(quote(print(.v)), caja)
      }
    }
    invisible()
  }
  # el valor de un if del programa principal, si R lo enseña, se escribe en el paso de la rama que lo ha dado
  ayudas$.valor_si <- function(e) {
    v <- withVisible(eval(substitute(e), env))
    if (v$visible) {
      caja <- new.env(parent = env); assign(".v", v$value, envir = caja)
      eval(quote(print(.v)), caja)
      pasos[[length(pasos)]]$salida <<- lee_pantalla()
    }
    invisible()
  }
  etapa <- function(l, k, n, texto, v, tipo = "etapa", img = NULL) {
    paso <- list(linea = l, tipo = tipo, etapa = k, total = n, texto = texto, valor = describe(v))
    if (!is.null(img)) paso$imagen <- img
    anota(paso)
  }
  # Una tubería: se ejecuta etapa a etapa, y se fotografía lo que sale de cada una
  ayudas$.tuberia <- function(expr, l, n) {
    asig <- NULL; x <- expr
    if (is.call(x) && as.character(x[[1]])[1] %in% c("<-", "=")) { asig <- as.character(x[[2]]); x <- x[[3]] }
    etapas <- list()
    if (n == 0) {
      while (is.call(x) && identical(x[[1]], as.name("%>%"))) { etapas <- c(list(x[[3]]), etapas); x <- x[[2]] }
    } else for (k in seq_len(n)) {
      if (!is.call(x) || length(x) < 2) break
      etapas <- c(list(x[-2]), etapas); x <- x[[2]]
    }
    r <- withVisible(eval(x, env)); v <- r$value
    etapa(l, 0, length(etapas), deparse1(x), v)
    for (k in seq_along(etapas)) {
      s <- etapas[[k]]
      if (is.symbol(s)) s <- as.call(list(s))
      llamada <- as.call(c(as.list(s)[1], list(as.name(".previo")), as.list(s)[-1]))
      e2 <- new.env(parent = env); assign(".previo", v, envir = e2)
      r <- withVisible(eval(llamada, e2)); v <- r$value
      etapa(l, k, length(etapas), deparse1(s), v)
    }
    if (!is.null(asig)) assign(asig, v, envir = env)
    else if (!r$visible) NULL                 # ... |> print() ya ha escrito lo suyo
    else if (inherits(v, "ggplot")) img_pendiente <<- (function(g) imagen(function() print(g)))(v)
    else print(v)
    invisible()
  }
  # Un gráfico de ggplot2: se añade capa a capa, y se dibuja después de cada una
  ayudas$.grafico <- function(expr, l) {
    asig <- NULL; x <- expr
    if (is.call(x) && as.character(x[[1]])[1] %in% c("<-", "=")) { asig <- as.character(x[[2]]); x <- x[[3]] }
    capas <- list()
    while (is.call(x) && identical(x[[1]], as.name("+"))) { capas <- c(list(x[[3]]), capas); x <- x[[2]] }
    g <- eval(x, env)
    etapa(l, 0, length(capas), deparse1(x), g, "capa", imagen(function() print(g)))
    for (k in seq_along(capas)) {
      g <- g + eval(capas[[k]], env)
      etapa(l, k, length(capas), deparse1(capas[[k]]), g, "capa", imagen(function() print(g)))
    }
    if (!is.null(asig)) assign(asig, g, envir = env)
    else img_pendiente <<- pasos[[length(pasos)]]$imagen     # el paso final enseña el gráfico terminado
    invisible()
  }
  ayudas$.cabecera <- function(l) {
    k <- (if (is.null(vueltas[[as.character(l)]])) 0 else vueltas[[as.character(l)]]) + 1
    vueltas[[as.character(l)]] <<- k
    anota(list(linea = l, tipo = "vuelta", vuelta = k))
  }
  ayudas$.fin_vuelta <- function(l) if (!por_linea) fila()
  ayudas$.fin_bucle <- function(l) {
    anota(list(linea = l, tipo = "fin", vuelta = if (is.null(vueltas[[as.character(l)]])) 0 else vueltas[[as.character(l)]]))
    vueltas[[as.character(l)]] <<- NULL
  }
  ayudas$.entra <- function(nombre, l) {
    marco <- parent.frame()
    args <- setdiff(names(formals(sys.function(sys.parent()))), "...")
    # un argumento que no se puede evaluar (una condición sobre columnas, por ejemplo) se enseña como código
    vals <- vapply(args, function(a) tryCatch(corto(get(a, envir = marco)), error = function(err) {
      fallidas[[length(fallidas) + 1]] <<- list(n = a, env = marco)
      tryCatch(paste(deparse(eval(call("substitute", as.name(a)), marco)), collapse = " "), error = function(e2) "?")
    }), "")
    nmarcos <<- nmarcos + 1
    llamada <- paste0(nombre, "(", paste(if (length(args)) paste(args, "=", vals) else character(0), collapse = ", "), ")")
    pila[[length(pila) + 1]] <<- list(id = nmarcos, nombre = nombre, env = marco, orden = args, desde = actual,
      llamada = llamada, padre = environment(sys.function(sys.parent())))
    entornos[[length(entornos) + 1]] <<- list(env = marco, llamada = llamada)
    anota(list(linea = l, tipo = "llamada", funcion = nombre))
  }
  ayudas$.sale <- function() {
    v <- returnValue(SIN_VALOR)
    m <- pila[[length(pila)]]
    if (!identical(v, SIN_VALOR))
      anota(list(linea = actual, tipo = "devuelve", funcion = m$nombre, desde = m$desde, valor = corto(v)))
    pila[[length(pila)]] <<- NULL
    actual <<- m$desde
  }
  ayudas$.vigila <- function(expr, repl, repl_aviso) withCallingHandlers(expr,
    error = function(cnd) ayudas$.senal(cnd, repl), warning = function(cnd) ayudas$.senal(cnd, repl_aviso))
  ayudas$.senal <- function(cnd, repl) {
    if (callando > 0) return(invisible())
    llamada <- conditionCall(cnd)
    propia <- is.call(llamada) && ("ayudas" %in% all.names(llamada) || any(all.names(llamada[[1]]) %in% c(".vigila", ".senal")))
    # una llamada que lleva dentro las marcas del trazador (.cond, .va...) no se enseña: no es la del alumno
    maquina <- propia || (!is.null(llamada) && any(all.names(llamada) %in% ls(ayudas, all.names = TRUE)))
    # la que ya se ha contado pasa por los .vigila() de fuera; una con marcas es siempre nueva, aunque se repita
    if (!maquina) for (s in senales) if (identical(s, cnd)) return(invisible())
    senales[[length(senales) + 1]] <<- cnd
    anota(list(linea = actual, tipo = "senal", clase = if (inherits(cnd, "error")) "error" else "aviso",
               mensaje = conditionMessage(cnd), clases = as.list(class(cnd)),
               origen = if (is.null(llamada) || maquina) "" else paste(deparse(llamada, width.cutoff = 500L), collapse = " ")))
    # y se lanza otra vez, sin marcas: con la llamada que habría puesto R (repl) o con la del alumno
    if (maquina && inherits(cnd, "error")) {
      cnd$call <- if (propia) repl else limpia(llamada)
      senales[[length(senales) + 1]] <<- cnd
      stop(cnd)
    }
    # lo mismo con un aviso; si nadie lo atrapa, el cálculo sigue
    if (maquina && inherits(cnd, "warning")) {
      cnd$call <- if (propia) repl else limpia(llamada)
      senales[[length(senales) + 1]] <<- cnd
      warning(cnd)
      invokeRestart("muffleWarning")
    }
  }
  # lo que decide un if: TRUE o FALSE, también si la condición es un número (if (3) entra); si no se puede
  # decidir (NA, un texto, un vector de varios), su valor tal cual, y R dará un error
  como_si <- function(r) {
    v <- if (length(r) == 1) suppressWarnings(tryCatch(as.logical(r), error = function(e) NA)) else NA
    if (isTRUE(v)) "TRUE" else if (isFALSE(v)) "FALSE" else corto(r)
  }
  ayudas$.cond <- function(l, c, texto) {
    con_valores <- sustituye(str2lang(texto), aqui())
    r <- c
    anota(list(linea = l, tipo = "condicion", cond = list(texto = texto, valores = con_valores,
                                                          valor = como_si(r))))
    r
  }

  exprs <- parse(text = codigo, keep.source = TRUE)
  refs <- attr(exprs, "srcref")
  pasos[[1]] <- list(linea = NULL, tipo = "inicio", estado = setNames(list(), character(0)), salida = "", nfilas = 0)
  sink(pantalla)
  op_try <- options(try.outFile = pantalla)  # try() escribe su error en la consola que se captura
  on.exit(options(op_try), add = TRUE)
  momento <- NULL                            # dónde estaba el programa al saltar el último error
  error <- tryCatch({
    withCallingHandlers({
      for (j in seq_along(exprs)) eval(reescribe(exprs[[j]], refs[[j]][1], 0, paste(as.character(refs[[j]]), collapse = "\n")), env)
      NULL
    }, warning = function(w) {
      if (!any(vapply(senales, identical, NA, w))) avisos <<- c(avisos, conditionMessage(w))
      invokeRestart("muffleWarning")
    }, message = function(m) {
      # los mensajes de message() van a la consola, como en R; los de carga de paquetes, no
      if (!inherits(m, "packageStartupMessage")) cat(conditionMessage(m))
      invokeRestart("muffleMessage")
    }, error = function(err) {
      callando <<- callando + 1; on.exit(callando <<- callando - 1)
      # se ejecuta antes de deshacer las llamadas: así el error se ve dentro de la función, con su marco
      momento <<- list(linea = actual, estado = foto(), marcos = if (length(pila)) foto_marcos())
    })
  }, error = function(err) conditionMessage(err))
  sink()
  if (!is.null(error)) {
    paso <- list(linea = if (is.null(momento)) actual else momento$linea, tipo = "error", error = error,
                 estado = if (is.null(momento)) foto() else momento$estado, salida = lee_pantalla(), nfilas = length(filas))
    if (!is.null(momento$marcos)) paso$marcos <- momento$marcos
    if (length(avisos)) paso$avisos <- as.list(avisos)
    pasos[[length(pasos) + 1]] <- paso
  }
  list(codigo = codigo, pasos = pasos, filas = filas)
}

# ── Leer y escribir los capítulos ────────────────────────────────────────
# Cada traza se guarda en su propio archivo, datos/trazas/<capítulo>-<n>.json, y la directiva del capítulo
# solo lleva la configuración y el nombre del archivo. Con la traza dentro, las líneas eran tan largas
# que MyST tardaba minutos en construir el libro; así tarda segundos.
CARPETA_TRAZAS <- "datos/trazas"
procesa <- function(fichero) {
  lineas <- readLines(fichero, encoding = "UTF-8", warn = FALSE)
  base <- sub("\\.md$", "", basename(fichero))
  dir.create(CARPETA_TRAZAS, recursive = TRUE, showWarnings = FALSE)
  unlink(Sys.glob(file.path(CARPETA_TRAZAS, paste0(base, "-*.json"))))   # las de una pasada anterior
  n <- 0
  for (i in seq_along(lineas)) {
    if (!grepl("^```\\{anywidget\\} .*traza-r\\.mjs", lineas[i])) next
    datos <- fromJSON(lineas[i + 1], simplifyVector = FALSE)
    if (identical(datos$config$tipo, "laboratorio")) next      # el laboratorio no lleva traza: la hace el navegador
    # la celda de código que precede a la directiva
    fins <- which(seq_along(lineas) < i & lineas == "```")
    if (!length(fins)) { warning(fichero, ": un visualizador sin celda de código delante"); next }
    fin <- max(fins)
    ini <- max(which(seq_along(lineas) < fin & grepl("^```\\{code-cell\\} r", lineas)))
    codigo <- paste(lineas[(ini + 1):(fin - 1)], collapse = "\n")
    n <- n + 1
    archivo <- file.path(CARPETA_TRAZAS, paste0(base, "-", n, ".json"))
    writeLines(as.character(toJSON(traza(codigo, datos$config), auto_unbox = TRUE, null = "null")), archivo, useBytes = TRUE)
    lineas[i + 1] <- as.character(toJSON(list(config = datos$config, archivo = archivo), auto_unbox = TRUE, null = "null"))
  }
  writeLines(lineas, fichero, useBytes = TRUE)
  message(fichero, ": ", n, " trazas")
}

if (!interactive() && length(commandArgs(trailingOnly = TRUE))) {
  CARPETA_GRAFICOS <- "datos/graficos"       # en el laboratorio (webR) no se llega aquí: las imágenes van en la traza
  for (f in commandArgs(trailingOnly = TRUE)) procesa(f)
}

# ── El laboratorio: el navegador (webR) llama a esta función con el código del lector ──
# Elige sola qué dibujar: si hay un for (i in seq_along(v)), el vector v con el puntero i.
laboratorio <- function(codigo) {
  cfg <- list(titulo = "Tu programa", etiqueta = "laboratorio", idea = "", fila_en = "fin_iteracion")
  m <- regmatches(codigo, regexec("for\\s*\\(\\s*([A-Za-z.][A-Za-z0-9._]*)\\s+in\\s+seq_along\\(\\s*([A-Za-z.][A-Za-z0-9._]*)\\s*\\)", codigo))[[1]]
  if (length(m) == 3) { cfg$foco <- m[3]; cfg$puntero <- m[2]; cfg$columnas <- list(m[2], paste0(m[3], "[", m[2], "]")) }
  res <- tryCatch(list(config = cfg, traza = traza(codigo, cfg)),
                  error = function(e) list(error = conditionMessage(e)))
  as.character(toJSON(res, auto_unbox = TRUE, null = "null"))
}
