# Desde Trabajo final, con las remuestras archivadas.
out <- "MGA_demografico"
r <- readRDS(file.path(out, "Remuestras.rds"))
stopifnot(unname(tools::md5sum("Integracion_E2_ADANCO.xlsx")) == r$huella)
ids <- c("PEOU ~ AP","PE ~ AP","PE ~ PEOU","BI ~ PEOU","BI ~ PE")
rutas <- c("AP → PEOU","AP → PE","PEOU → PE","PEOU → BI","PE → BI")
n <- r$n
pares <- r$pares
micom <- r$micom
stopifnot(identical(which(pares$apto), as.integer(names(r$pruebas))),
          all(pares$aprobados == as.integer(tapply(micom$cumple, micom$par, sum))),
          all(micom$cumple == (micom$c_observada >= micom$P5)))
guardar <- function(x, f) write.csv(x, file.path(out,paste0(f,".csv")), row.names=FALSE, fileEncoding="UTF-8")

# Comprobar el resultado de cSEM por conteo de rangos y aplicarlo también a la réplica.
centrar <- function(z) {
  x <- z$Resampled[, ids, drop=FALSE]
  sweep(x, 2L, colMeans(x) - z$Original[ids], "-")
}
probabilidad <- function(m, a, b) {
  A <- centrar(m[[a]])
  B <- centrar(m[[b]])
  vapply(ids, function(k) {
    x <- sort(A[,k])
    y <- B[,k]
    mean((findInterval(y,x) + findInterval(y,x,left.open=TRUE))/(2*length(x)))
  }, numeric(1))
}
dos_colas <- function(p) 2*pmin(p, 1-p)
tabla <- do.call(rbind, lapply(which(pares$apto),function(j) {
  a <- pares$A[j]
  b <- pares$B[j]
  h <- r$pruebas[[as.character(j)]]
  pr <- h$prob[ids]
  p <- dos_colas(pr)
  p2 <- dos_colas(probabilidad(r$replica, a, b))
  stopifnot(pares$aprobados[j] == 4L, max(abs(pr - probabilidad(r$principal,a,b))) < 1e-10,
            all((p <= r$alfa) == !h$conservar[ids]))
  ba <- r$principal[[a]]$Original[ids]
  bb <- r$principal[[b]]$Original[ids]
  data.frame(par = j, variable = pares$variable[j], A = a, B = b, n_A = unname(n[a]), n_B = unname(n[b]),
             hipotesis = paste0("H",1:5), ruta = rutas, beta_A = ba, beta_B = bb, diferencia = ba-bb,
             probabilidad_Henseler = pr, p_bilateral = p, significativa = p <= r$alfa,
             p_replica = p2, estable = (p <= r$alfa) == (p2 <= r$alfa), row.names = NULL)
}))
stopifnot(nrow(tabla) == 5*sum(pares$apto), !anyNA(tabla), !anyDuplicated(tabla[c("par","hipotesis")]))
diag_boot <- r$tareas
diag_boot$n <- unname(n[diag_boot$grupo])
diag_boot$intentos <- r$B
diag_boot$admisibles <- mapply(function(serie, g) nrow(r[[serie]][[g]]$Resampled),
                               diag_boot$serie, diag_boot$grupo)
diag_boot$porcentaje_descartado <- 100 * (1 - diag_boot$admisibles/r$B)
stopifnot(all(diag_boot$admisibles > 1), all(diag_boot$admisibles <= diag_boot$intentos))
pares$n_A <- n[pares$A]
pares$n_B <- n[pares$B]
pares$sin_invarianza <- vapply(seq_len(nrow(pares)), function(j)
   paste(micom$constructo[micom$par == j & !micom$cumple],collapse=", "), character(1))
pares$contrastes <- vapply(seq_len(nrow(pares)),function(j) sum(tabla$par == j),integer(1))
pares$diferencias <- vapply(seq_len(nrow(pares)),function(j) {
  if (!pares$apto[j]) return(NA_character_)
  sig <- tabla$hipotesis[tabla$par == j & tabla$significativa]
  if (length(sig)) paste(sig,collapse=", ") else "Ninguna"
}, character(1))
guardar(r$frecuencias, "Grupos")
guardar(micom, "MICOM_paso2")
guardar(pares, "Comparaciones")
guardar(tabla, "MGA_Henseler")
guardar(diag_boot, "Diagnostico")
print(pares,row.names=FALSE)
print(tabla[c("par","hipotesis","beta_A","beta_B","diferencia","p_bilateral","p_replica","estable")],digits=5,row.names=FALSE)
print(diag_boot, digits=4, row.names=FALSE)

source(file.path(out,"Informe.R"), local=TRUE, encoding="UTF-8")
