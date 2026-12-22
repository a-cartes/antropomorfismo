# Antropomorfismo e intención de usar IA generativa para buscar información de salud

[Modelo principal](#modelo-principal-con-434-participantes) · [Resultados del IPMA](#importancia-y-desempeño-para-la-intención-de-uso-ipma) · [MICOM y análisis multigrupo](#micom-y-análisis-multigrupo-en-r) · [Reproducción](#informes-y-reproducción)

## Descripción de la muestra

Se revisaron por separado los valores atípicos, las respuestas repetitivas y la coherencia demográfica de cada encuesta. Se documentó la selección de los casos en la hoja `Trazabilidad`. Los resultados de esta página corresponden a la hoja `Ampliacion` del [consolidado de 434 respuestas](Integracion_E2_ADANCO.xlsx).

| Encuesta | E1 | E2 | E3 | E4 | E5 | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Participantes | 168 | 49 | 55 | 102 | 60 | **434** |

| Variable | Media | Desviación estándar | Mediana | Mínimo–máximo |
| --- | ---: | ---: | ---: | ---: |
| Edad (años) | 27,56 | 10,54 | 23 | 18–68 |
| Experiencia con IAGen (meses) | 20,39 | 11,37 | 20 | 0–60 |
| Educación formal declarada (años) | 13,83 | 3,95 | 14 | 1–25 |

La escolaridad se resume según lo declarado. De los 46 registros con 1 a 10 años, 35 corresponden a E4.

| Variable | Categoría | n | % de la muestra |
| --- | --- | ---: | ---: |
| Género | Mujer | 155 | 35,7 % |
| Género | Hombre | 273 | 62,9 % |
| Género | Prefiere no responder | 6 | 1,4 % |
| Actividad laboral | Solo estudia | 184 | 42,4 % |
| Actividad laboral | Solo trabaja | 124 | 28,6 % |
| Actividad laboral | Estudia y trabaja | 106 | 24,4 % |
| Actividad laboral | Desempleo | 8 | 1,8 % |
| Actividad laboral | Jubilación | 6 | 1,4 % |
| Actividad laboral | Otra | 6 | 1,4 % |

## Variables y codificación

Consulta las [preguntas del instrumento](#preguntas-del-instrumento) y los códigos de respuesta del [diccionario en Excel](Diccionario_datos.xlsx). La tabla documenta cómo se registraron las variables en origen y cómo se usaron en la base final de 434 casos.

| Variable | Qué mide | Tipo en origen | Registro y uso en la base final |
| --- | --- | --- | --- |
| `AP1`–`AP3` | Antropomorfismo percibido de la IAGen | Ítems ordinales Likert de 1 a 5 | Tres indicadores del constructo AP, con códigos 1–5. |
| `PEOU1`–`PEOU4` | Facilidad de uso percibida | Ítems ordinales Likert de 1 a 5 | Cuatro indicadores del constructo PEOU, con códigos 1–5. |
| `PE1`–`PE4` | Expectativa de desempeño al buscar información de salud | Ítems ordinales Likert de 1 a 5 | Cuatro indicadores del constructo PE, con códigos 1–5. |
| `BI1`–`BI4` | Intención de usar IAGen para buscar información de salud | Ítems ordinales Likert de 1 a 5 | Cuatro indicadores del constructo BI, con códigos 1–5. |
| `AGE` | Edad en años cumplidos | Cuantitativa discreta | Años, modelados como control continuo hacia BI. |
| `GenAI_EXP` | Experiencia con IAGen en meses | Cuantitativa discreta | Meses, modelados como control continuo hacia BI. |
| `EDU` | Años declarados de educación formal completada | Cuantitativa discreta | Años declarados, modelados como control continuo hacia BI. |
| `GEN` | Género declarado | Nominal, con etiquetas de texto o códigos según la encuesta | Nominal codificada como 0 = mujer, 1 = hombre y 2 = prefiere no responder. Variable de agrupación. |
| `OCC` | Situación laboral o de estudio | Nominal, con etiquetas de texto o códigos según la encuesta | Nominal codificada como 0 = estudia, 1 = trabaja, 2 = estudia y trabaja, 3 = desempleo, 4 = jubilación y 5 = otra. Variable de agrupación. |
| `Encuesta` | Encuesta de procedencia | Identificador del archivo de origen | Campo nominal incorporado al consolidar, con códigos 1–5 para E1–E5. Variable de agrupación. |
| Columnas `D_*` | Pertenencia a categorías de género y actividad laboral | Derivadas de `GEN` y `OCC` | Siete columnas binarias (1 indica pertenencia a la categoría). Para el análisis final por grupos se utilizaron directamente `GEN` y `OCC`. |

En E2 y E3, las etiquetas de género y actividad laboral se convirtieron a los códigos comunes. En E4, los códigos de género 1, 2 y 3 se convirtieron en 1, 0 y 2, respectivamente. A los códigos de actividad laboral de E4 se les restó una unidad. Estas operaciones armonizan las categorías y conservan su naturaleza nominal.

## Modelo principal con 434 participantes

El modelo explicó el **43,2 % de la variación en la intención de uso**. El antropomorfismo percibido se asoció indirectamente con esa intención a través de la facilidad de uso y la expectativa de desempeño (β = 0,3169, IC del 95 % de 0,2489 a 0,3939).

El modelo exploratorio conserva los 15 ítems, incluido AP3. Edad, experiencia con IAGen y educación formal se incorporan como controles de un solo indicador con rutas directas hacia BI. La especificación del [proyecto de ADANCO](modelo-antropomorfismo.cmq) se reprodujo en R con PLS consistente, ponderación factorial e intervalos percentiles obtenidos con 4.999 remuestras bootstrap.

| Hipótesis y relación | β | IC del 95 % |
| --- | ---: | ---: |
| H1. Antropomorfismo → Facilidad de uso | 0,4466 | 0,3435 a 0,5507 |
| H2. Antropomorfismo → Expectativa de desempeño | 0,2324 | 0,0842 a 0,3726 |
| H3. Facilidad de uso → Expectativa de desempeño | 0,4080 | 0,2837 a 0,5302 |
| H4. Facilidad de uso → Intención de uso | 0,2814 | 0,1560 a 0,4035 |
| H5. Expectativa de desempeño → Intención de uso | 0,4614 | 0,3512 a 0,5717 |

Los R² fueron **0,1995** para facilidad de uso, **0,3051** para expectativa de desempeño y **0,4324** para intención de uso. El **SRMR de 0,0408** queda bajo la referencia de **0,08** para el ajuste aproximado. Se usa como diagnóstico complementario a los coeficientes de las rutas y los R². [Hair et al. (2019)](https://doi.org/10.1108/EBR-11-2018-0203) y [Henseler et al. (2016)](https://doi.org/10.1108/IMDS-09-2015-0382).

![Modelo de ADANCO con AP3 y con edad, experiencia en IAGen y educación como controles de la intención de uso. El R² de BI es 0,432.](Imagen-modelo.png)

[Ampliar el modelo](Imagen-modelo.png) · [Base de 434 casos](ADANCO_434_Ampliacion.xlsx) · [Anexo de ajuste y controles](Anexo_AP3_y_controles.md)

## Importancia y desempeño para la intención de uso (IPMA)

La **facilidad de uso** y la **utilidad percibida** mostraron mayor importancia para la intención de uso (BI) que el antropomorfismo. La diferencia entre ambas fue de 0,027 (IC del 95 % de −0,118 a 0,171). Estos datos no permiten priorizar una sobre la otra.

El análisis de importancia y desempeño (IPMA) incluyó los 434 casos, AP3 y los tres controles hacia BI. El desempeño medio de BI fue de **73,74 puntos sobre 100**. La utilidad percibida (PE) corresponde al bloque PE1–PE4, denominado «expectativa de desempeño» en el modelo principal.

| Antecedente | Importancia | IC del 95 % de la importancia | Desempeño sobre 100 |
| --- | ---: | ---: | ---: |
| Facilidad de uso percibida (PEOU) | 0,466 | 0,375 a 0,562 | 73,84 |
| Utilidad percibida (PE) | 0,439 | 0,332 a 0,552 | 72,58 |
| Antropomorfismo percibido (AP) | 0,224 | 0,173 a 0,284 | 65,20 |

![Mapa IPMA con la facilidad de uso y la utilidad percibida por encima de las medias de importancia y desempeño, y el antropomorfismo por debajo de ambas.](IPMA_BI_434/Resultados/Mapa_IPMA_BI.jpg)

Las líneas del mapa indican la importancia media (0,376) y el desempeño medio (70,54) de los tres antecedentes. Ninguno combinó una importancia superior a la media con un desempeño inferior a la media. La importancia se estimó mediante efectos totales no estandarizados de un modelo auxiliar PLS en modo A. Las asociaciones son exploratorias y no permiten inferir causalidad.

[Código en R](IPMA_BI_434/IPMA.R) · [Mapa en PDF](IPMA_BI_434/Resultados/Mapa_IPMA_BI.pdf) · [Tablas en CSV](IPMA_BI_434/Resultados/Tablas/) · [Verificación de la ejecución](IPMA_BI_434/Resultados/Verificacion.txt)

<details>
<summary>Método, contrastes y guía de las 12 tablas del IPMA</summary>

En los [contrastes pareados](IPMA_BI_434/Resultados/Tablas/Diferencias_pareadas.csv), la diferencia de importancia entre PEOU y AP fue de 0,242 (IC del 95 % de 0,156 a 0,331) y entre PE y AP fue de 0,215 (IC del 95 % de 0,107 a 0,327).

1. **Modelo de referencia.** AP predice PEOU y PE. PEOU predice PE y BI. PE predice BI. La edad en años, la experiencia con IAGen en meses y la escolaridad en años entran como indicadores individuales solo en BI. El modelo principal no incluye una ruta directa AP → BI. Se conservan AP1, AP2 y AP3. Estimación PLSc, ponderación interna factorial, tolerancia de 10⁻⁶ y hasta 200 iteraciones, con el primer indicador de cada bloque como orientación. R² de BI = 0,4324. Los efectos de los controles se informan aparte.
2. **Mapa por puntuaciones.** La implementación de [doIPMA de cSEM](https://github.com/cran/cSEM/blob/0.7.1/R/postestimate_doIPMA.R#L72-L105) advierte que el cálculo directo con factores comunes puede ser poco fiable. Se utilizó una estimación auxiliar con los mismos bloques, casos, rutas y controles, tratados como compuestos PLS en modo A sin corrección de atenuación. Los pesos de los indicadores coinciden con los del PLSc dentro de la tolerancia numérica. Los coeficientes estructurales difieren entre estimadores. El R² auxiliar de BI (0,3373) corresponde únicamente al modelo de puntuaciones.
3. **Desempeño.** Los límites teóricos son 1 y 5. Se transformó cada respuesta de los cuatro bloques mediante 25 × (x − 1). Se usaron los [pesos desestandarizados y normalizados por bloque](https://github.com/cran/cSEM/blob/0.7.1/R/postestimate_getConstructScores.R). Para cada ítem, dividir su peso por su desviación estándar y dividir el resultado por la suma de esos cocientes en su bloque. El desempeño es la media de las puntuaciones ponderadas, expresada en puntos sobre 100. El valor de BI representa una puntuación media en la escala de 0 a 100. Los controles permanecen en sus unidades originales y fuera del gráfico y de sus referencias.
4. **Importancia.** El efecto total incluye todas las rutas desde el antecedente hasta BI. Para cada predictor X se multiplica el total estandarizado auxiliar por DE(puntuación BI) / DE(puntuación X). Se cotejó el resultado con la matriz de efectos totales, con `doIPMA()` y mediante regresiones sobre puntuaciones. Los efectos de PEOU incluyen su vía a través de PE, y AP interviene por tres vías indirectas. La importancia de cada indicador es el peso normalizado del ítem multiplicado por la importancia de su bloque. Se muestran los once ítems antecedentes. Los cuatro de BI forman la variable objetivo.
5. **Incertidumbre.** En cada especificación se reestimaron 4.999 remuestras de participantes con reemplazo mediante `resamplecSEMResults()`, semilla 20261219, sin cambio de signo, descartando soluciones inadmisibles. Se recalcularon los pesos, los totales y las puntuaciones en cada remuestra. Los IC usan percentiles del 2,5 y 97,5 % con el cuantil tipo 6 de R. Para comparar dos importancias se restaron dentro de cada réplica antes de calcular los cuantiles. Hubo 4.995 réplicas admisibles en PLSc y 4.999 en el modelo auxiliar.

**Cómo leer las tablas**

- [IPMA por constructo](IPMA_BI_434/Resultados/Tablas/IPMA_constructos.csv), [objetivo y referencias](IPMA_BI_434/Resultados/Tablas/Objetivo_BI.csv), [IPMA por indicador](IPMA_BI_434/Resultados/Tablas/IPMA_indicadores.csv) y [contrastes pareados](IPMA_BI_434/Resultados/Tablas/Diferencias_pareadas.csv). No mezclar las referencias del mapa de constructos con las de ítems.
- [Rutas PLSc](IPMA_BI_434/Resultados/Tablas/Rutas_PLSc.csv), [efectos totales PLSc](IPMA_BI_434/Resultados/Tablas/Totales_PLSc.csv), [tres vías indirectas de AP](IPMA_BI_434/Resultados/Tablas/Vias_AP_PLSc.csv) y [controles](IPMA_BI_434/Resultados/Tablas/Controles_PLSc.csv). Son los resultados del modelo principal.
- [Pesos y medias](IPMA_BI_434/Resultados/Tablas/Pesos_y_medias.csv), [efectos estandarizados auxiliares](IPMA_BI_434/Resultados/Tablas/Totales_auxiliares_PLS.csv) y [bootstrap](IPMA_BI_434/Resultados/Tablas/Bootstrap.csv).
- [Diagnóstico de escalas](IPMA_BI_434/Resultados/Tablas/Diagnostico_escalas.csv) reúne las comparaciones. La última estimación de importancia basada en PLSc y las desviaciones de puntuaciones proxy es solo un diagnóstico de orden. Por la advertencia sobre factores comunes se excluye del mapa y de la interpretación sustantiva.

La tabla de indicadores ayuda a revisar los ítems. PEOU3 presentó la mayor importancia puntual (0,132). AP3 registró el menor desempeño (60,25) y la menor importancia (0,053). El IPMA no constituye por sí mismo un criterio de eliminación de indicadores. La interpretación se limita a las respuestas incluidas y no resuelve las limitaciones de selección ni la discrepancia de ajuste exacto ya documentadas en el estudio.

**Referencia.** Ringle, C. M., y Sarstedt, M. (2016). [Gain more insight from your PLS-SEM results](https://doi.org/10.1108/IMDS-10-2015-0449). *Industrial Management & Data Systems, 116*(9), 1865–1886.

</details>

<details>
<summary>Cómo reproducir el IPMA en R</summary>

El cálculo se verificó con R 4.6.2 y [cSEM 0.7.1](https://github.com/cran/cSEM/tree/0.7.1). Si faltan los paquetes, ejecutar en R `install.packages(c("cSEM", "readxl"))`.

El único libro indispensable es [ADANCO_434_Ampliacion.xlsx](ADANCO_434_Ampliacion.xlsx), hoja `Ampliacion`, en la raíz del repositorio. El programa verifica la huella MD5, los rangos de los 15 ítems, la integridad de las tres covariables y la composición de la muestra (E1 168, E2 49, E3 55, E4 102 y E5 60). Si se conserva `Integracion_E2_ADANCO.xlsx`, se comprueba la igualdad de las 434 filas en los campos analíticos y el origen. Si existe `Revision_profesor_BI/Rutas_bootstrap_R.csv`, se cotejan las ocho rutas y el total indirecto de AP con sus intervalos. El script estima el modelo desde los datos, incluso cuando están disponibles esos archivos adicionales.

Desde la raíz del repositorio, ejecutar en la terminal

```sh
Rscript --vanilla IPMA_BI_434/IPMA.R
```

Desde la carpeta `IPMA_BI_434` también se puede ejecutar `Rscript --vanilla IPMA.R`. El mismo script genera las 12 tablas, el mapa en PDF y JPEG y el registro de verificación en [Resultados](IPMA_BI_434/Resultados/). Cada ejecución reemplaza los resultados anteriores.

</details>

## MICOM y análisis multigrupo en R

Se evaluó la invarianza composicional (paso 2 de MICOM) antes de comparar las cinco rutas mediante el MGA de Henseler. Estas comparaciones usaron los cuatro constructos del modelo original, sin controles continuos. Los denominadores de MICOM cuentan los contrastes por constructo y par.

| Comparación | n | MICOM, paso 2 | Resultado del MGA |
| --- | ---: | --- | --- |
| [Cinco encuestas de origen](MGA/README.md) | 434 | 40/40 en la ejecución final, 10 pares | Tres de 50 contrastes mostraron diferencias al 5 %. Dos se mantuvieron al repetir el remuestreo. |
| [Mujeres y hombres](MGA_demografico/README.md#resultados-por-género) | 428 | 4/4 | H2 fue mayor en hombres (p = 0,0033) y H3 fue mayor en mujeres (p < 0,001). |
| [Actividad laboral](MGA_demografico/README.md#resultados-por-actividad-laboral) | 414 | 11/12 | En los dos pares que cumplieron el paso 2 para los cuatro constructos, no se detectaron diferencias significativas. |

En el MICOM entre encuestas, el contraste de BI entre E2 y E3 quedó cerca del umbral del 5 %. El resultado global pasó de 39/40 con 9.999 permutaciones por par a 40/40 con 199.999 (p de BI de 0,0496 a 0,05106).

El MGA por encuesta detectó diferencias en H3 entre E1 y E2, y entre E1 y E4. Ambas se mantuvieron al repetir el remuestreo. H1 entre E1 y E4 quedó cerca del umbral. En el análisis laboral se omitió el MGA completo entre quienes solo estudian y quienes solo trabajan porque PE no cumplió el paso 2 (p = 0,0401).

## Limitaciones

- La prueba de ajuste exacto rechaza el modelo con los tres indicadores de AP. La carga de AP3 (0,5794) y la reducción del SRMR al retirarlo sugieren que este ítem contribuye al desajuste. Las diferencias de traducción o de contexto son explicaciones posibles. [Sensibilidad con y sin AP3](Anexo_AP3_y_controles.md#ajuste-bootstrap).
- En el grupo que estudia y trabaja, **2.533 de 9.999 remuestras (25,3 %)** fueron inadmisibles. Las comparaciones laborales se interpretan como exploratorias. En el MGA por encuesta, más de la mitad de las remuestras de E2 y E3 fueron inadmisibles.

## Preguntas del instrumento

Los ítems se respondieron en una escala Likert de **1 (Totalmente en desacuerdo)** a **5 (Totalmente de acuerdo)**. El [anexo del cuestionario](Anexo_cuestionario.md) reúne las cinco opciones con sus códigos, los 15 enunciados y las cinco preguntas de caracterización.

## Informes y reproducción

- [IPMA con BI como objetivo](#importancia-y-desempeño-para-la-intención-de-uso-ipma). El [script en R](IPMA_BI_434/IPMA.R) reproduce el mapa, las 12 tablas y el registro de verificación.
- [Anexo de ajuste y controles](Anexo_AP3_y_controles.md). Comparación con y sin AP3 y código en R.
- [MICOM entre las cinco encuestas](MICOM/README.md). Procedimiento, código en R, informe y tablas por par y constructo.
- [MGA por encuesta de origen](MGA/README.md). Coeficientes por grupo, 50 contrastes y diagnóstico de remuestreo.
- [MICOM y MGA por género y actividad laboral](MGA_demografico/README.md). Tablas completas y código en R.

Para consultar los informes HTML con sus gráficos y estilos, [descarga el repositorio](https://github.com/a-cartes/antropomorfismo/archive/refs/heads/main.zip), descomprímelo y abre los informes en el navegador.
