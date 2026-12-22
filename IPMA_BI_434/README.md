# Importancia y desempeño para la intención de uso

Análisis complementario del estudio chileno sobre el uso de inteligencia artificial generativa para buscar información de salud. El objetivo del mapa es la intención conductual de uso (BI). El modelo principal sigue siendo el PLSc reflectivo con AP3 y los tres controles hacia BI. No se filtraron ni imputaron casos en este paso.

## Resultados y archivos

- [Script principal en R](IPMA.R) y [recursos para generar el mapa y el informe](recursos/).
- [Informe editable en Word](Resultados/Informe_IPMA_BI.docx) con tabla, gráfico, interpretación, controles y especificación.
- [Mapa vectorial](Resultados/Mapa_IPMA_BI.pdf) y [figura a 360 ppp para el artículo](Resultados/Mapa_IPMA_BI.jpg).
- [Tablas en CSV](Resultados/Tablas) y [registro de verificaciones y versiones](Resultados/Verificacion.txt).

| Antecedente | Importancia en el IPMA | IC del 95 % | Desempeño sobre 100 | Efecto total estandarizado del PLSc |
|---|---:|---:|---:|---:|
| Facilidad de uso percibida (PEOU) | 0,466 | 0,375 a 0,562 | 73,84 | 0,470 |
| Utilidad percibida (PE) | 0,439 | 0,332 a 0,552 | 72,58 | 0,461 |
| Antropomorfismo percibido (AP) | 0,224 | 0,173 a 0,284 | 65,20 | 0,317 |

![Mapa de importancia y desempeño para BI. La facilidad de uso y la utilidad percibida se sitúan sobre ambas medias y el antropomorfismo, bajo ambas.](Resultados/Mapa_IPMA_BI.jpg)

El desempeño de BI fue de 73,74 puntos. La media de importancia fue de 0,376 y la de desempeño de 70,54, calculadas solo entre los tres antecedentes teóricos. Ninguno se situó simultáneamente por encima de la primera y por debajo de la segunda. Las líneas del gráfico sirven como referencias descriptivas para esta muestra.

La diferencia pareada de importancia entre PEOU y PE fue de 0,027 (IC del 95 % de −0,118 a 0,171). No hay evidencia suficiente para ordenar esas dos prioridades. Por separado, tanto PEOU como PE superaron a AP en importancia, con diferencias de 0,242 (0,156 a 0,331) y 0,215 (0,107 a 0,327). Son contrastes exploratorios individuales. Las estimaciones proceden de datos transversales y no representan el efecto causal de una intervención.

## Cómo reproducir el IPMA desde la raíz del repositorio

