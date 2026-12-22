# Anexo de ajuste y controles

Las dos especificaciones usan los mismos **434 casos**, las cinco rutas teóricas originales y tres controles de un solo indicador hacia intención de uso (BI). El modelo principal incluye AP3. Su exclusión se evaluó como análisis de sensibilidad.

## Ajuste bootstrap

Se estimó PLSc con ponderación factorial en R, mediante `cSEM`. Los percentiles HI95 y HI99 se calcularon con 4.999 intentos de bootstrap por especificación. La tabla presenta los resultados del **modelo estimado**.

| Versión | Índice | Observado | HI95 | HI99 |
| --- | --- | ---: | ---: | ---: |
| Con AP3 | SRMR | 0,0408 | 0,0362 | 0,0396 |
| Con AP3 | d_ULS | 0,2844 | 0,2239 | 0,2676 |
| Con AP3 | d_G | 0,1210 | 0,0925 | 0,1059 |
| Sin AP3 | SRMR | 0,0371 | 0,0354 | 0,0388 |
| Sin AP3 | d_ULS | 0,2109 | 0,1920 | 0,2306 |
| Sin AP3 | d_G | 0,0965 | 0,0793 | 0,0900 |

Quitar AP3 reduce el SRMR de **0,0408** a **0,0371**. En la versión sin AP3, el SRMR todavía supera su HI95 de **0,0354**. La carga de AP3 en el modelo principal es **0,5794**. Esta comparación documenta la sensibilidad del ajuste a ese indicador.

| Indicador | Con AP3 | Sin AP3 |
| --- | ---: | ---: |
| Ítems de antropomorfismo | 3 | 2 |
| Fiabilidad compuesta de AP (ρC) | 0,7607 | 0,7012 |
| R² de facilidad de uso | 0,1995 | 0,2052 |
| R² de expectativa de desempeño | 0,3051 | 0,3297 |
| R² de intención de uso | 0,4324 | 0,4329 |

## Controles hacia BI

Coeficientes estandarizados del modelo principal con AP3 e intervalos percentiles del 95 %.

| Control hacia intención de uso (BI) | β | IC del 95 % |
| --- | ---: | ---: |
| Edad en años | 0,0372 | −0,0511 a 0,1216 |
| Experiencia con IAGen en meses | 0,0062 | −0,0803 a 0,0934 |
| Educación formal en años | 0,0411 | −0,0470 a 0,1302 |

## Reproducción en R

Desde la raíz del repositorio, con los paquetes `readxl` y `cSEM` instalados, ejecutar:

```sh
Rscript --vanilla Revision_profesor_BI/Comparar.R
```

- [Ajuste bootstrap de los modelos estimado y saturado](Revision_profesor_BI/Ajuste_bootstrap_R.csv)
- [Rutas, controles y efectos indirectos de ambas especificaciones](Revision_profesor_BI/Rutas_bootstrap_R.csv)
- [Cargas, fiabilidad y R²](Revision_profesor_BI/Medicion_R.csv)
- [Registro de sesión](Revision_profesor_BI/Sesion_R.txt)

[Volver al modelo principal](README.md#modelo-principal-con-434-participantes)
