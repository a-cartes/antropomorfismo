# Mapa para el artículo. Se dibuja en formato vectorial y en JPEG a 360 ppp.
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
