# MICOM.R ejecuta este archivo después de guardar los resultados.
local({
  d <- read.csv(file.path(salida, "MICOM_detalle.csv"))
  pares <- unique(d$par)
  limites <- which(d$cumple != d$cumple_inicial)
  j <- which.min(d$p)
  k <- d[j, ]
  ok <- sum(vapply(split(d$cumple, d$par), all, logical(1)))
  f <- function(x, dec = 6) formatC(x, digits = dec, format = "f", decimal.mark = ",")
  entero <- function(x) format(x, big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)
  par_largo <- function(s) sub("-", " y ", s)
  fila <- function(celdas, clase = "") {
    paste0('<tr class="', clase, '"><td>', paste(celdas, collapse = "</td><td>"), "</td></tr>")
  }
  tabla <- function(titulos, filas) {
    paste0('<div class="tabla"><table><thead><tr><th scope="col">',
           paste(titulos, collapse = '</th><th scope="col">'), '</th></tr></thead><tbody>',
           paste(filas, collapse = "\n"), '</tbody></table></div>')
  }
  filas <- vapply(pares, function(par) {
    ix <- which(d$par == par)
    x <- d[ix, ]
    valores <- ifelse(ix %in% limites, paste0("<mark>", f(x$p), "</mark>"), f(x$p))
    fila(c(par_largo(par), paste(x$n_A[1], x$n_B[1], sep = " / "), valores,
           paste0(sum(x$cumple), "/", nrow(x))))
  }, character(1))
  filas2 <- vapply(seq_len(nrow(d)), function(i) {
    x <- d[i, ]
    fila(c(par_largo(x$par), x$constructo, f(x$c_observada, 9), f(x$P5, 9),
           f(x$p_inicial, 4), f(x$p), if (x$cumple) "Cumple" else "Revisar"),
         if (i %in% limites) "cambio" else if (i %% 4 == 1) "inicio" else "")
  }, character(1))
  titulo <- if (all(d$cumple)) "Los diez pares cumplen el paso 2" else
    sprintf("%d de %d pares cumplen el paso 2", ok, length(pares))
  lectura <- if (all(d$cumple)) paste(
    "Con la invarianza configural documentada en el paso 1, se pueden comparar los coeficientes",
    "estandarizados de las rutas con un análisis multigrupo (MGA) por encuesta.") else
    "Para comparar todas las rutas por MGA, revise los pares que no cumplen en los cuatro constructos."
  nota <- sprintf(paste0("El menor valor p corresponde a <b>%s entre %s</b>. ",
                 "En las primeras %s permutaciones, p = %s. Con las %s, <b>p = %s</b>. ",
                 "La correlación observada fue %s y el percentil 5 fue %s. ",
                 "El intervalo del 95 %% de Monte Carlo para la probabilidad de cola fue [%s, %s]."),
                 k$constructo, par_largo(k$par), entero(B0), f(k$p_inicial, 4), entero(B),
                 f(k$p), f(k$c_observada, 9), f(k$P5, 9), f(k$MC_inf), f(k$MC_sup))
  html <- c('<!doctype html><html lang="es"><head><meta charset="utf-8">',
    '<meta name="viewport" content="width=device-width,initial-scale=1">',
    '<title>MICOM · Invarianza composicional entre cinco encuestas</title>',
    '<style>
    *{box-sizing:border-box}body{background:#eef2f5;color:#183049;margin:0;font:16px/1.52 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}
    main{max-width:1040px;margin:36px auto}section{background:white;padding:42px 54px;margin:24px 0;border-top:5px solid #126b66}
    .meta,footer{font-size:.84em;color:#3e586b}.meta{letter-spacing:.09em;text-transform:uppercase;font-weight:700;color:#116963}
    h1,h2{letter-spacing:-.03em;line-height:1.17;margin:12px 0 8px}h1{font-size:2.1em}h2{font-size:1.4em}
    h3{font-size:1.05em;margin:22px 0 4px}p{margin:6px 0 13px}.tabla{overflow-x:auto}table{width:100%;border-collapse:collapse;font-size:.9em;font-variant-numeric:tabular-nums}
    th,td{text-align:right;padding:7px 9px;white-space:nowrap;border-bottom:1px solid #dfe6eb}th{background:#17374f;color:white}
    td:first-child,th:first-child{text-align:left}td:first-child{font-weight:600}tbody tr:nth-child(even){background:#f4f7f9}
    td:last-child{font-weight:700}aside{border-left:4px solid #c08314;background:#fff8e8;padding:12px 16px;margin:18px 0;font-size:.95em}
    mark,.cambio td{background:#ffe7ac;color:#452e06;font-weight:700}mark{padding:2px 4px}
    .inicio td{border-top:1.5px solid #91a8b8}footer{margin-top:17px;padding-top:12px;border-top:1px solid #cdd9df}
    a{color:#006561}.detalle td{padding:4px 9px}.detalle td:nth-child(2),.detalle th:nth-child(2){text-align:left}
    @media(max-width:760px){body{font-size:15px}main{margin:0}section{margin:0 0 12px;padding:24px 16px}h1{font-size:1.7em}}
    @page{size:A4;margin:14mm}
    @media print{body{background:white;font-size:10.5pt;line-height:1.34;-webkit-print-color-adjust:exact;print-color-adjust:exact}
    main,section{padding:0;margin:0}section{padding-top:9pt}section+section{break-before:page}.tabla{overflow:visible}
    h1{font-size:21pt}h3{margin:12pt 0 3pt}th,td{padding:4pt}aside{margin:10pt 0;padding:7pt 9pt}footer{margin-top:9pt}
    .detalle table{font-size:8.8pt;line-height:1.2}.detalle td{padding:1pt 4pt}tr{break-inside:avoid}.links{display:none}}
    </style></head><body><main><section>',
    '<div class="meta">IAGen y búsqueda de información de salud · MICOM · Paso 2</div>',
    paste0("<h1>", titulo, "</h1>"),
    sprintf("<p><b>%d de %d contrastes</b> respaldan la invarianza composicional. %s</p>",
            sum(d$cumple), nrow(d), lectura),
    paste0('<p><b>', sum(n), ' respuestas</b> · ', paste(names(n), n, sep = " = ", collapse = " · "), '</p>'),
    '<h3>Valores p por constructo y par de encuestas</h3>',
    tabla(c("Encuestas", "n por grupo", constructos, "Cumplen"), filas),
    paste0("<aside>", nota, " Este intervalo cuantifica únicamente la variación por las permutaciones.</aside>"),
    '<h3>Muestra y modelo</h3>',
    '<p>La hoja <b>Ampliacion</b> conserva 385 casos de E1, E3, E4 y E5 e incorpora 49 de la nueva E2. Los cinco grupos se definen por la columna <b>Encuesta</b>. Se usaron los mismos 15 ítems, incluido AP3, y cinco rutas en todos los grupos.</p>',
    '<p><b>Rutas</b> &nbsp; AP → PEOU &nbsp; · &nbsp; AP → PE &nbsp; · &nbsp; PEOU → PE &nbsp; · &nbsp; PEOU → BI &nbsp; · &nbsp; PE → BI</p>',
    '<p>El resultado se refiere a estos grupos de origen. No acredita igualdad de medias, varianzas o rutas, ni basta por sí solo para tratar todas las respuestas como una muestra homogénea.</p>',
    '<footer>Fuente metodológica · <a href="https://doi.org/10.1108/IMR-09-2014-0304">Henseler, Ringle y Sarstedt (2016)</a>, figura 2 y pp. 412–415. <span class="links"><a href="MICOM_pares.csv">Resumen CSV</a> · <a href="MICOM_detalle.csv">Detalle CSV</a></span></footer></section>',
    '<section class="detalle"><div class="meta">MICOM · Evidencia por contraste</div>',
    '<h2>Correlación observada y criterio de decisión</h2>',
    sprintf(paste0('<p>Se cumple el paso 2 cuando <i>c</i> observada es igual o superior al percentil 5 (P5) ',
                   'de las %s permutaciones por par. Los valores p son unilaterales. La decisión usa toda la precisión disponible.</p>'), entero(B)),
    tabla(c("Encuestas", "Constructo", "c observada", "P5 final", paste("p", entero(B0)), paste("p", entero(B)), "Paso 2"), filas2),
    sprintf('<footer>El primer corte cumplió en %d de %d contrastes. Se destaca cualquier cambio de decisión al completar la misma secuencia. PLS en modo A, esquema factorial, α = 0,05. Los pesos se reestimaron en cada permutación manteniendo los tamaños de ambos grupos.</footer>', sum(d$cumple_inicial), nrow(d)),
    '</section></main></body></html>')
  writeLines(enc2utf8(html), file.path(salida, "Informe_MICOM.html"), useBytes = TRUE)
})
