# Ejecutar desde Trabajo final con Rscript --vanilla MGA_demografico/Analisis.R
archivo <- "Integracion_E2_ADANCO.xlsx"
out <- "MGA_demografico"
stopifnot(dir.exists(out), file.exists(archivo))
huella <- unname(tools::md5sum(archivo))
stopifnot(huella == "adf8dd64d70da5e0d13c064d472d8592")
alfa <- 0.05
P <- 9999L
B <- 9999L
nc <- if (interactive() || .Platform$OS.type == "windows") 1L else
  max(1L, min(6L, parallel::detectCores() - 2L), na.rm = TRUE)
mapear <- function(i, fun) {
  y <- parallel::mclapply(i, fun, mc.cores = min(nc, length(i)), mc.set.seed = FALSE)
  if (any(vapply(y, function(z) is.null(z) || inherits(z, "try-error"), logical(1))))
    stop("Se interrumpió el cálculo en al menos un grupo.")
  y
}
leer <- function(f, s) as.data.frame(readxl::read_excel(f, sheet = s))
d <- leer(archivo, "Ampliacion")
tr <- leer(archivo, "Trazabilidad")
tr <- tr[order(tr$Ampliacion, na.last = NA), ]
bloques <- list(AP = paste0("AP", 1:3), PEOU = paste0("PEOU", 1:4),
                PE = paste0("PE", 1:4), BI = paste0("BI", 1:4))
items <- unlist(bloques, use.names = FALSE)
nombres <- names(bloques)
stopifnot(nrow(d) == 434L, identical(d, leer("ADANCO_434_Ampliacion.xlsx", 1)),
          all(as.matrix(d[items]) %in% 1:5), all(d$GEN %in% 0:2), all(d$OCC %in% 0:5),
          all(d$Encuesta %in% 1:5), nrow(tr) == 434L, !anyDuplicated(tr$Clave),
          all(tr$Ampliacion == seq_len(nrow(d)) + 1L), all(tr$Encuesta == paste0("E", d$Encuesta)))
banderas <- c("D_hombre","D_no_declara","D_trabaja","D_ambas","D_desempleo","D_jubilacion","D_otra")
stopifnot(all(as.matrix(d[banderas]) == cbind(outer(d$GEN, 1:2, "=="), outer(d$OCC, 1:5, "=="))))

# Contrastar los códigos y los 15 indicadores con las cinco planillas de origen.
for (i in 1:5) {
  f <- if (i == 2) "Tomas_limpio.xlsx" else sprintf("Encuesta_E%d_limpia_trazable.xlsx", i)
  u <- leer(file.path(paste("Encuesta parte", i), f), "Datos")
  j <- which(d$Encuesta == i)
  k <- match(tr[["ID fuente"]][j], u$ID)
  stopifnot(!anyNA(k), !anyDuplicated(k), !anyDuplicated(u$ID))
  gen <- if (i == 4) c(1,0,2)[u$GEN[k]] else u$GEN[k]
  stopifnot(all(gen == d$GEN[j]), all(u$OCC[k] - (i == 4) == d$OCC[j]),
            all(as.matrix(u[k, items]) == as.matrix(d[j, items])))
}
etiquetas <- list(GEN = c("Mujer","Hombre","Sin respuesta"),
                  OCC = c("Estudia","Trabaja","Ambas","Desempleo","Jubilacion","Otra"))
usar <- list(GEN = 0:1, OCC = 0:2)
frecuencias <- do.call(rbind, lapply(names(usar), function(v) {
  cod <- seq_along(etiquetas[[v]]) - 1L
  t <- table(factor(d[[v]], levels = cod), factor(d$Encuesta, levels = 1:5))
  colnames(t) <- paste0("E", 1:5)
  data.frame(variable = v, codigo = cod, grupo = etiquetas[[v]], comparar = cod %in% usar[[v]],
             n = rowSums(t), unclass(t), row.names = NULL)
}))
grupos <- c(split(d[items], factor(d$GEN, levels = usar$GEN, labels = etiquetas$GEN[1:2])),
            split(d[items], factor(d$OCC, levels = usar$OCC, labels = etiquetas$OCC[1:3])))
