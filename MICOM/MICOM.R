# Desde Trabajo final: Rscript --vanilla MICOM/MICOM.R
# Dependencias: install.packages(c("readxl", "plspm"))
ubicacion <- function() {
  rutas <- unlist(lapply(sys.frames(), function(x) x$ofile))
  if (!length(rutas)) rutas <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
  if (!length(rutas)) return(if (file.exists("MICOM.R")) getwd() else file.path(getwd(), "MICOM"))
  dirname(normalizePath(gsub("~+~", " ", tail(rutas, 1), fixed = TRUE)))
}
salida <- ubicacion()
base <- file.path(dirname(salida), "Integracion_E2_ADANCO.xlsx")
hoja <- "Ampliacion"
B <- 199999L
B0 <- 9999L
alfa <- 0.05
semilla <- 20261216L

bloques <- list(AP = paste0("AP", 1:3), PEOU = paste0("PEOU", 1:4),
                PE = paste0("PE", 1:4), BI = paste0("BI", 1:4))
constructos <- names(bloques)
items <- unlist(bloques, use.names = FALSE)
rutas <- matrix(c(0, 0, 0, 0,
                  1, 0, 0, 0,
                  1, 1, 0, 0,
                  0, 1, 1, 0), 4, byrow = TRUE, dimnames = list(constructos, constructos))
M <- 1 * outer(sub("[0-9]+$", "", items), constructos, "==")
indices <- lapply(seq_along(bloques), function(j) which(M[, j] == 1))
opciones <- list(scaled = TRUE, modes = rep("A", 4), scheme = "factorial",
                 tol = 1e-6, maxiter = 200L)

datos <- as.data.frame(readxl::read_excel(base, sheet = hoja))
stopifnot(all(c(items, "Encuesta") %in% names(datos)), all(datos$Encuesta %in% 1:5),
          all(vapply(datos[items], is.numeric, logical(1))),
          all(as.matrix(datos[items]) %in% 1:5))
grupos <- split(datos[items], factor(paste0("E", datos$Encuesta), levels = paste0("E", 1:5)))
n <- vapply(grupos, nrow, integer(1))
stopifnot(all(n == c(168, 49, 55, 102, 60)))
print(n)

# Orientación común según la suma de los indicadores estandarizados de cada bloque.
orientar <- function(w, z) {
  s <- sign(colSums((z %*% w) * (z %*% M)))
  if (any(!is.finite(s) | s == 0)) stop("Orientación de pesos indeterminada.")
  w * rep(s, each = nrow(M))
}
pesos <- function(x) {
  z <- plspm:::get_treated_data(x, opciones)
  w <- plspm:::get_weights(z, rutas, indices, opciones)$W
  if (is.null(w)) stop("PLS no convergió. Se interrumpe el análisis.")
  orientar(w, z)
}

# Verificar los pesos de los cinco grupos con la función pública del paquete.
control <- function(d) {
  m <- plspm::plspm.fit(d, rutas, bloques, modes = opciones$modes,
                        scheme = opciones$scheme, scaled = TRUE, tol = opciones$tol,
                        maxiter = opciones$maxiter)
  stopifnot(identical(rownames(m$outer_model), items))
  max(abs(orientar(M * m$outer_model$weight, scale(d)) - pesos(as.matrix(d))))
}
error_pesos <- vapply(grupos, control, numeric(1))
stopifnot(max(error_pesos) < 1e-9)
grupos <- lapply(grupos, as.matrix)

contrastar <- function(par) {
  a <- par[1]
  b <- par[2]
  x <- rbind(grupos[[a]], grupos[[b]])
  z <- scale(x)
  N <- nrow(x)
  na <- nrow(grupos[[a]])
  seed <- semilla + 10L * a + b
  set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")

  # Reestimar los pesos de ambos grupos y aplicarlos a los mismos datos del par.
  correlacion <- function(i) {
    wa <- pesos(x[i, , drop = FALSE])
    wb <- pesos(x[-i, , drop = FALSE])
    diag(cor(z %*% wa, z %*% wb))
  }
  obs <- correlacion(seq_len(na))
  ref <- vapply(seq_len(B), function(j) correlacion(sample.int(N, na)), numeric(4))
  stopifnot(all(is.finite(ref)), all(is.finite(obs)))
  inicial <- ref[, seq_len(B0), drop = FALSE]
  p05 <- function(x) apply(x, 1, quantile, probs = alfa, type = 6, names = FALSE)
  cola <- function(x) rowSums(x <= obs + 1e-12)
  k <- cola(ref)
  ic <- t(vapply(k, function(v) binom.test(v, B)$conf.int[1:2], numeric(2)))
  q <- p05(ref)
  q0 <- p05(inicial)
  res <- data.frame(par = paste0("E", a, "-E", b), n_A = na, n_B = N - na,
                    constructo = constructos, c_observada = obs, P5 = q,
                    p = (k + 1) / (B + 1), cumple = obs >= q,
                    permutaciones = B, semilla = seed, cola_inferior = k,
                    MC_inf = ic[, 1], MC_sup = ic[, 2], P5_inicial = q0,
                    p_inicial = (cola(inicial) + 1) / (B0 + 1), cumple_inicial = obs >= q0,
                    row.names = NULL)
  message(res$par[1], " terminado.")
  res
}

pares <- combn(seq_along(grupos), 2, simplify = FALSE)
nucleos <- if (interactive() || .Platform$OS.type == "windows") 1L else
  min(length(pares), max(1L, parallel::detectCores() - 2L, na.rm = TRUE))
lista <- parallel::mclapply(pares, contrastar, mc.cores = nucleos, mc.set.seed = FALSE)
stopifnot(all(vapply(lista, is.data.frame, logical(1))))
detalle <- do.call(rbind, lista)
stopifnot(nrow(detalle) == 40L, !anyDuplicated(detalle[c("par", "constructo")]))
resumen <- do.call(rbind, lapply(lista, function(d) {
  j <- which.min(d$p)
  data.frame(par = d$par[1], n_A = d$n_A[1], n_B = d$n_B[1],
             cumplen = sum(d$cumple), evaluados = nrow(d), menor_p = d$p[j],
             constructo_menor_p = d$constructo[j], paso_2 = if (all(d$cumple)) "Cumple" else "Revisar")
}))
guardar <- function(x, nombre) write.csv(x, file.path(salida, nombre), row.names = FALSE)
guardar(detalle, "MICOM_detalle.csv")
guardar(resumen, "MICOM_pares.csv")
writeLines(c(paste(basename(base), hoja), paste("MD5", tools::md5sum(base)),
             paste("Permutaciones por par", B, "y corte inicial", B0),
             paste("Diferencia máxima de pesos frente a plspm.fit", max(error_pesos)),
             capture.output(sessionInfo())), file.path(salida, "sesion.txt"))
print(resumen, row.names = FALSE)
cat(sum(detalle$cumple), "de", nrow(detalle), "contrastes cumplen el paso 2.\n")
informe <- file.path(salida, "informe.R")
if (file.exists(informe)) source(informe, local = TRUE, encoding = "UTF-8")
