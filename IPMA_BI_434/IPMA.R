# IPMA de intención de uso de IAGen para buscar información de salud
# Rscript --vanilla IPMA_BI_434/IPMA.R  (desde la raíz del repositorio)
# También desde IPMA_BI_434: Rscript --vanilla IPMA.R
# Requiere cSEM y readxl. La figura utiliza grDevices de R.
# El archivo de entrada se abre en modo de lectura. No se exportan datos individuales.
opciones <- options(digits=15, scipen=100, OutDec=".")
if (!requireNamespace("cSEM", quietly=TRUE) || !requireNamespace("readxl",quietly=TRUE))
  stop('Instale cSEM y readxl con install.packages(c("cSEM","readxl")).')
suppressPackageStartupMessages(library(cSEM))
if (as.character(packageVersion("cSEM"))!="0.7.1")
  warning("Cálculo de referencia validado con cSEM 0.7.1. Revise los controles de equivalencia.")
carpeta <- if (file.exists("ADANCO_434_Ampliacion.xlsx")) "IPMA_BI_434" else "."
raiz <- if (carpeta==".") ".." else "."
if(!file.exists(file.path(carpeta,"IPMA.R"))) stop("Sitúese en la raíz del repositorio o en IPMA_BI_434.")
destino <- file.path(carpeta,"Resultados")
dir.create(destino,showWarnings=FALSE)
B <- 4999L
semilla <- 20261219L
RNGkind("Mersenne-Twister","Inversion","Rejection")
set.seed(semilla)

# 1. Integridad y especificación. El MD5 identifica el archivo de la estimación original.
fuente <- file.path(raiz,"ADANCO_434_Ampliacion.xlsx")
hoja <- "Ampliacion"
huella <- unname(tools::md5sum(fuente))
stopifnot(huella=="98979815a8c68be05d63eb76e1c94cd9")
datos <- as.data.frame(readxl::read_excel(fuente,sheet=hoja))
bloques <- list(AP=paste0("AP",1:3),PEOU=paste0("PEOU",1:4),
                PE=paste0("PE",1:4),BI=paste0("BI",1:4))
items <- unlist(bloques,use.names=FALSE)
controles <- c(age="AGE",expIA="GenAI_EXP",educ="EDU")
pred <- c("AP","PEOU","PE")
variables <- c(items,unname(controles))
stopifnot(nrow(datos)==434L,all(datos$Encuesta %in% 1:5),
          all(tabulate(datos$Encuesta,5)==c(168,49,55,102,60)),
          all(vapply(datos[variables],is.numeric,logical(1))),
          all(as.matrix(datos[items]) %in% 1:5),
          all(is.finite(as.matrix(datos[variables]))),all(vapply(datos[variables],sd,0)>0))
# Si el libro de integración está disponible, se cotejan los 18 campos analíticos y el origen.
segundo <- file.path(raiz,"Integracion_E2_ADANCO.xlsx")
cotejo <- "Libro de integración no disponible. Se verificó la huella de la base ADANCO."
if(file.exists(segundo)){
  z <- as.data.frame(readxl::read_excel(segundo,sheet=hoja))
  v <- c(variables,"Encuesta")
  stopifnot(identical(datos[v],z[v]))
  cotejo <- "Los 18 campos analíticos y la encuesta de origen coinciden en las 434 filas de ambos Excel."
  rm(z)
}
original <- datos[variables]
escala <- original
# Límites teóricos 1 y 5. Las tres variables de control conservan su unidad.
escala[items] <- 25*(escala[items]-1)
# PLSc es la referencia. doIPMA desaconseja aplicar IPMA a factores comunes.
# En la corrida auxiliar se forman compuestos modo A con los mismos indicadores y vecinos.
estimar <- function(x,plsc=TRUE) {
  tipo <- if (plsc) "=~" else "<~"
  medicion <- vapply(names(bloques),function(k) paste(k,tipo,paste(bloques[[k]],collapse=" + ")),"")
  modelo <- paste(c("PEOU ~ AP","PE ~ AP + PEOU","BI ~ PEOU + PE + age + expIA + educ",
                    medicion,"age <~ AGE","expIA <~ GenAI_EXP","educ <~ EDU"),collapse="\n")
  orientacion <- vapply(bloques,function(b) b[1],"")
  m <- csem(x,modelo,.disattenuate=plsc,.PLS_weight_scheme_inner="factorial",
            .PLS_modes=if(plsc) NULL else setNames(rep("modeA",7),c(names(bloques),names(controles))),
            .dominant_indicators=orientacion,.iter_max=200L,.tolerance=1e-6)
  stopifnot(!any(verify(m)))
  m
}
principal <- estimar(original)
comp <- estimar(escala,FALSE)

