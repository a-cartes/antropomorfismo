# Análisis multigrupo de Henseler entre cinco encuestas

[Informe de resultados](Informe_MGA.html) · [Comparaciones](MGA_Henseler.csv) · [Resumen de pares](Resumen_pares.csv) · [Diagnóstico](Diagnostico.csv)

El análisis compara por pares los coeficientes estandarizados de las cinco rutas originales. La agrupación corresponde a la encuesta de procedencia. Se conservan las 434 respuestas de la hoja `Ampliacion` y los 15 indicadores, incluido AP3.

| Muestra | E1 | E2 | E3 | E4 | E5 | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Participantes | 168 | 49 | 55 | 102 | 60 | 434 |

## Lectura del resultado

Se detectaron diferencias en tres de los 50 contrastes bilaterales de la ejecución principal. Las dos comparaciones de H3 que se muestran abajo conservaron la decisión al cambiar las semillas. H1 quedó muy cerca del umbral. La segunda serie comprueba la estabilidad del cálculo sobre las mismas encuestas.

| Par | Ruta | β A | β B | Δ A − B | p bilateral | p de la réplica |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| E1–E2 | H3 · PEOU → PE | 0,228 | 0,833 | −0,605 | 0,000017 | 0,000408 |
| E1–E4 | H3 · PEOU → PE | 0,228 | 0,796 | −0,568 | 0,011922 | 0,013566 |
| E1–E4 | H1 · AP → PEOU | 0,411 | 0,655 | −0,244 | 0,049011 | 0,051352 |

Los resultados son exploratorios. Hay 50 contrastes individuales sin ajuste por multiplicidad. En E2 y E3 se excluyó del cálculo más de la mitad de las soluciones bootstrap por inadmisibilidad. Conservar solo las soluciones admisibles puede sesgar la distribución de los coeficientes. Esta advertencia afecta especialmente a las comparaciones que incluyen esos grupos, incluso si la decisión se mantiene al cambiar la semilla. Permanecen los 434 participantes.

## Ejecución

Conservar la estructura de `Trabajo final`. En R, instalar una vez las dependencias si faltan.

```r
install.packages(c("readxl", "cSEM"))
```

Desde una terminal en `Trabajo final`, ejecutar el siguiente comando.

```sh
Rscript --vanilla MGA/MGA.R
```

Desde RStudio con `Trabajo final` como directorio de trabajo, también se puede ejecutar `source("MGA/MGA.R", encoding = "UTF-8")`. En una sesión interactiva o en Windows la ejecución es secuencial. En macOS y Linux, Rscript puede ejecutar los diez remuestreos en paralelo. Para replicar las versiones del entorno, véase [Sesion.txt](Sesion.txt). Se usaron R 4.6.2, cSEM 0.7.1 y readxl 1.6.0.

El script verifica la huella del Excel frente a [la sesión de MICOM](../MICOM/sesion.txt), los tamaños de los grupos y los [40 contrastes del paso 2](../MICOM/MICOM_detalle.csv). Requiere esos archivos y [el consolidado](../Integracion_E2_ADANCO.xlsx). Si se modifica la base, se debe revisar y volver a estimar MICOM antes de interpretar el MGA. La equivalencia del instrumento y del tratamiento de datos del paso 1 se documenta con el protocolo de campo. El estudio de 385 casos no es una dependencia.

Para reconstruir únicamente las tablas y el informe a partir de los coeficientes guardados, ejecutar en R desde `Trabajo final`.

```r
out <- normalizePath("MGA")
source(file.path(out, "Resultados.R"), encoding = "UTF-8")
```

## Especificación y contraste

Se especificaron AP, PEOU, PE y BI como factores reflectivos. Se estimó PLS consistente con esquema factorial, indicadores dominantes AP1, PEOU1, PE1 y BI1, tolerancia de 10⁻⁶ y máximo de 200 iteraciones. Las rutas son AP → PEOU, AP → PE, PEOU → PE, PEOU → BI y PE → BI. Se estimó el mismo modelo sin controles en cada grupo.

El paso 2 previo usa los pesos de PLS modo A. El contraste de rutas usa PLSc, en línea con el modelo original de ADANCO. El [informe de MICOM](../MICOM/Informe_MICOM.html) describe la cercanía al umbral del constructo BI entre E2 y E3. Los pasos 1 y 2 permiten comparar coeficientes estandarizados entre grupos, según [Henseler, Ringle y Sarstedt (2016)](https://doi.org/10.1108/IMR-09-2014-0304).

Cada serie usa 9.999 remuestras con reemplazo dentro de cada encuesta. Se emplea la opción `drop` de [resamplecSEMResults](https://search.r-project.org/CRAN/refmans/cSEM/html/resamplecSEMResults.html). Los criterios de admisibilidad de cSEM incluyen convergencia, cargas y fiabilidades admisibles y matrices de covarianzas semidefinidas positivas. Las semillas de la réplica suman 1.000 a las de la serie principal.

Se aplicó el método de [Henseler, Ringle y Sinkovics (2009)](https://doi.org/10.1108/S1474-7979%282009%290000020014) mediante [testMGD](https://search.r-project.org/CRAN/refmans/cSEM/html/testMGD.html) con el argumento `.approach_mgd = "Henseler"`. Se contrasta la igualdad de cada ruta entre dos encuestas, sin imponer a priori cuál encuesta debe presentar el coeficiente mayor. Las hipótesis sustantivas de asociación positiva se distinguen de esta comparación entre encuestas.

- `probabilidad_Henseler` es la fracción de pares de coeficientes bootstrap centrados por sesgo para los que β de B supera a β de A, con medio punto en los empates. Se comparan todas las combinaciones entre las dos distribuciones admisibles.
- `p_bilateral` equivale a dos veces el menor de P y 1 − P. Se usa la [regla bilateral de cSEM](https://rdrr.io/cran/cSEM/src/R/postestimate_test_MGD.R) con α = 0,05 y límites 0,025 y 0,975 para P. El cálculo por rangos de `Resultados.R` debe reproducir las 50 probabilidades de cSEM con una diferencia inferior a 10⁻¹⁰ y coincidir en todas las decisiones antes de evaluar la réplica.
- `diferencia` corresponde a β A − β B. Los intervalos de [Coeficientes.csv](Coeficientes.csv) son percentiles bootstrap por grupo. Los valores p del MGA comparan los grupos. No evalúan si el coeficiente de una encuesta individual difiere de cero.

## Archivos complementarios

- [Cargas.csv](Cargas.csv) contiene las cargas de los 15 indicadores en cada encuesta.
- [Diagnostico.csv](Diagnostico.csv) detalla los tamaños, R², semillas y recuentos del remuestreo.
- [Remuestras.rds](Remuestras.rds) conserva los coeficientes bootstrap, R², cargas y probabilidades necesarios para rehacer las tablas sin exponer respuestas individuales.
- [MGA.R](MGA.R), [Resultados.R](Resultados.R) e [Informe.R](Informe.R) ejecutan el análisis, comprueban las probabilidades y generan el informe.