Se necesita R con cSEM y readxl. El cálculo se comprobó con R 4.6.2 y cSEM 0.7.1. Si faltan los paquetes, se pueden instalar en R con `install.packages(c("cSEM", "readxl"))`. Para reproducir con la misma versión de cSEM, consultar la [versión 0.7.1](https://github.com/cran/cSEM/tree/0.7.1). Para el Word se usa el ejecutable zip del sistema. Si no está disponible, instalar el paquete de R `zip`.

```sh
Rscript --vanilla IPMA_BI_434/IPMA.R
```

Desde la propia carpeta también se puede ejecutar `Rscript --vanilla IPMA.R`. Conservar la carpeta [recursos](recursos), que contiene el código de la figura, la plantilla y el generador del informe. La ejecución reemplaza las salidas generadas en `Resultados`. El resumen de este README corresponde a la ejecución verificada de la muestra fijada.

El único libro indispensable es [ADANCO_434_Ampliacion.xlsx](../ADANCO_434_Ampliacion.xlsx), hoja `Ampliacion`, en la raíz del repositorio. El programa verifica la huella MD5, los rangos de los 15 ítems, la integridad de las tres covariables y la composición de la muestra (E1 168, E2 49, E3 55, E4 102 y E5 60). Si se conserva `Integracion_E2_ADANCO.xlsx`, se comprueba la igualdad de las 434 filas en los campos analíticos y el origen. Si existe `Revision_profesor_BI/Rutas_bootstrap_R.csv`, se cotejan las ocho rutas y el total indirecto de AP con sus intervalos. El script estima el modelo desde los datos, incluso cuando están disponibles esos archivos adicionales.

## Decisiones metodológicas

1. **Modelo de referencia.** AP predice PEOU y PE. PEOU predice PE y BI. PE predice BI. La edad en años, la experiencia con IAGen en meses y la escolaridad en años entran como indicadores individuales solo en BI. El modelo principal no incluye una ruta directa AP → BI. Se conservan AP1, AP2 y AP3. Estimación PLSc, ponderación interna factorial, tolerancia de 10⁻⁶ y hasta 200 iteraciones, con el primer indicador de cada bloque como orientación. R² de BI = 0,4324. Los efectos de los controles se informan aparte.
2. **Mapa por puntuaciones.** La implementación de [doIPMA de cSEM](https://github.com/cran/cSEM/blob/0.7.1/R/postestimate_doIPMA.R#L72-L105) advierte que el cálculo directo con factores comunes puede ser poco fiable. Se utilizó una estimación auxiliar con los mismos bloques, casos, rutas y controles, tratados como compuestos PLS en modo A sin corrección de atenuación. Los pesos de los indicadores coinciden con los del PLSc dentro de la tolerancia numérica. Los coeficientes estructurales difieren entre estimadores. El R² auxiliar de BI (0,3373) corresponde únicamente al modelo de puntuaciones.
3. **Desempeño.** Los límites teóricos son 1 y 5. Se transformó cada respuesta de los cuatro bloques mediante 25 × (x − 1). Se usaron los [pesos desestandarizados y normalizados por bloque](https://github.com/cran/cSEM/blob/0.7.1/R/postestimate_getConstructScores.R). Para cada ítem, dividir su peso por su desviación estándar y dividir el resultado por la suma de esos cocientes en su bloque. El desempeño es la media de las puntuaciones ponderadas, expresada en puntos sobre 100. El valor 73,74 de BI no es un porcentaje de personas que usarán IAGen. Los controles permanecen en sus unidades originales y fuera del gráfico y de sus referencias.
4. **Importancia.** El efecto total incluye todas las rutas desde el antecedente hasta BI. Para cada predictor X se multiplica el total estandarizado auxiliar por DE(puntuación BI) / DE(puntuación X). Se cotejó el resultado con la matriz de efectos totales, con `doIPMA()` y mediante regresiones sobre puntuaciones. Los efectos de PEOU incluyen su vía a través de PE, y AP interviene por tres vías indirectas. La importancia de cada indicador es el peso normalizado del ítem multiplicado por la importancia de su bloque. Se muestran los once ítems antecedentes. Los cuatro de BI forman la variable objetivo.
5. **Incertidumbre.** En cada especificación se reestimaron 4.999 remuestras de participantes con reemplazo mediante `resamplecSEMResults()`, semilla 20261219, sin cambio de signo, descartando soluciones inadmisibles. Se recalcularon los pesos, los totales y las puntuaciones en cada remuestra. Los IC usan percentiles del 2,5 y 97,5 % con el cuantil tipo 6 de R. Para comparar dos importancias se restaron dentro de cada réplica antes de calcular los cuantiles. Hubo 4.995 réplicas admisibles en PLSc y 4.999 en el modelo auxiliar.

## Cómo leer las tablas

- [IPMA por constructo](Resultados/Tablas/IPMA_constructos.csv), [objetivo y referencias](Resultados/Tablas/Objetivo_BI.csv), [IPMA por indicador](Resultados/Tablas/IPMA_indicadores.csv) y [contrastes pareados](Resultados/Tablas/Diferencias_pareadas.csv). No mezclar las referencias del mapa de constructos con las de ítems.
- [Rutas PLSc](Resultados/Tablas/Rutas_PLSc.csv), [efectos totales PLSc](Resultados/Tablas/Totales_PLSc.csv), [tres vías indirectas de AP](Resultados/Tablas/Vias_AP_PLSc.csv) y [controles](Resultados/Tablas/Controles_PLSc.csv). Son los resultados del modelo principal.
- [Pesos y medias](Resultados/Tablas/Pesos_y_medias.csv), [efectos estandarizados auxiliares](Resultados/Tablas/Totales_auxiliares_PLS.csv) y [bootstrap](Resultados/Tablas/Bootstrap.csv).
- [Diagnóstico de escalas](Resultados/Tablas/Diagnostico_escalas.csv) reúne las comparaciones. La última estimación de importancia basada en PLSc y las desviaciones de puntuaciones proxy es solo un diagnóstico de orden. Por la advertencia sobre factores comunes se excluye del mapa y de la interpretación sustantiva.

La tabla de indicadores ayuda a revisar los ítems. PEOU3 presentó la mayor importancia puntual (0,132). AP3 registró el menor desempeño (60,25) y la menor importancia (0,053). El IPMA no constituye por sí mismo un criterio de eliminación de indicadores. La interpretación se limita a las respuestas incluidas y no resuelve las limitaciones de selección ni la discrepancia de ajuste exacto ya documentadas en el estudio.

**Referencia.** Ringle, C. M., y Sarstedt, M. (2016). [Gain more insight from your PLS-SEM results](https://doi.org/10.1108/IMDS-10-2015-0449). *Industrial Management & Data Systems, 116*(9), 1865–1886.