w0 <- principal$Estimates$Weight_estimates
wc <- comp$Estimates$Weight_estimates[rownames(w0),colnames(w0)]
error_pesos <- max(abs(w0-wc))
stopifnot(error_pesos<1e-8,all(wc>=0),all(comp$Information$Model$construct_type=="Composite"),
          all(principal$Information$Model$construct_type[names(bloques)]=="Common factor"),
          all(abs(principal$Estimates$R2[c("PEOU","PE","BI")]-
                    c(.199460597140725,.305134154811620,.432364834216971))<1e-7),
          abs(principal$Estimates$Loading_estimates["AP","AP3"]-.579404103636651)<1e-7)

# 2. Medidas extraídas dentro de cada remuestra, con reestimación de pesos y rutas.
# Los tres caminos AP -> BI son indirectos. Todos los controles entran solo en BI.
origen <- c("AP","AP","PEOU","PEOU","PE",names(controles))
fin <- c("PEOU","PE","PE","BI","BI",rep("BI",3))
arcos <- paste(fin,"~",origen)
productos <- function(p) {
  c(solo_PEOU=p["PEOU","AP"]*p["BI","PEOU"],solo_PE=p["PE","AP"]*p["BI","PE"],
    secuencia=p["PEOU","AP"]*p["PE","PEOU"]*p["BI","PE"])
}
totales <- function(p) {
  c(AP=sum(productos(p)),PEOU=p["BI","PEOU"]+p["PE","PEOU"]*p["BI","PE"],
    PE=p["BI","PE"])
}
marcar <- function(x,prefijo) setNames(as.numeric(x),paste0(prefijo,names(x)))
medidas <- function(.object){
  p <- .object$Estimates$Path_estimates
  t <- totales(p)
  # Desestandariza y normaliza los pesos dentro del bloque.
  # Se recuperan los indicadores de esta remuestra en sus unidades de entrada.
  z <- .object$Information$Data
  w <- .object$Estimates$Weight_estimates[names(bloques),items,drop=FALSE]
  de <- attr(z,"scaled:scale")[items]
  centro <- attr(z,"scaled:center")[items]
  stopifnot(length(de)==15L,length(centro)==15L,all(de>0))
  wn <- sweep(w,2,de,"/")
  wn <- wn/rowSums(wn)
  x <- sweep(sweep(z[,items,drop=FALSE],2,de,"*"),2,centro,"+")
  # El PLSc usa los ítems originales 1-5. El cociente de DE no depende
  # del reescalado común. Sus puntajes solo sirven como referencia exploratoria.
  if(.object$Information$Model$construct_type["AP"]=="Common factor") x <- 25*(x-1)
  s <- x %*% t(wn)
  desv <- apply(s,2,sd)
  imp <- t*unname(desv["BI"])/desv[pred]
  perf <- colMeans(s)
  terminos <- unlist(bloques[pred],use.names=FALSE)
  peso <- colSums(wn[,terminos,drop=FALSE])
  ii <- peso*rep(unname(imp),lengths(bloques[pred]))
  c(marcar(t,"total_"),marcar(imp,"imp_"),marcar(perf,"perf_"),
    marcar(ii,"itemimp_"),marcar(colMeans(x[,terminos]),"itemperf_"),
    marcar(productos(p),"via_"),peso_min=min(colSums(wn)),R2_BI=unname(.object$Estimates$R2["BI"]))
}

