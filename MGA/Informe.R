# Resultados.R prepara las tablas y llama a este archivo.
local({
  num <- function(x, k = 3) formatC(x, format = "f", digits = k, decimal.mark = ",")
  porcentaje <- function(x) paste0(num(x, 2), " %")
  entero <- function(x) format(x, big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)
  ptxt <- function(x) ifelse(x < 0.0001, "&lt; 0,0001", num(x, 4))
  flecha <- function(x) gsub(" -> ", " → ", x, fixed = TRUE)
  par <- function(x) sub("-", "–", x, fixed = TRUE)
  fila <- function(x, clase = "") {
    paste0('<tr class="', clase, '"><td>', paste(x, collapse = "</td><td>"), "</td></tr>")
  }
  tabla <- function(titulos, filas) paste0(
    '<div class="tabla"><table><thead><tr><th scope="col">',
    paste(titulos, collapse = '</th><th scope="col">'), '</th></tr></thead><tbody>',
    paste(filas, collapse = "\n"), '</tbody></table></div>')
  filas <- function(x, fun) vapply(seq_len(nrow(x)), function(i) fun(x[i, ]), character(1))

  relevantes <- tab[tab$diferencia_05 | !tab$mismo_dictamen, ]
  relevantes <- relevantes[order(relevantes$p_bilateral), ]
  hallazgos <- filas(relevantes, function(x) fila(
    c(par(x$par), paste(x$hipotesis, flecha(x$ruta)), num(x$beta_A), num(x$beta_B),
      num(x$diferencia), ptxt(x$p_bilateral), ptxt(x$p_bilateral_replica)),
    if (x$mismo_dictamen) "si" else "limite"))
  matriz <- filas(resumen, function(x) {
    y <- tab[tab$par == x$par, ]
    pv <- ptxt(y$p_bilateral)
    valores <- ifelse(!y$mismo_dictamen, paste0('<mark class="limite">', pv, ' †</mark>'),
                     ifelse(y$diferencia_05, paste0('<mark class="si">', pv, ' *</mark>'), pv))
    fila(c(par(x$par), paste(x$n_A, x$n_B, sep = " / "), valores))
  })
  betas <- vapply(hip, function(h) {
    z <- coeficientes[coeficientes$hipotesis == h, ]
    fila(c(paste(h, flecha(z$ruta[1])), num(z$beta)))
  }, character(1))
  validez <- filas(calidad, function(x) fila(c(x$encuesta, x$n, entero(x$admisibles),
        entero(x$inadmisibles), porcentaje(x$porcentaje_inadmisible), entero(x$admisibles_replica)),
        if (x$porcentaje_inadmisible > 50) "limite" else ""))
  informe <- c('<!doctype html><html lang="es"><head><meta charset="utf-8">',
   '<meta name="viewport" content="width=device-width,initial-scale=1">',
   '<title>MGA de Henseler · Cinco encuestas sobre IAGen y salud</title>',
   '<style>
    *{box-sizing:border-box}body{margin:0;background:#edf2f5;color:#17324b;font:16px/1.5 system-ui,sans-serif}
    main{max-width:1040px;margin:28px auto}section{padding:36px 46px;margin-bottom:24px;background:white;border-top:5px solid #127269}
    h1,h2,h3{letter-spacing:-.025em;line-height:1.18;margin:14px 0 9px}h1{font-size:2em}h2{font-size:1.6em}h3{font-size:1.13em;margin-top:22px}
    p{margin:7px 0 12px}a{color:#066860}header{font-size:.8em;letter-spacing:.08em;text-transform:uppercase;color:#0e645e;font-weight:700}
    .tabla{overflow:auto}table{width:100%;border-collapse:collapse;white-space:nowrap;font-variant-numeric:tabular-nums;font-size:.9em}
    th,td{padding:7px 10px;text-align:right;border-bottom:1px solid #dae2e7}th{background:#183950;color:white}
    td:first-child,th:first-child{text-align:left}td:first-child{font-weight:650}
    tr:nth-child(even){background:#f3f7fa}mark{padding:2px 4px;border-radius:3px;font-weight:650}
    mark.si,tr.si td{background:#def3ee;color:#08544f}mark.limite,tr.limite td{background:#fff0cd;color:#654300}
    aside{background:#fff6e3;border-left:4px solid #ba8113;padding:12px 16px;margin:16px 0}
    footer{border-top:1px solid #cbd7de;padding-top:12px;margin-top:18px}.nota,footer{color:#425a6c;font-size:.87em}
    @media screen and (max-width:730px){main{margin:0}section{padding:22px 15px;margin-bottom:8px}body{font-size:15px}h1{font-size:1.62em}}
    @page{size:A4;margin:14mm}
    @media print{body{font-size:10.2pt;line-height:1.34;background:white;print-color-adjust:exact;-webkit-print-color-adjust:exact}
    main,section{margin:0;padding:0}section{padding-top:8pt}section+section{break-before:page}tr{break-inside:avoid}.tabla{overflow:visible}
    th,td{padding:4pt 5pt}h3{margin:11pt 0 5pt}p{margin:4pt 0 7pt}.links{display:none}footer,aside{margin-top:9pt}}
    </style></head><body><main><section>',
   '<header>Antropomorfismo e IAGen en salud · Análisis multigrupo de Henseler</header>',
   '<h1>Comparación de las cinco encuestas</h1>',
   sprintf('<p><b>%s respuestas</b> · 15 indicadores con AP3 · 5 rutas · 10 pares · 50 contrastes bilaterales.</p>', sum(r$n)),
   sprintf(paste0('<p>En la ejecución principal se detectaron <b>%d diferencias</b> al 5 %% entre los coeficientes de las encuestas. ',
                  '%d se mantuvieron por debajo del umbral al repetir el remuestreo con otras semillas.</p>'),
           sum(tab$diferencia_05), sum(tab$diferencia_05 & tab$mismo_dictamen)),
   '<h3>Comparaciones que requieren atención</h3>',
   tabla(c("Par A–B", "Ruta", "β A", "β B", "Δ A − B", "p principal", "p réplica"), hallazgos),
   '<p class="nota">Una diferencia negativa indica que el coeficiente es menor en la primera encuesta del par. La réplica usa los mismos participantes y otras semillas. No constituye una validación en una muestra independiente.</p>',
   if (setequal(paste(relevantes$par, relevantes$hipotesis), c("E1-E2 H3", "E1-E4 H3", "E1-E4 H1")) &&
       setequal(paste(tab$par[!tab$mismo_dictamen], tab$hipotesis[!tab$mismo_dictamen]), "E1-E4 H1"))
     paste0('<p><b>H3.</b> La facilidad de uso percibida se relacionó más estrechamente con la expectativa de desempeño en E2 y E4 que en E1. ',
            'La diferencia entre E1 y E2 merece especial cautela por la proporción de remuestras inadmisibles de E2.</p>',
            '<p><b>H1.</b> La comparación entre E1 y E4 para la relación entre antropomorfismo y facilidad de uso cambió de decisión al repetir el cálculo. Es un resultado limítrofe.</p>'),
   '<h3>Coeficientes estandarizados por encuesta</h3>',
   tabla(c("Ruta", names(r$n)), betas),
   '<p class="nota">AP corresponde a antropomorfismo, PEOU a facilidad de uso percibida, PE a expectativa de desempeño y BI a intención de usar IAGen para buscar información de salud. Los coeficientes describen asociaciones.</p>',
   '<aside><b>Alcance.</b> Los contrastes son exploratorios y se evaluaron individualmente al 5 %. No detectar una diferencia en los demás contrastes no establece equivalencia. El MGA no justifica por sí solo tratar las cinco encuestas como homogéneas.</aside>',
   '<footer>Fuente · Integracion_E2_ADANCO.xlsx, hoja Ampliacion, columna Encuesta. Los grupos se definen por la encuesta de origen. Se mantuvieron todos los casos y las cinco rutas originales, sin controles demográficos ni variables binarias de encuesta.</footer>',
   '</section><section><header>MGA de Henseler · Evidencia y diagnóstico</header>',
   '<h2>Valores p bilaterales de las 50 comparaciones</h2>',
   tabla(c("Par", "n por grupo", hip), matriz),
   '<p class="nota">* Diferencia al 5 % en ambas ejecuciones. † Cambio de decisión según la semilla. H1 a H5 siguen el orden de la tabla de coeficientes. Se usaron los valores sin redondear para decidir.</p>',
   '<h3>Admisibilidad del bootstrap</h3>',
   sprintf('<p>Los cinco modelos originales fueron admisibles. Cada serie generó %s remuestras con reemplazo por encuesta, conservando su tamaño original. Se excluyeron del cálculo las soluciones inadmisibles de cada serie.</p>', entero(r$B)),
   tabla(c("Grupo", "n", "Válidas", "Inadmisibles", "% inadmisibles", "Válidas réplica"), validez),
   '<p class="nota">El sombreado indica que más de la mitad de las remuestras fueron inadmisibles. Esta pérdida puede sesgar la distribución de los coeficientes. Cambiar la semilla no corrige ese problema. No se eliminaron participantes.</p>',
   '<h3>Método</h3>',
   '<p>Se utilizó PLSc con esquema factorial en R y la prueba no paramétrica de Henseler en <code>cSEM::testMGD</code>. El MICOM previo con PLS modo A apoyó el paso 2 en 40 de 40 contrastes. BI entre E2 y E3 quedó cerca del umbral (p = 0,05106). La comparación supone invarianza configural documentada.</p>',
   '<p>La probabilidad de Henseler se obtiene comparando los coeficientes bootstrap centrados por su sesgo. Para el contraste bilateral de cSEM se calcula p = 2 × mín(P, 1 − P). Se detecta una diferencia si p ≤ 0,05. No se hizo un contraste global de las cinco encuestas.</p>',
   '<footer><a href="https://doi.org/10.1108/S1474-7979(2009)0000020014">Henseler, Ringle y Sinkovics (2009)</a> · <a href="https://doi.org/10.1108/IMR-09-2014-0304">Henseler, Ringle y Sarstedt (2016)</a> · <a href="https://rdrr.io/cran/cSEM/src/R/postestimate_test_MGD.R">Implementación en cSEM</a>',
   '<p class="links"><a href="MGA_Henseler.csv">50 contrastes</a> · <a href="Coeficientes.csv">Coeficientes e intervalos</a> · <a href="Diagnostico.csv">Diagnóstico</a> · <a href="MGA.R">Código R</a></p></footer></section></main></body></html>')
  writeLines(enc2utf8(informe), file.path(out, "Informe_MGA.html"), useBytes = TRUE)
})