n <- vapply(grupos, nrow, integer(1))
stopifnot(identical(unname(n), c(155L,273L,184L,124L,106L)))
print(n)
pares <- data.frame(variable = c("GEN", rep("OCC", 3)), A = c("Mujer","Estudia","Estudia","Trabaja"),
                    B = c("Hombre","Trabaja","Ambas","Ambas"), semilla = 20261326L + 1:4)

# MICOM, paso 2. Modo A, ponderación factorial y orientación común de los indicadores.
rutas <- matrix(c(0,0,0,0, 1,0,0,0, 1,1,0,0, 0,1,1,0), nrow = 4, byrow = TRUE,
                dimnames = list(nombres, nombres))
M <- 1 * outer(sub("[0-9]+$", "", items), nombres, "==")
idx <- lapply(1:4, function(j) which(M[,j] == 1))
op <- list(scaled = TRUE, modes = rep("A",4), scheme = "factorial", tol = 1e-6, maxiter = 200L)
orientar <- function(w,z) {
  signo <- sign(colSums((z %*% w) * (z %*% M)))
  stopifnot(all(signo %in% c(-1,1)))
  sweep(w, 2L, signo, "*")
}
pesos <- function(x) {
  z <- plspm:::get_treated_data(x, op)
  w <- plspm:::get_weights(z, rutas, idx, op)$W
  if (is.null(w)) stop("No convergió el cálculo de pesos PLS.")
  orientar(w,z)
}
for (g in grupos) {
  fit <- plspm::plspm.fit(g, rutas, bloques, modes = op$modes, scheme = op$scheme,
                          scaled = TRUE, tol = op$tol, maxiter = op$maxiter)
  stopifnot(identical(rownames(fit$outer_model), items),
            max(abs(pesos(as.matrix(g)) - orientar(M * fit$outer_model$weight, scale(g)))) < 1e-9)
}
paso2 <- function(j) {
  par <- pares[j, ]
  x <- as.matrix(rbind(grupos[[par$A]], grupos[[par$B]]))
  z <- scale(x)
  na <- unname(n[par$A])
  estadistico <- function(i) {
    wa <- pesos(x[i,,drop = FALSE])
    wb <- pesos(x[-i,,drop = FALSE])
    diag(cor(z %*% wa, z %*% wb))
  }
  obs <- estadistico(seq_len(na))
  set.seed(par$semilla, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
  ref <- replicate(P, estadistico(sample.int(nrow(x), na)))
  stopifnot(all(is.finite(obs)), all(is.finite(ref)))
  q <- apply(ref, 1, quantile, 0.05, type = 6, names = FALSE)
  k <- rowSums(ref <= obs + 1e-12)
  mc <- vapply(k, function(v) binom.test(v, P)$conf.int[1:2], numeric(2))
  data.frame(par = j, variable = par$variable, A = par$A, B = par$B, n_A = na, n_B = nrow(x)-na,
             constructo = nombres, c_observada = obs, P5 = q, p = (k+1)/(P+1), cumple = obs >= q,
             MC_inf = mc[1,], MC_sup = mc[2,], permutaciones = P, semilla = par$semilla,
             row.names = NULL)
}
micom <- do.call(rbind, mapear(1:4, paso2))
stopifnot(nrow(micom) == 16L, !anyDuplicated(micom[c("par","constructo")]))
pares$aprobados <- as.integer(tapply(micom$cumple, micom$par, sum))
print(pares)
print(subset(micom, !cumple | MC_inf <= 0.05 & MC_sup >= 0.05))
saveRDS(list(huella = huella, P = P, micom = micom, pares = pares), file.path(out,"Permutaciones.rds"))


# MGA de Henseler. Los cinco grupos se estiman por separado. Solo se comparan
# pares pertenecientes a la misma variable y con los cuatro constructos invariantes.
relaciones <- "PEOU ~ AP
PE ~ AP + PEOU
BI ~ PEOU + PE"
modelo <- paste(relaciones,"
AP =~ AP1 + AP2 + AP3
PEOU =~ PEOU1 + PEOU2 + PEOU3 + PEOU4
PE =~ PE1 + PE2 + PE3 + PE4
BI =~ BI1 + BI2 + BI3 + BI4")
ajuste <- cSEM::csem(grupos, modelo, .disattenuate = TRUE, .PLS_weight_scheme_inner = "factorial",
                     .dominant_indicators = c(AP="AP1",PEOU="PEOU1",PE="PE1",BI="BI1"),
                     .iter_max = 200L, .tolerance = 1e-6)
stopifnot(identical(names(ajuste), names(grupos)))
admisibles <- !vapply(ajuste, function(x) any(cSEM::verify(x)), logical(1))
print(admisibles)
pares$apto <- pares$aprobados == 4L & admisibles[pares$A] & admisibles[pares$B]
validos <- which(pares$apto)
if (!length(validos)) stop("Ningún par admite el MGA del modelo completo.")
usar_grupos <- names(n)[names(n) %in% c(pares$A[validos], pares$B[validos])]
semillas <- setNames(20261216L + c(101L,102L,201L,202L,203L), names(n))
extraer <- function(x) x$Estimates$Estimates_resample$Estimates1$Path_estimates
tareas <- expand.grid(grupo = usar_grupos, serie = c("principal","replica"), stringsAsFactors = FALSE)
tareas$semilla <- unname(semillas[tareas$grupo]) + 1000L * (tareas$serie == "replica")
boot <- function(i) {
  t <- tareas[i, ]
  obj <- cSEM::resamplecSEMResults(ajuste[[t$grupo]], .resample_method = "bootstrap",
        .R = B, .seed = t$semilla, .handle_inadmissibles = "drop", .sign_change_option = "none")
  res <- extraer(obj)
  info <- obj$Information$Information_resample
  stopifnot(info$Number_of_observations == n[t$grupo], info$Number_of_runs == B,
            nrow(res$Resampled) == info$Number_of_admissibles, nrow(res$Resampled) > 1L,
            all(is.finite(res$Original)), all(is.finite(res$Resampled)))
  message(t$grupo, " ",t$serie," ", nrow(res$Resampled), "/", B)
  if (t$serie == "principal") obj else res
}
rem <- mapear(seq_len(nrow(tareas)), boot)
principal <- setNames(rem[tareas$serie == "principal"], usar_grupos)
replica <- setNames(rem[tareas$serie == "replica"], usar_grupos)
probar <- function(j) {
  par <- principal[c(pares$A[j], pares$B[j])]
  class(par) <- c(class(ajuste),"cSEMResults_resampled")
  h <- cSEM::testMGD(par, .approach_mgd = "Henseler", .parameters_to_compare = relaciones,
                     .alpha = alfa, .approach_p_adjust = "none", .verbose = FALSE)$Henseler
  list(prob = h$P_value$none[[1]], conservar = h$Decision$none[[1]][[1]])
}
pruebas <- setNames(lapply(validos, probar), as.character(validos))
res <- list(huella=huella, n=n, frecuencias=frecuencias, alfa=alfa, P=P, B=B, pares=pares,
            micom=micom, tareas=tareas, admisibles=admisibles, pruebas=pruebas,
            principal=lapply(principal, extraer), replica=replica)
saveRDS(res, file.path(out,"Remuestras.rds"))
writeLines(c(paste("MD5",huella), paste("Permutaciones por par", P), paste("Bootstrap por serie y grupo",B),
             paste("readxl", packageVersion("readxl"), "plspm", packageVersion("plspm"), "cSEM", packageVersion("cSEM")),
             trimws(capture.output(sessionInfo()), which = "right")), file.path(out,"Sesion.txt"))

source(file.path(out,"Resultados.R"), local=TRUE, encoding="UTF-8")