# 3. Validación contra las funciones oficiales y la solución matricial de rutas.
ip <- cSEM::doIPMA(comp)
comprueba <- function(m){
  p <- m$Estimates$Path_estimates
  a <- diag(nrow(p))
  tot <- solve(a-p)-a
  dimnames(tot) <- dimnames(p)
  stopifnot(max(abs(tot["BI",pred]-totales(p)))<1e-10,
            p["BI","AP"]==0, all(p[c("PE","PEOU"),names(controles)]==0))
}
comprueba(principal)
comprueba(comp)
p0 <- medidas(principal)
c0 <- medidas(comp)
ante_items <- unlist(bloques[pred],use.names=FALSE)
e_imp <- max(abs(ip$Construct$Importance["BI",pred]-c0[paste0("imp_",pred)]))
e_perf <- max(abs(ip$Construct$Performance[names(bloques)]-c0[paste0("perf_",names(bloques))]))
stopifnot(e_imp<1e-8, e_perf<1e-8,
          max(abs(ip$Indicator$Importance["BI",ante_items]-c0[paste0("itemimp_",ante_items)]))<1e-8,
          max(abs(ip$Indicator$Performance[ante_items]-c0[paste0("itemperf_",ante_items)]))<1e-8,
          max(abs(p0[paste0("perf_",names(bloques))]-c0[paste0("perf_",names(bloques))]))<1e-8)
# Las ecuaciones OLS sobre puntuaciones sin estandarizar deben reproducir doIPMA.
sco <- as.data.frame(cSEM::getConstructScores(comp,.standardized=FALSE)$Construct_scores)
q <- coef(lm(BI~PEOU+PE+age+expIA+educ,data=sco))
r <- coef(lm(PE~AP+PEOU,data=sco))
u <- coef(lm(PEOU~AP,data=sco))
v <- c(u["AP"]*(q["PEOU"]+r["PEOU"]*q["PE"])+r["AP"]*q["PE"],
       q["PEOU"]+r["PEOU"]*q["PE"],q["PE"])
e_ols <- max(abs(unname(v)-unname(ip$Construct$Importance["BI",pred])))
stopifnot(e_ols<1e-7)

# 4. Misma semilla y regla de admisibilidad que Revision_profesor_BI/Comparar.R.
# IC por percentiles (cuantil tipo 6). Las comparaciones usan diferencias en la misma réplica.
remuestrear <- function(ajuste){
  x <- resamplecSEMResults(ajuste,.resample_method="bootstrap",.R=B,
       .seed=semilla,.handle_inadmissibles="drop",.sign_change_option="none",.user_funs=medidas)
  est <- x$Estimates$Estimates_resample$Estimates1
  mat <- cbind(est$User_fun$Resampled,est$Path_estimates$Resampled[,arcos,drop=FALSE])
  punto <- c(est$User_fun$Original,est$Path_estimates$Original[arcos])
  stopifnot(all(is.finite(mat)),all(is.finite(punto)),nrow(mat)>1L,
            identical(names(punto),colnames(mat)))
  list(estimacion=punto,sim=mat)
}
message("Reestimando PLSc y PLS modo A con ",B," intentos por especificación...")
n_hilos <- if(.Platform$OS.type=="windows" || interactive()) 1L else 2L
salidas <- parallel::mclapply(list(principal,comp),remuestrear,mc.cores=n_hilos,mc.set.seed=FALSE)
stopifnot(all(vapply(salidas,is.list,logical(1))))
PLSc <- salidas[[1]]
PLS <- salidas[[2]]
cat("Admisibles PLSc y PLS:",nrow(PLSc$sim),nrow(PLS$sim),"\n")
cat("Remuestras con peso negativo (PLSc y PLS):",sum(PLSc$sim[,"peso_min"]<0),sum(PLS$sim[,"peso_min"]<0),"\n")

# 5. Estadísticos e intervalos por modelo. Se exportan únicamente agregados.
ic <- function(x) unname(quantile(x,c(.025,.975),type=6))
extraer <- function(obj,k){
  limites <- vapply(k,function(j) ic(obj$sim[,j]),numeric(2))
  data.frame(Valor=unname(obj$estimacion[k]),LI95=unname(limites[1,]),LS95=unname(limites[2,]))
}
tripleta <- function(obj,k,prefijo) {
  z <- extraer(obj,k)
  names(z) <- paste0(prefijo,c("","_LI95","_LS95"))
  z
}
fmt <- function(x,k=3) formatC(as.numeric(x),format="f",digits=k,decimal.mark=",")
nombres <- c(AP="Antropomorfismo percibido",PEOU="Facilidad de uso percibida",
             PE="Utilidad percibida",BI="Intención conductual de uso")
