# Ejecutar desde Trabajo final con Rscript --vanilla Revision_profesor_BI/Comparar.R.
suppressPackageStartupMessages(library(cSEM))
carpeta <- "Revision_profesor_BI"
archivo <- "ADANCO_434_Ampliacion.xlsx"
huella <- unname(tools::md5sum(archivo))
stopifnot(dir.exists(carpeta), huella == "98979815a8c68be05d63eb76e1c94cd9")
d <- as.data.frame(readxl::read_excel(archivo, sheet = "Ampliacion"))
bloques <- list(AP = paste0("AP", 1:3), PEOU = paste0("PEOU", 1:4),
                PE = paste0("PE", 1:4), BI = paste0("BI", 1:4))
items <- unlist(bloques, use.names = FALSE)
controles <- c("AGE","GenAI_EXP","EDU")
stopifnot(nrow(d)==434L, all(as.matrix(d[items]) %in% 1:5), !anyNA(d[controles]))
orientacion <- vapply(bloques,function(b)b[1],"")
B <- 4999L
ajustar <- function(incluir_AP3) {
  b <- bloques
  if (!incluir_AP3) b$AP <- c("AP1","AP2")
  medicion <- vapply(names(b), function(k) paste(k,"=~",paste(b[[k]],collapse=" + ")), "")
  modelo <- paste(c("PEOU ~ AP","PE ~ AP + PEOU","BI ~ PEOU + PE + age + expIA + educ",
                    medicion,"age <~ AGE","expIA <~ GenAI_EXP","educ <~ EDU"),collapse="\n")
  variables <- c(unlist(b,use.names=FALSE),controles)
  fit <- csem(d[variables], modelo, .disattenuate=TRUE, .PLS_weight_scheme_inner="factorial",
           .dominant_indicators=orientacion,.iter_max=200L,.tolerance=1e-6)
  stopifnot(!any(verify(fit)))
  fit
}
ajustes <- list("Con AP3"=ajustar(TRUE),"Sin AP3"=ajustar(FALSE))
rutas <- c("PEOU ~ AP", "PE ~ AP", "PE ~ PEOU", "BI ~ PEOU", "BI ~ PE",
           "BI ~ age", "BI ~ expIA", "BI ~ educ")
etiquetas <- c("AP → PEOU","AP → PE","PEOU → PE","PEOU → BI","PE → BI",
              "Edad → BI","Experiencia → BI","Educación → BI","AP → BI indirecto total")
estimar_rutas <- function(nombre) {
  a <- ajustes[[nombre]]
  re <- resamplecSEMResults(a,.resample_method="bootstrap",.R=B,.seed=20261219L,
                            .handle_inadmissibles="drop",.sign_change_option="none")
  p <- re$Estimates$Estimates_resample$Estimates1$Path_estimates
  z <- rbind(p$Original[rutas],p$Resampled[,rutas])
  z <- cbind(z,z[,1]*z[,4]+z[,2]*z[,5]+z[,1]*z[,3]*z[,5])
  sims <- z[-1,,drop=FALSE]
  ic <- apply(sims, 2, quantile, c(.025,.975), type=6,names=FALSE)
  p_bil <- 2 * pnorm(-abs(z[1,]/apply(sims,2,sd)))
  data.frame(modelo=nombre, ruta=etiquetas, beta=unname(z[1,]), IC95_inf=unname(ic[1,]), IC95_sup=unname(ic[2,]),
             p_bilateral_normal=unname(p_bil), intentos=B, admisibles=nrow(sims))
}
ajuste_exacto <- function(nombre,saturado) {
  a <- ajustes[[nombre]]
  o <- testOMF(a,.R=B,.alpha=c(.05,.01),.seed=20261218L,.handle_inadmissibles="drop",.saturated=saturado)
  ix <- c("SRMR","dL","dG")
  data.frame(modelo=nombre, modelo_ajuste=if(saturado)"Saturado" else "Estimado",
             indice=c("SRMR","d_ULS","d_G"),valor=unname(o$Test_statistic[ix]),
             HI95=o$Critical_value[ix,2],HI99=o$Critical_value[ix,1],
             intentos=B,admisibles=o$Information$Number_admissibles)
}
medicion <- function(nombre) {
  a <- ajustes[[nombre]]
  cargas <- a$Estimates$Loading_estimates
  data.frame(modelo=nombre,R2_PEOU=unname(a$Estimates$R2["PEOU"]),R2_PE=unname(a$Estimates$R2["PE"]),
             R2_BI=unname(a$Estimates$R2["BI"]),rhoC_AP=unname(calculateRhoC(a)["AP"]),
             rhoA_AP=unname(a$Estimates$Reliabilities["AP"]),AVE_AP=unname(calculateAVE(a)["AP"]),
             AP1=unname(cargas["AP","AP1"]), AP2=unname(cargas["AP","AP2"]),
             AP3=if ("AP3" %in% colnames(cargas)) cargas["AP","AP3"] else NA_real_)
}
tareas <- expand.grid(modelo=names(ajustes),saturado=c(FALSE,TRUE),stringsAsFactors=FALSE)
hilos <- if(.Platform$OS.type=="windows" || interactive())1L else 6L
funciones <- c(lapply(seq_len(nrow(tareas)),function(i) function() ajuste_exacto(tareas$modelo[i],tareas$saturado[i])),
              lapply(names(ajustes),function(x) function() estimar_rutas(x)))
r <- parallel::mclapply(funciones,function(f) f(),mc.cores=hilos,mc.set.seed=FALSE)
stopifnot(all(vapply(r,is.data.frame,logical(1))))
a <- do.call(rbind,r[1:4])
p <- do.call(rbind,r[5:6])
m <- do.call(rbind,lapply(names(ajustes),medicion))
stopifnot(nrow(a)==12L,all(a$HI99>=a$HI95),nrow(p)==18L,
          round(m$AP3[1],3)==.579, round(m$R2_BI[1],3)==.432)
guardar <- function(x,f) write.csv(x,file.path(carpeta,f),row.names=FALSE,na="",fileEncoding="UTF-8")
guardar(a,"Ajuste_bootstrap_R.csv")
guardar(p,"Rutas_bootstrap_R.csv")
guardar(m,"Medicion_R.csv")
writeLines(c(paste("MD5",huella),capture.output(sessionInfo())),file.path(carpeta,"Sesion_R.txt"))
print(a,row.names=FALSE,digits=6)
print(p,row.names=FALSE,digits=6)
print(m,row.names=FALSE,digits=6)
