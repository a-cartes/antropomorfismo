# Informe HTML autónomo generado desde Resultados.R
num <- function(x, k=3) formatC(x, digits=k, format="f", decimal.mark=",")
prob <- function(x) ifelse(x<0.001,"&lt; 0,001",num(x,4))
grupo <- function(x) unname(c(Mujer="Mujeres",Hombre="Hombres",Estudia="Solo estudia",
                              Trabaja="Solo trabaja",Ambas="Estudia y trabaja")[x])
tabla_html <- function(enc, filas, clases=rep("",nrow(filas))) {
  header <- paste0("<th scope='col'>",enc,"</th>",collapse="")
  body <- vapply(seq_len(nrow(filas)),function(j)
    paste0("<tr class='",clases[j],"'>",paste0("<td>",filas[j,],"</td>",collapse=""),"</tr>"),character(1))
  paste0("<div class='scroll'><table><thead><tr>",header,"</tr></thead><tbody>",
         paste(body,collapse="\n"),"</tbody></table></div>")
}
p <- function(...) paste0("<p>",paste0(...),"</p>")
titulo <- function(...) paste0("<h2>",paste0(...),"</h2>")
n_total <- sum(r$frecuencias$n[r$frecuencias$variable=="GEN"])
fmt <- function(x) format(x,big.mark=".",decimal.mark=",",scientific=FALSE,trim=TRUE)
cab <- "<!doctype html><html lang='es'><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'>
<title>Género y actividad laboral · MICOM y MGA</title>
<style>
*{box-sizing:border-box}body{margin:0;color:#203849;background:#f1f5f7;font:16px/1.5 -apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif}
main{max-width:1000px;margin:28px auto;padding:36px 46px;background:white;border-top:6px solid #087568}
h1{font-size:31px;line-height:1.15;margin:10px 0 18px;letter-spacing:-.6px;color:#13334d}
h2{font-size:21px;line-height:1.25;margin:29px 0 9px}h3{font-size:16px;margin:21px 0 6px}
header{color:#00665c;font-size:12px;letter-spacing:1.45px;font-weight:700;text-transform:uppercase}
p{margin:9px 0 13px}table{width:100%;border-collapse:collapse;font-size:14px;font-variant-numeric:tabular-nums}
th,td{white-space:nowrap;text-align:right;padding:7px 10px;border-bottom:1px solid #d8e2ea}
th{background:#163d58;color:white;font-weight:600}th:first-child,td:first-child{text-align:left}
tr.si{background:#e3f5ef;color:#004e46;font-weight:600}tr.revisar{background:#fff2db;color:#774600}
.scroll{overflow:auto;margin:6px 0 10px}aside{margin:16px 0;background:#f8f3e8;border-left:4px solid #c88522;padding:1px 14px}
section{break-inside:avoid}a{color:#00635d}.nota,footer{font-size:14px;color:#405b70}
summary{font-weight:600;cursor:pointer}details{margin:15px 0}footer{border-top:1px solid #d9e2e5;margin-top:20px;padding-top:10px}
@media(max-width:680px){main{margin:0;padding:20px 14px}h1{font-size:26px}}
@media print{@page{size:A4;margin:13mm}body{background:white;font-size:10pt}main{margin:0;padding:10px 0}
h1{font-size:21pt}h2{font-size:14pt;margin:15px 0 6px}h3{margin:10px 0 3px;font-size:11pt}
th,td{font-size:9pt;padding:3px 5px}th{color:#163d58;border-top:1px solid}p,.nota,footer{font-size:9pt;margin:6px 0}
.scroll{overflow:visible}table,h2,h3{break-inside:avoid}h2,h3{break-after:avoid}.hoja{break-before:page}}
</style><body><main><header>Antropomorfismo y búsqueda de información de salud con IAGen</header>
<h1>Comparación de las cinco relaciones por género y actividad laboral</h1>"
resumen <- tabla_html(c("Grupos","n A","n B","Paso 2","MGA del modelo completo"),
          cbind(paste(grupo(pares$A),"/",grupo(pares$B)),pares$n_A,pares$n_B,paste0(pares$aprobados,"/4"),
                ifelse(pares$apto, ifelse(pares$diferencias=="Ninguna","Sin diferencias detectadas",pares$diferencias),
                paste("Se omite por",pares$sin_invarianza))), ifelse(pares$apto,"","revisar"))
resultados <- unlist(lapply(which(pares$apto),function(j) {
  t <- tabla[tabla$par==j,]
  c("<section>",paste0("<h3>",grupo(pares$A[j])," frente a ",tolower(grupo(pares$B[j])),"</h3>"),
    tabla_html(c("Hipótesis y ruta","β A","β B","Δ A − B","p bilateral","p réplica"),
               cbind(paste(t$hipotesis,t$ruta),num(t$beta_A),num(t$beta_B),num(t$diferencia),
                     prob(t$p_bilateral),prob(t$p_replica)),
               ifelse(!t$estable,"revisar",ifelse(t$significativa,"si",""))),"</section>")
}))
detalle <- tabla_html(c("Par","Constructo","c observada","Percentil 5","p","Paso 2"),
   cbind(paste(grupo(micom$A),"/",grupo(micom$B)),micom$constructo,num(micom$c_observada,6),
         num(micom$P5,6),prob(micom$p),ifelse(micom$cumple,"Cumple","Revisar")),
   ifelse(micom$cumple,"","revisar"))
boot1 <- subset(diag_boot,serie=="principal")
boot2 <- subset(diag_boot,serie=="replica")
stopifnot(identical(boot1$grupo,boot2$grupo))
calidad <- tabla_html(c("Grupo","Participantes","Admisibles","Descartadas","Admisibles en la réplica"),
           cbind(grupo(boot1$grupo),boot1$n,fmt(boot1$admisibles),paste0(num(boot1$porcentaje_descartado,1)," %"),fmt(boot2$admisibles)))
hallazgos <- subset(tabla, significativa)
lectura <- vapply(seq_len(nrow(hallazgos)),function(i) {
  h <- hallazgos[i,]
  mayor <- if (h$beta_A > h$beta_B) h$A else h$B
  menor <- if (mayor == h$A) h$B else h$A
  paste0("<b>",h$hipotesis," (",h$ruta,")</b> tiene un coeficiente mayor en el grupo «",
         tolower(grupo(mayor)),"» que en el grupo «",tolower(grupo(menor)),"».")
},character(1))
nota <- if (all(tabla$estable)) "Las decisiones se mantienen al cambiar la semilla." else
        "Las filas ámbar indican cambios de decisión al cambiar la semilla."
maximo <- which.max(boot1$porcentaje_descartado)
cuerpo <- c(cab,
 p("Conservamos los 15 indicadores, incluido AP3, y las cinco rutas originales. Comparamos los grupos por separado, sin añadir los controles continuos del modelo ajustado de ADANCO."),
 p(paste(lectura,collapse=" ")),
 resumen,
 p("Cada fila corresponde a una comparación distinta. A es el primer grupo y B el segundo. Para el MGA completo requerimos que los cuatro constructos cumplan el paso 2 del MICOM."),
 titulo("Diferencias entre los coeficientes estandarizados"),
 "<p class='nota'>AP representa el antropomorfismo percibido, PEOU la facilidad de uso percibida, PE la expectativa de desempeño y BI la intención de uso. Los valores p contrastan la diferencia entre grupos para cada ruta.</p>",
 resultados,
 paste0("<p class='nota'>En verde se destacan las diferencias con p bilateral ≤ 0,05 en las dos series de remuestreo. ",nota," La réplica utiliza las mismas respuestas. No constituye una validación en otra muestra.</p>"),
 "<section class='hoja'>",titulo("Quiénes participaron en cada comparación"),
 p("La base conserva las ",n_total," respuestas. El contraste por género incluye a 428 personas. Seis eligieron no responder. El análisis de actividad laboral incluye a 414 personas en las tres categorías principales. Por su tamaño reducido, los grupos de desempleo (8), jubilación (6) y otra actividad (6) se describen por separado. Cada análisis tiene su propio criterio de inclusión."),
 p("Las distribuciones de género y actividad varían entre las cinco encuestas. Los resultados representan asociaciones sin ajuste por la encuesta de origen, la edad, la experiencia o la educación. No permiten atribuir las diferencias exclusivamente al género o a la actividad."),
 "</section>", titulo("MICOM por par de grupos"),
 p("<b>Paso 1.</b> Se mantuvieron los mismos indicadores, codificación, estructura y algoritmo. El código verificó los ítems y las dos variables de agrupación frente a las cinco fuentes, incluida la recodificación de E4. La equivalencia de la administración del cuestionario se respalda con el protocolo de campo."),
 p("<b>Paso 2.</b> Se comparó la correlación observada con el percentil 5 de ",fmt(r$P)," permutaciones por par, con PLS modo A y ponderación factorial. El criterio es c ≥ percentil 5. La fila en ámbar identifica el constructo que impide comparar el modelo completo."),
 detalle,titulo("Calidad del remuestreo"),
 p("Se estimó PLS consistente (PLSc) con ponderación factorial. Todas las estimaciones originales fueron admisibles. Cada grupo tuvo dos series de ",fmt(r$B)," remuestras con semillas distintas."),
 calidad,
 "<aside>",p("<b>Alcance exploratorio.</b> Se descartó el ",num(boot1$porcentaje_descartado[maximo],1),
 " % de las remuestras del grupo «",tolower(grupo(boot1$grupo[maximo])),
 "». Descartar soluciones inadmisibles puede introducir sesgo. Los ",nrow(tabla),
 " contrastes bilaterales son individuales, sin ajuste por comparaciones múltiples. No detectar diferencias no demuestra equivalencia entre grupos."),"</aside>",
 "<footer>Referencias metodológicas · <a href='https://doi.org/10.1108/IMR-09-2014-0304'>Henseler, Ringle y Sarstedt (2016)</a> · <a href='https://doi.org/10.1108/S1474-7979%282009%290000020014'>Henseler, Ringle y Sinkovics (2009)</a> · <a href='https://search.r-project.org/CRAN/refmans/cSEM/html/testMGD.html'>cSEM, testMGD</a></footer>",
 "</main></body></html>")
writeLines(enc2utf8(cuerpo), file.path(out,"Informe.html"), useBytes = TRUE)