orden <- c("PEOU","PE","AP")
ipma <- data.frame(Codigo=orden,Antecedente=unname(nombres[orden]),
          tripleta(PLS,paste0("imp_",orden),"Importancia"),
          tripleta(PLS,paste0("perf_",orden),"Desempeno"))
mx <- mean(ipma$Importancia)
my <- mean(ipma$Desempeno)
ipma$Importancia_relativa <- ifelse(ipma$Importancia>mx,"Sobre la media","Bajo la media")
ipma$Desempeno_relativo <- ifelse(ipma$Desempeno>my,"Sobre la media","Bajo la media")
stopifnot(abs(mx-.3759533)<1e-6,abs(my-70.5371452)<1e-6)
objetivo <- data.frame(Objetivo="BI",N=nrow(datos),tripleta(PLS,"perf_BI","Desempeno"),
          tripleta(PLSc,"R2_BI","R2_PLSc"),tripleta(PLS,"R2_BI","R2_auxiliar_PLS"),
          Media_importancia=mx,Media_desempeno=my)
efectos <- function(f){
  p <- f$estimacion
  directo <- c(p["BI ~ PEOU"],p["BI ~ PE"],0)
  total <- unname(p[paste0("total_",orden)])
  data.frame(Codigo=orden,Directo=unname(directo),Indirecto=total-unname(directo),
             tripleta(f,paste0("total_",orden),"Total_estandarizado"))
}
ef_principal <- efectos(PLSc)
ef_comp <- efectos(PLS)
# Solo para auditoría de escalas. No se usa el factor común como si fuese un compuesto.
contraste <- data.frame(Codigo=orden,Total_PLSc=ef_principal$Total_estandarizado,
          Total_compuestos=ef_comp$Total_estandarizado,IPMA_compuestos=ipma$Importancia,
          Aproximacion_PLSc_solo_diagnostico=unname(p0[paste0("imp_",orden)]),
          Desempeno=ipma$Desempeno)
pares <- combn(orden,2,simplify=FALSE)
comparar <- function(f,pref,etiqueta) {
  do.call(rbind,lapply(pares,function(par){
    k <- paste0(pref,par)
    intervalo <- ic(f$sim[,k[1]]-f$sim[,k[2]])
    data.frame(Medida=etiqueta,Contraste=paste(par,collapse=" - "),
               Diferencia=unname(f$estimacion[k[1]]-f$estimacion[k[2]]),
               LI95=intervalo[1],LS95=intervalo[2],Admisibles=nrow(f$sim))
  }))
}
diferencias <- rbind(comparar(PLS,"imp_","Importancia IPMA"),
                     comparar(PLS,"perf_","Desempeño IPMA"),
                     comparar(PLSc,"total_","Total estandarizado PLSc"))
estimaciones <- data.frame(Origen=origen,Destino=fin,extraer(PLSc,arcos))
tabla_controles <- data.frame(Indicador=unname(controles),Unidad=c("Años","Meses","Años"),
          Destino="BI",extraer(PLSc,arcos[6:8]))
vias <- data.frame(Recorrido=c("AP -> PEOU -> BI","AP -> PE -> BI","AP -> PEOU -> PE -> BI","Suma AP -> BI"),
          extraer(PLSc,c("via_solo_PEOU","via_solo_PE","via_secuencia","total_AP")))
stopifnot(abs(sum(vias$Valor[1:3])-vias$Valor[4])<1e-12)
pesos <- cSEM::getConstructScores(comp,.standardized=FALSE)$W_used
tabla_pesos <- data.frame(Bloque=rep(names(bloques),lengths(bloques)),Indicador=items,
          Peso_PLSc=unname(colSums(w0[,items])),Peso_PLS=unname(colSums(wc[,items])),
          Peso_normalizado=unname(colSums(pesos[,items])),
          Media_1_5=unname(colMeans(original[items])),
          Desempeno_0_100=unname(colMeans(escala[items])))
tabla_items <- data.frame(Bloque=rep(names(bloques[pred]),lengths(bloques[pred])),
          Indicador=ante_items,tripleta(PLS,paste0("itemimp_",ante_items),"Importancia"),
          tripleta(PLS,paste0("itemperf_",ante_items),"Desempeno"))
