# Genera las tablas a partir de los coeficientes bootstrap guardados.
r <- readRDS(file.path(out, "Remuestras.rds"))
ids <- c("PEOU ~ AP", "PE ~ AP", "PE ~ PEOU", "BI ~ PEOU", "BI ~ PE")
hip <- paste0("H", 1:5)
ruta <- c("AP -> PEOU", "AP -> PE", "PEOU -> PE", "PEOU -> BI", "PE -> BI")
guardar <- function(x, nombre) write.csv(x, file.path(out, paste0(nombre, ".csv")), row.names = FALSE)
# Conteo por rangos de todos los pares de coeficientes centrados por su sesgo.
centrar <- function(z) {
  y <- z$Resampled[, ids, drop = FALSE]
  sweep(y, 2L, colMeans(y) - z$Original[ids], "-")
}
probabilidad <- function(a, b) vapply(ids, function(id) {
  x <- sort(a[, id])
  y <- b[, id]
  mean((findInterval(y, x) + findInterval(y, x, left.open = TRUE)) / (2 * length(x)))
}, numeric(1))
bilateral <- function(p) 2 * pmin(p, 1 - p)
A <- lapply(r$original, centrar)
B2 <- lapply(r$replica, centrar)
tab <- do.call(rbind, lapply(names(r$probabilidad), function(codigo) {
  par <- strsplit(codigo, "_", fixed = TRUE)[[1]]
  g <- par[1]
  h <- par[2]
  pr <- r$probabilidad[[codigo]][ids]
  pr2 <- probabilidad(B2[[g]], B2[[h]])
  p <- bilateral(pr)
  p2 <- bilateral(pr2)
  beta1 <- r$original[[g]]$Original[ids]
  beta2 <- r$original[[h]]$Original[ids]
  stopifnot(max(abs(pr - probabilidad(A[[g]], A[[h]]))) < 1e-10,
            all((p <= r$alfa) == !r$conservar[[codigo]][ids]))
  data.frame(par = paste(g, h, sep = "-"), hipotesis = hip, ruta = ruta,
    n_A = r$n[[g]], n_B = r$n[[h]], beta_A = beta1, beta_B = beta2, diferencia = beta1 - beta2,
    probabilidad_Henseler = pr, p_bilateral = p, diferencia_05 = p <= r$alfa,
    p_bilateral_replica = p2, mismo_dictamen = (p <= r$alfa) == (p2 <= r$alfa),
    row.names = NULL)
}))
stopifnot(nrow(tab) == 50L, !anyNA(tab), !anyDuplicated(tab[c("par","hipotesis")]))
guardar(tab, "MGA_Henseler")
print(tab[tab$diferencia_05 | !tab$mismo_dictamen, ], digits = 5, row.names = FALSE)

# Estimaciones e intervalos percentiles dentro de cada encuesta.
coeficientes <- do.call(rbind, lapply(names(r$n), function(g) {
  original <- r$original[[g]]$Original[ids]
  z <- r$original[[g]]$Resampled[, ids, drop = FALSE]
  ic <- apply(z, 2, quantile, probs = c(r$alfa / 2, 1 - r$alfa / 2), names = FALSE)
  data.frame(encuesta = g, n = r$n[[g]], hipotesis = hip, ruta = ruta,
             beta = original, error_boot = apply(z, 2, sd), sesgo_boot = colMeans(z) - original,
             IC95_inf = ic[1, ], IC95_sup = ic[2, ], row.names = NULL)
}))
calidad <- do.call(rbind, lapply(names(r$n), function(g) {
  k <- nrow(A[[g]])
  r2 <- r$R2[[g]]
  data.frame(encuesta = g, n = r$n[[g]], modelo_admisible = r$admisible[[g]],
    intentos = r$B, admisibles = k, inadmisibles = r$B - k,
    porcentaje_inadmisible = 100 * (1 - k / r$B), admisibles_replica = nrow(B2[[g]]),
    semilla = r$semillas$semilla[r$semillas$grupo == g & r$semillas$serie == "Principal"],
    semilla_replica = r$semillas$semilla[r$semillas$grupo == g & r$semillas$serie == "Replica"],
    R2_PEOU = r2[["PEOU"]], R2_PE = r2[["PE"]], R2_BI = r2[["BI"]], row.names = NULL)
}))
resumen <- do.call(rbind, lapply(unique(tab$par), function(k) {
  t <- tab[tab$par == k, ]
  data.frame(par = k, n_A = t$n_A[1], n_B = t$n_B[1], contrastes = nrow(t),
    diferencias_05 = sum(t$diferencia_05), hipotesis = paste(t$hipotesis[t$diferencia_05], collapse = ", "),
    cambios_replica = paste(t$hipotesis[!t$mismo_dictamen], collapse = ", "))
}))
stopifnot(nrow(resumen) == 10, nrow(coeficientes) == 25, sum(calidad$n) == 434,
          all(calidad$modelo_admisible), all(calidad$admisibles + calidad$inadmisibles == r$B))
guardar(resumen, "Resumen_pares")
guardar(coeficientes, "Coeficientes")
guardar(calidad, "Diagnostico")
cat(sum(tab$diferencia_05), "de 50 diferencias bilaterales al 5 %.\n")
cat(sum(!tab$mismo_dictamen), "cambios de decisión al repetir el remuestreo.\n")

cargas <- do.call(rbind, lapply(names(r$n), function(g) {
  m <- r$cargas[[g]]
  idx <- match(sub("[0-9]+$", "", colnames(m)), rownames(m))
  data.frame(encuesta = g, constructo = rownames(m)[idx], item = colnames(m),
             carga = m[cbind(idx, seq_along(idx))])
}))
stopifnot(nrow(cargas) == 75L, sum(cargas$item == "AP3") == 5L, !anyNA(cargas))
guardar(cargas, "Cargas")
source(file.path(out, "Informe.R"), local = TRUE, encoding = "UTF-8")
