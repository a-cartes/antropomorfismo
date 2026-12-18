# Comprobación opcional desde Trabajo final: Rscript --vanilla MICOM/verificar.R
ubicacion <- function() {
  rutas <- unlist(lapply(sys.frames(), function(x) x$ofile))
  if (!length(rutas)) rutas <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
  if (!length(rutas)) return(if (file.exists("verificar.R")) getwd() else file.path(getwd(), "MICOM"))
  dirname(normalizePath(gsub("~+~", " ", tail(rutas, 1), fixed = TRUE)))
}
salida <- ubicacion()
raiz <- dirname(salida)
archivo <- file.path(raiz, "Integracion_E2_ADANCO.xlsx")
leer <- function(x, hoja) as.data.frame(readxl::read_excel(x, sheet = hoja))
d <- leer(archivo, "Ampliacion")
r <- leer(archivo, "Trazabilidad")
r <- r[!is.na(r$Ampliacion), ]
stopifnot(nrow(d) == nrow(r), !anyDuplicated(r$Clave), !anyDuplicated(r$Ampliacion),
          setequal(r$Ampliacion, seq_len(nrow(d)) + 1L))
r <- r[order(r$Ampliacion), ]
stopifnot(all(r$Encuesta == paste0("E", d$Encuesta)), all(d$Encuesta %in% 1:5))
items <- c(paste0("AP", 1:3), paste0("PEOU", 1:4), paste0("PE", 1:4), paste0("BI", 1:4))

comprobar <- function(i) {
  nombre <- if (i == 2) "Tomas_limpio.xlsx" else sprintf("Encuesta_E%d_limpia_trazable.xlsx", i)
  fuente <- file.path(raiz, paste("Encuesta parte", i), nombre)
  originales <- leer(fuente, "Datos")
  j <- which(d$Encuesta == i)
  k <- match(r[j, "ID fuente"], originales$ID)
  stopifnot(!anyNA(k), !anyDuplicated(k), !anyDuplicated(originales$ID))
  x <- as.matrix(d[j, items])
  y <- as.matrix(originales[k, items])
  stopifnot(all(x %in% 1:5), all(x == y))
  data.frame(encuesta = paste0("E", i), archivo = nombre, registros = length(j),
             items = ncol(x), celdas = length(x), diferencias = sum(x != y))
}
tabla <- do.call(rbind, lapply(1:5, comprobar))
print(tabla, row.names = FALSE)
write.csv(tabla, file.path(salida, "verificacion.csv"), row.names = FALSE)