stopifnot(all(tapply(tabla_pesos$Peso_normalizado,tabla_pesos$Bloque,function(x)abs(sum(x)-1)<1e-9)),
          all(abs(tapply(tabla_items$Importancia,tabla_items$Bloque,sum)[orden]-ipma$Importancia)<1e-9))
tabla_items <- tabla_items[order(-tabla_items$Importancia),]
# Sin exportar las puntuaciones de ninguna persona.
adm <- data.frame(Modelo=c("PLSc principal","PLS modo A para IPMA"),Intentos=B,
     Admisibles=c(nrow(PLSc$sim),nrow(PLS$sim)),
     Con_peso_negativo_admisibles=c(sum(PLSc$sim[,"peso_min"]<0),sum(PLS$sim[,"peso_min"]<0)),
     Semilla=semilla)
adm$Inadmisibles <- B-adm$Admisibles
if(any(adm$Con_peso_negativo_admisibles>0))warning("Hay pesos negativos en el bootstrap. Revisar los intervalos.")
ref <- file.path(raiz,"Revision_profesor_BI","Rutas_bootstrap_R.csv")
testprev <- "Tabla PLSc anterior no disponible. Se verificaron R2 y carga de AP3."
if(file.exists(ref)){
  previo <- read.csv(ref,fileEncoding="UTF-8",stringsAsFactors=FALSE)
  previo <- subset(previo,modelo=="Con AP3")
  nuevo <- extraer(PLSc,c(arcos,"total_AP"))
  err <- max(abs(as.matrix(nuevo)-as.matrix(previo[,c("beta","IC95_inf","IC95_sup")])))
  stopifnot(nrow(previo)==9L,err<1e-7,all(previo$admisibles==nrow(PLSc$sim)))
  testprev <- paste("Máxima diferencia con las 9 estimaciones y sus límites PLSc de Comparar.R:",signif(err,4))
}
tablas <- list(IPMA_constructos=ipma,Objetivo_BI=objetivo,IPMA_indicadores=tabla_items,
               Diferencias_pareadas=diferencias,Totales_PLSc=ef_principal,Controles_PLSc=tabla_controles,
               Vias_AP_PLSc=vias,Rutas_PLSc=estimaciones,Pesos_y_medias=tabla_pesos,
               Diagnostico_escalas=contraste,Totales_auxiliares_PLS=ef_comp,Bootstrap=adm)
csv <- file.path(destino,"Tablas")
dir.create(csv,showWarnings=FALSE)
for (nm in names(tablas)) {
  write.csv(tablas[[nm]],file.path(csv,paste0(nm,".csv")),row.names=FALSE,fileEncoding="UTF-8")
}
comprobaciones <- c("IPMA con BI como objetivo. Verificación de la ejecución.",
     paste("Entrada:",basename(fuente),"| Hoja:",hoja,"| MD5:",huella),
     "E1, E2, E3, E4 y E5: 168, 49, 55, 102 y 60. Total: 434 casos completos.",
     cotejo,testprev,paste("Carga de AP3 en PLSc:",principal$Estimates$Loading_estimates["AP","AP3"]),
     paste("R2 PLSc PEOU, PE y BI:",paste(principal$Estimates$R2[c("PEOU","PE","BI")],collapse=", ")),
     paste("Máxima diferencia de pesos estandarizados PLSc y PLS modo A:",signif(error_pesos,5)),
     paste("Máximo error de importancia y desempeño respecto a doIPMA:",signif(e_imp,4),signif(e_perf,4)),
     paste("Máximo error frente a regresiones por puntuaciones (OLS):",signif(e_ols,4)),
     "Todos los pesos originales son positivos y se normalizaron por bloque.",
     "Se verificaron las 3 vías de AP y los efectos totales por inversión de matriz.",
     capture.output(print(adm,row.names=FALSE)),capture.output(sessionInfo()))
writeLines(enc2utf8(comprobaciones),file.path(destino,"Verificacion.txt"),useBytes=TRUE)
print(ipma[,1:8],digits=5,row.names=FALSE)
print(diferencias[1:3,],digits=5,row.names=FALSE)

