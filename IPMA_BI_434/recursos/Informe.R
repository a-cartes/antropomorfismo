# Se conserva una plantilla local y se rellenan los datos de cada ejecución.
# En Windows sin un ejecutable zip se puede instalar el paquete R 'zip'.
hacer_informe <- function(){
  salida <- normalizePath(destino,mustWork=TRUE)
  plantilla <- file.path(carpeta,"recursos","Plantilla_IPMA.docx")
  stopifnot(file.exists(plantilla))
  tmp <- tempfile("InformeIPMA")
  dir.create(tmp)
  on.exit(unlink(tmp,recursive=TRUE,force=TRUE),add=TRUE)
  utils::unzip(plantilla,exdir=tmp)
  f <- file.path(tmp,"word","document.xml")
  xml <- paste(readLines(f,encoding="UTF-8",warn=FALSE),collapse="\n")
  formaton <- function(x,n=3) sub("^-","−",fmt(x,n))
  serie <- function(clave,x,n=3) setNames(formaton(x,n),paste0(clave,seq_along(x)))
  cambios <- c(dif=formaton(diferencias$Diferencia[1]),dinf=formaton(diferencias$LI95[1]),
     dsup=formaton(diferencias$LS95[1]),serie("imp",ipma$Importancia),serie("li",ipma$Importancia_LI95),
     serie("ls",ipma$Importancia_LS95),serie("per",ipma$Desempeno,2),bi=formaton(objetivo$Desempeno,2),
     admA=format(nrow(PLS$sim),big.mark=".",decimal.mark=",",trim=TRUE),
     admP=format(nrow(PLSc$sim),big.mark=".",decimal.mark=",",trim=TRUE),
     mx=formaton(mx),my=formaton(my,2),rbi=formaton(objetivo$R2_PLSc*100,1),
     ap3=formaton(principal$Estimates$Loading_estimates["AP","AP3"]),
     serie("dir",ef_principal$Directo),serie("ind",ef_principal$Indirecto),
     serie("tot",ef_principal$Total_estandarizado),serie("tl",ef_principal$Total_estandarizado_LI95),
     serie("tu",ef_principal$Total_estandarizado_LS95),serie("v",vias$Valor),
     serie("cb",tabla_controles$Valor),serie("ci",tabla_controles$LI95),serie("cs",tabla_controles$LS95))
  for (k in names(cambios)) xml <- gsub(paste0("@",k,"@"),cambios[[k]],xml,fixed=TRUE)
  stopifnot(!grepl("@[A-Za-z0-9]+@",xml),
            diferencias$LI95[1]<0,diferencias$LS95[1]>0,
            all(ipma$Importancia[1:2]>mx),all(ipma$Desempeno[1:2]>my))
  writeLines(enc2utf8(xml),f,useBytes=TRUE)
  imagen <- list.files(file.path(tmp,"word","media"),full.names=TRUE)
  stopifnot(length(imagen)==1L,file.copy(file.path(salida,"Mapa_IPMA_BI.jpg"),imagen,overwrite=TRUE))
  anterior <- setwd(tmp)
  on.exit(setwd(anterior),add=TRUE,after=FALSE)
  comprimido <- tempfile("ipma",fileext=".zip")
  on.exit(unlink(comprimido),add=TRUE)
  elementos <- list.files(".",all.files=TRUE,recursive=TRUE,include.dirs=FALSE,no..=TRUE)
  if(nzchar(Sys.which("zip"))) {
    stopifnot(utils::zip(comprimido,elementos,flags="-qX")==0)
  } else if(requireNamespace("zip",quietly=TRUE)){
    zip::zip(comprimido,files=elementos,include_directories=FALSE,mode="mirror")
  } else {
    warning("Para generar también el Word, instale 'zip' y repita. Las tablas y figuras ya están calculadas.")
    return(invisible(FALSE))
  }
  stopifnot(all(c("_rels/.rels","[Content_Types].xml","word/document.xml") %in%
                  utils::unzip(comprimido,list=TRUE)$Name))
  stopifnot(file.copy(comprimido,file.path(salida,"Informe_IPMA_BI.docx"),overwrite=TRUE))
  invisible(TRUE)
}
hacer_informe()
