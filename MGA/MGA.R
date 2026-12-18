# Desde Trabajo final: Rscript --vanilla MGA/MGA.R
# install.packages(c("readxl", "cSEM"))
ubicacion <- function() {
  f <- unlist(lapply(sys.frames(), function(x) x$ofile))
  if (!length(f)) f <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
  if (!length(f) || tail(f, 1) == "-") {
    return(normalizePath(if (file.exists("MGA.R")) "." else "MGA"))
  }
  dirname(normalizePath(gsub("~+~", " ", tail(f, 1), fixed = TRUE)))
}
out <- ubicacion()
raiz <- dirname(out)
B <- 9999L
alfa <- 0.05
# Se mantienen las semillas de E1, E3, E4 y E5 de la revisión anterior.
semillas <- c(E1 = 20261217L, E2 = 20261221L, E3 = 20261218L, E4 = 20261219L, E5 = 20261220L)
base <- file.path(raiz, "Integracion_E2_ADANCO.xlsx")
f_micom <- file.path(raiz, "MICOM", "MICOM_detalle.csv")
huella <- unname(tools::md5sum(base))
registro <- readLines(file.path(raiz, "MICOM", "sesion.txt"), warn = FALSE)
if (!paste("MD5", huella) %in% registro) stop("Revise la base y repita MICOM antes de ejecutar el MGA.")
micom <- read.csv(f_micom)
pares <- combn(names(semillas), 2, simplify = FALSE)
codigos <- vapply(pares, paste, collapse = "-", FUN.VALUE = character(1))
esperados <- expand.grid(par = codigos, constructo = c("AP", "PEOU", "PE", "BI"))
stopifnot(nrow(micom) == 40L, !anyDuplicated(micom[c("par", "constructo")]),
          setequal(paste(micom$par, micom$constructo), paste(esperados$par, esperados$constructo)),
          all(micom$cumple), all(micom$c_observada >= micom$P5))
d <- as.data.frame(readxl::read_excel(base, sheet = "Ampliacion"))
items <- c(paste0("AP", 1:3), paste0("PEOU", 1:4), paste0("PE", 1:4), paste0("BI", 1:4))
grupos <- split(d[items], factor(paste0("E", d$Encuesta), levels = paste0("E", 1:5)))
rutas <- "PEOU ~ AP
PE ~ AP + PEOU
BI ~ PEOU + PE"
modelo <- paste(rutas, "
AP =~ AP1 + AP2 + AP3
PEOU =~ PEOU1 + PEOU2 + PEOU3 + PEOU4
PE =~ PE1 + PE2 + PE3 + PE4
BI =~ BI1 + BI2 + BI3 + BI4
")
estimar <- function(consistente) cSEM::csem(grupos, modelo,
  .disattenuate = consistente, .PLS_weight_scheme_inner = "factorial",
  .dominant_indicators = c(AP = "AP1", PEOU = "PEOU1", PE = "PE1", BI = "BI1"),
  .iter_max = 200L, .tolerance = 1e-6)
n <- vapply(grupos, nrow, integer(1))
stopifnot(nrow(d) == 434L, all(d$Encuesta %in% 1:5), all(n == c(168, 49, 55, 102, 60)),
          all(vapply(d[items], is.numeric, logical(1))), all(as.matrix(d[items]) %in% 1:5),
          all(vapply(grupos, function(x) all(vapply(x, sd, numeric(1)) > 0), logical(1))))
for (p in pares) {
  m <- micom[micom$par == paste(p, collapse = "-"), ]
  stopifnot(all(m$n_A == n[p[1]]), all(m$n_B == n[p[2]]))
}
print(n)
fit <- estimar(TRUE)
stopifnot(identical(names(fit), names(semillas)))
admisible <- !vapply(fit, function(x) any(cSEM::verify(x)), logical(1))
if (!all(admisible)) stop("Estimación original inadmisible en ", paste(names(fit)[!admisible], collapse = ", "))

# Remuestreo por encuesta. La segunda serie solo comprueba estabilidad numérica.
tareas <- expand.grid(grupo = names(grupos), serie = c("Principal", "Replica"), stringsAsFactors = FALSE)
tareas$semilla <- unname(semillas[tareas$grupo]) + ifelse(tareas$serie == "Principal", 0L, 1000L)
extraer <- function(obj) obj$Estimates$Estimates_resample$Estimates1$Path_estimates
remuestrear <- function(i) {
  t <- tareas[i, ]
  z <- cSEM::resamplecSEMResults(fit[[t$grupo]], .resample_method = "bootstrap",
        .R = B, .seed = t$semilla, .handle_inadmissibles = "drop", .sign_change_option = "none")
  info <- z$Information$Information_resample
  r <- extraer(z)
  stopifnot(info$Number_of_observations == n[t$grupo], info$Number_of_runs == B,
            nrow(r$Resampled) == info$Number_of_admissibles, nrow(r$Resampled) > 1L,
            all(is.finite(r$Resampled)), all(is.finite(r$Original)))
  message(t$serie, " ", t$grupo, " · ", nrow(r$Resampled), "/", B, " admisibles")
  if (t$serie == "Principal") z else r
}
nc <- if (interactive() || .Platform$OS.type == "windows") 1L else
  max(1L, min(10L, parallel::detectCores() - 2L), na.rm = TRUE)
b <- parallel::mclapply(seq_len(nrow(tareas)), remuestrear, mc.cores = nc, mc.set.seed = FALSE)
if (any(vapply(b, function(x) is.null(x) || inherits(x, "try-error"), logical(1))))
  stop("Remuestreo incompleto. Revise los mensajes de R.")
principal <- setNames(b[1:5], names(grupos))
replica <- setNames(b[6:10], names(grupos))
class(principal) <- c(class(fit), "cSEMResults_resampled")

# Prueba de Henseler sobre las cinco rutas, en las diez combinaciones por pares.
prueba <- cSEM::testMGD(principal, .approach_mgd = "Henseler",
                        .parameters_to_compare = rutas, .alpha = alfa,
                        .approach_p_adjust = "none", .verbose = FALSE)$Henseler
resultados <- list(n = n, B = B, alfa = alfa, md5 = huella, semillas = tareas,
  admisible = admisible, original = lapply(unclass(principal), extraer), replica = replica,
  probabilidad = prueba$P_value$none, conservar = prueba$Decision$none[[1]],
  R2 = lapply(fit, function(x) x$Estimates$R2),
  cargas = lapply(fit, function(x) x$Estimates$Loading_estimates))
saveRDS(resultados, file.path(out, "Remuestras.rds"))
writeLines(c(paste(basename(base), "· Ampliacion · MD5", huella),
             paste("MICOM_detalle.csv · MD5", tools::md5sum(f_micom)),
             paste("cSEM", packageVersion("cSEM"), "· readxl", packageVersion("readxl")),
             capture.output(sessionInfo())), file.path(out, "Sesion.txt"))
source(file.path(out, "Resultados.R"), local = TRUE, encoding = "UTF-8")