# 6. Mapa de importancia y desempeño en PDF y JPEG a 360 ppp.
mapa <- function(){
  grid::grid.newpage()
  grid::pushViewport(grid::viewport(width=1,height=1))
  on.exit(grid::popViewport())
  tinta <- "#19364B"; tenue <- "#496273"
  texto <- function(x,y,s,n=10,color=tinta,h=.5,negrita=FALSE,ang=0){
    grid::grid.text(s,x,y,just=c(h,.5),rot=ang,
      gp=grid::gpar(fontfamily="sans",fontface=if(negrita) "bold" else "plain",col=color,fontsize=n))
  }
  linea <- function(x,y,z,r,color="#DCE6EA",ancho=0.85,tipo=1) {
    grid::grid.lines(c(x,z),c(y,r),gp=grid::gpar(col=color,lwd=ancho,lty=tipo,lineend="round"))
  }
  xx <- function(a) .112+.85*(a-.15)/.4
  yy <- function(b) .19+.763*(b-60)/20
  grid::grid.rect(gp=grid::gpar(fill="white",col=NA))
  grid::grid.rect(x=xx(mx),y=yy(60),width=xx(.55)-xx(mx),height=yy(my)-yy(60),
                  just=c("left","bottom"),gp=grid::gpar(fill="#F0F5F6",col=NA))
  for(k in seq(60,80,5)){
    linea(xx(.15),yy(k),xx(.55),yy(k))
    texto(.093,yy(k),k,9,tenue,1)
  }
  for(k in seq(.15,.55,.05)){
    linea(xx(k),yy(60),xx(k),yy(80),"#EBF0F2",.7)
    texto(xx(k),.145,fmt(k,2),9,tenue)
  }
  linea(xx(.15),yy(60),xx(.55),yy(60),"#8CA5B2",.9)
  linea(xx(.15),yy(60),xx(.15),yy(80),"#8CA5B2",.9)
  linea(xx(.15),yy(my),xx(.55),yy(my),"#708B97",1.1,"42")
  linea(xx(mx),yy(60),xx(mx),yy(80),"#708B97",1.1,"42")
  texto(.536,.053,"Importancia para la intención de uso (efecto total sin estandarizar)",10,tinta,.5,TRUE)
  texto(.029,.57,"Desempeño (0 a 100)",10,tinta,.5,TRUE,90)
  texto(xx(.462),yy(65.7),"Mayor importancia",9,tenue)
  texto(xx(.462),yy(64.2),"y menor desempeño",9,tenue)
  cols <- c(AP="#894C22",PE="#175486",PEOU="#006759")
  pintar <- function(codigo,x2,y2,etiqueta,h){
    a <- ipma[ipma$Codigo==codigo,]
    x <- xx(a$Importancia); y <- yy(a$Desempeno); col <- cols[[codigo]]
    if(h==.5) linea(x,y,xx(x2),yy(y2-2.25),col,1) else
      linea(x,y,xx(x2)+(if(h==1).009 else -.009),yy(y2),col,1)
    grid::grid.points(x=grid::unit(x,"npc"),y=grid::unit(y,"npc"),pch=c(AP=23,PE=22,PEOU=21)[[codigo]],
        size=grid::unit(4.0,"mm"),gp=grid::gpar(fill=col,col="white",lwd=1.2))
    texto(xx(x2),yy(y2),etiqueta,10,col,h,TRUE)
    texto(xx(x2),yy(y2-1.48),paste(fmt(a$Importancia,3),fmt(a$Desempeno,2),sep="   /   "),9,tinta,h)
  }
  pintar("PEOU",.466,78.12,"Facilidad de uso (PEOU)",.5)
  pintar("PE",.365,74.04,"Utilidad percibida (PE)",1)
  pintar("AP",.245,67.43,"Antropomorfismo (AP)",0)
}
dibujar <- function(tipo) {
  fichero <- file.path(destino,paste0("Mapa_IPMA_BI.",tipo))
  if(tipo=="pdf") {
    grDevices::pdf(fichero,width=7.5,height=3.83,onefile=FALSE,useDingbats=FALSE,
          family="Helvetica",title="Análisis de importancia y desempeño para BI")
  } else {
    grDevices::jpeg(fichero,width=7.5,height=3.83,units="in",res=360,quality=98,bg="white")
  }
  on.exit(grDevices::dev.off())
  mapa()
}
dibujar("pdf")
dibujar("jpg")

options(opciones)
message("Resultados guardados en ",normalizePath(destino))
