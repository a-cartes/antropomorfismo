# MICOM y análisis multigrupo por género y actividad laboral

[Código en R](Analisis.R) · [Resumen de pares](Comparaciones.csv) · [MICOM por constructo](MICOM_paso2.csv) · [MGA por ruta](MGA_Henseler.csv) · [Diagnóstico](Diagnostico.csv)

El análisis usa las 434 respuestas de la hoja Ampliacion y los 15 ítems del modelo original, incluido AP3. Compara las cinco relaciones estructurales en grupos definidos por género y, por separado, por actividad laboral. Es complementario al modelo de ADANCO que ajusta la facilidad de uso percibida por edad, experiencia y educación. Los coeficientes de cada grupo se estiman sin controles continuos ni ajuste por la encuesta de procedencia.

| Comparación | Muestra | Paso 2 | MGA de Henseler |
| --- | ---: | ---: | --- |
| Mujeres frente a hombres | 155 y 273 | 4/4 | Diferencias en H2 y H3 |
| Solo estudia frente a solo trabaja | 184 y 124 | 3/4 | Se omite el modelo completo porque PE no cumple |
| Solo estudia frente a estudia y trabaja | 184 y 106 | 4/4 | Sin diferencias detectadas |
| Solo trabaja frente a estudia y trabaja | 124 y 106 | 4/4 | Sin diferencias detectadas |

Seis personas prefirieron no declarar su género. La comparación laboral se limita a las tres categorías principales. Se conservaron los datos de desempleo (8), jubilación (6) y otra situación (6) en la descripción por su escaso tamaño. Las muestras de 428 y 414 se solapan. No deben sumarse. El [desglose por encuesta](Grupos.csv) muestra la diferente composición de los grupos.

## Resultados por género

El paso 2 se cumplió en los cuatro constructos. Dos de las cinco rutas mostraron diferencias estadísticamente significativas entre los grupos.

| Relación | β mujeres | β hombres | Diferencia mujeres − hombres | p bilateral |
| --- | ---: | ---: | ---: | ---: |
| H2. Antropomorfismo → expectativa de desempeño | −0,029 | 0,381 | −0,409 | 0,0033 |
| H3. Facilidad de uso → expectativa de desempeño | 0,680 | 0,275 | 0,405 | < 0,001 |

Las diferencias se calcularon antes de redondear los coeficientes. Cada valor p contrasta la diferencia entre grupos. Las decisiones se mantuvieron al repetir el remuestreo con otra semilla sobre la misma muestra.

## Resultados por actividad laboral

Al comparar a quienes solo estudian con quienes solo trabajan, la correlación observada para la expectativa de desempeño (PE) fue de 0,996229, inferior al percentil 5 de 0,996446 (p = 0,0401). Por ello se omitió el MGA del modelo completo para ese par. En las dos comparaciones con quienes estudian y trabajan no se detectaron diferencias significativas en las cinco rutas.

## Reproducción en R

[Descargar el proyecto completo](https://github.com/a-cartes/antropomorfismo/archive/refs/heads/main.zip) y descomprimirlo. Para ver el [informe HTML](Informe.html) sin ejecutar R, abrir `MGA_demografico/Informe.html` en el navegador desde la copia descargada.

Para repetir el análisis, abrir R en la carpeta raíz que contiene `Integracion_E2_ADANCO.xlsx`, `ADANCO_434_Ampliacion.xlsx` y las cinco carpetas de encuestas. Si faltan paquetes, instalarlos una vez.

```r
install.packages(c("readxl", "plspm", "cSEM"))
```

Para realizar el análisis completo, ejecutar en la terminal desde esa misma carpeta.

```sh
Rscript --vanilla MGA_demografico/Analisis.R
```

En RStudio también puede ejecutarse `source("MGA_demografico/Analisis.R", encoding = "UTF-8")`. En modo interactivo y Windows la ejecución es secuencial. El programa actualiza los archivos derivados únicamente en esta carpeta. Ver [versiones y huella de la base](Sesion.txt). Se recomienda utilizar las versiones registradas porque se emplean rutinas internas de plspm. El código contrasta sus pesos con la función pública plspm.fit.

Para reconstruir las tablas y el informe a partir de los coeficientes bootstrap guardados, sin volver a estimar los modelos, usar la siguiente alternativa.

```sh
Rscript --vanilla MGA_demografico/Resultados.R
```

## Decisiones e interpretación

- **Paso 1.** El código verifica los ítems y los códigos frente a las bases limpias y comprueba la coincidencia de la hoja Ampliacion con el archivo ADANCO_434_Ampliacion.xlsx. En E4 se verifica la conversión de GEN de 1, 2 y 3 a 1, 0 y 2, y de OCC restando una unidad. La misma medición y el mismo algoritmo se aplican a cada grupo. La equivalencia de las condiciones de recolección se debe documentar con el protocolo de campo.
- **Paso 2.** Para cada par se realizan 9.999 permutaciones con PLS modo A y esquema factorial, sin modificar las respuestas. La correlación observada debe alcanzar el percentil 5 de la distribución permutada. [MICOM_paso2.csv](MICOM_paso2.csv) contiene las 16 pruebas y los límites de incertidumbre de Monte Carlo de la probabilidad de cola. Permutaciones.rds guarda el resumen de los contrastes. Se omite el paso 3 para este propósito. Se exige la invarianza de los cuatro constructos para reportar el MGA de las cinco rutas como conjunto.
- **MGA.** Se usa PLSc con esquema factorial, tolerancia de 0,000001 y hasta 200 iteraciones. Cada grupo se remuestrea 9.999 veces por serie. La prueba de Henseler de cSEM compara los coeficientes estandarizados entre A y B. La diferencia es β de A menos β de B. La probabilidad de Henseler se transforma en un valor p bilateral mediante dos veces el menor de P y 1 − P. Se comprueba la decisión de cSEM mediante un segundo cálculo por rangos. Otra serie con nuevas semillas evalúa la estabilidad del cálculo sobre los mismos datos.
- **Limitaciones.** Los 15 contrastes individuales son exploratorios al 5 %, sin ajuste por multiplicidad. La proporción de remuestras descartadas por inadmisibilidad alcanza el 25,3 % en quienes estudian y trabajan. Esto puede sesgar los resultados. La estabilidad de las conclusiones entre semillas no elimina ese riesgo. No se interpretan las diferencias como efectos causales ni la ausencia de significación como equivalencia.

[Henseler, Ringle y Sarstedt (2016), MICOM](https://doi.org/10.1108/IMR-09-2014-0304) · [Henseler, Ringle y Sinkovics (2009), MGA](https://doi.org/10.1108/S1474-7979%282009%290000020014) · [Documentación de cSEM](https://search.r-project.org/CRAN/refmans/cSEM/html/testMGD.html)
