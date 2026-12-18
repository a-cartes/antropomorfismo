# Antropomorfismo y uso de IAGen para buscar información de salud

## Modelo de ADANCO con 434 participantes

[Base de 434 respuestas](ADANCO_434_Ampliacion.xlsx) · [Proyecto editable](modelo-antropomorfismo.cmq) · [Diagrama](Imagen-modelo.png) · [Informe de ADANCO](result-antropomorfismo.html)

El proyecto contiene los 434 casos de la hoja `Ampliacion`. El Excel de importación tiene una sola hoja con las 28 columnas originales. Para consultar el informe con sus gráficos y estilos, [descargar el repositorio](https://github.com/a-cartes/antropomorfismo/archive/refs/heads/main.zip), descomprimirlo y abrir `result-antropomorfismo.html` en el navegador.

Se conservaron los 15 indicadores, incluido AP3. La edad en años, la experiencia con IAGen en meses y la educación formal en años se incluyeron como controles de la facilidad de uso percibida (PEOU). El informe corresponde a ADANCO 2.4.1, modo A consistente (PLSc), ponderación factorial, 4.999 remuestras bootstrap y semilla 0.

![Modelo con las cinco rutas principales y los tres controles hacia PEOU](Imagen-modelo.png)

| Variable explicada | R² |
| --- | ---: |
| Facilidad de uso percibida (PEOU) | 0,2118 |
| Expectativa de desempeño (PE) | 0,3052 |
| Intención de uso (BI) | 0,4289 |

El efecto indirecto total del antropomorfismo percibido (AP) sobre BI fue de 0,3210 (IC del 95 % de 0,2525 a 0,3978). El modelo estimado presenta un SRMR de 0,0408, superior al percentil 95 de 0,0354. Los resultados del modelo conjunto deben interpretarse junto con las diferencias entre encuestas descritas en el MGA.

## Análisis complementarios

Los análisis multigrupo (MGA) comparan las cinco rutas del modelo original con AP3. Se realizaron por separado para género, actividad laboral y encuesta de origen. El modelo de ADANCO incorpora los tres controles continuos en la ecuación de facilidad de uso percibida.

| Procedimiento | Estado |
| --- | --- |
| Modelo con controles continuos | Estimado con 434 casos y tres controles hacia PEOU. |
| [MICOM y MGA por género](MGA_demografico/README.md) | 428 participantes. Se detectaron diferencias en H2 y H3. |
| [MICOM y MGA por actividad laboral](MGA_demografico/Comparaciones.csv) | 414 participantes. Dos de los tres pares admitieron el MGA completo. En esos dos pares no se detectaron diferencias significativas. |
| Efectos indirectos | Estimados en 434 casos, con intervalos bootstrap para los tres recorridos y su suma. |

## MICOM y MGA por género y actividad laboral

[Resultados y reproducción en R](MGA_demografico/README.md) · [Código del análisis](MGA_demografico/Analisis.R) · [16 contrastes MICOM](MGA_demografico/MICOM_paso2.csv) · [15 contrastes MGA](MGA_demografico/MGA_Henseler.csv) · [Diagnóstico](MGA_demografico/Diagnostico.csv)

El paso 2 de MICOM se cumplió en los cuatro constructos al comparar mujeres y hombres. La asociación entre antropomorfismo y expectativa de desempeño (H2) fue mayor en hombres. La asociación entre facilidad de uso y expectativa de desempeño (H3) fue mayor en mujeres.

En la comparación entre quienes solo estudian y quienes solo trabajan, la expectativa de desempeño (PE) no cumplió el paso 2 (p = 0,0401). Se omitió el MGA completo de ese par. Los otros dos pares se analizaron con el grupo que estudia y trabaja. En este grupo se descartó el 25,3 % de las remuestras de la serie principal por inadmisibilidad. Los resultados son exploratorios.

## Análisis multigrupo de Henseler por encuesta de origen

El [MGA con 434 respuestas y AP3](MGA/README.md) compara cinco rutas entre los diez pares de encuestas. Se detectaron tres diferencias al 5 % en la ejecución principal. Dos se mantuvieron al cambiar las semillas. La comparación de H1 entre E1 y E4 quedó en el límite. En E2 y E3 más de la mitad de las remuestras fueron inadmisibles, por lo que se requiere cautela.

[Informe del MGA](MGA/Informe_MGA.html) · [50 contrastes](MGA/MGA_Henseler.csv) · [Código en R](MGA/MGA.R) · [Diagnóstico](MGA/Diagnostico.csv)

## MICOM por encuesta de origen

Estudio de antropomorfismo e intención de uso de IAGen para buscar información de salud. Se evalúa el paso 2 de MICOM para comparar encuestas de origen.

**Los 10 pares cumplen el paso 2 en los cuatro constructos (40 de 40 contrastes)** con 199.999 permutaciones por par. El caso más cercano al umbral fue BI entre E2 y E3. Su correlación de 0,998218212 supera por poco el percentil 5 de 0,998207088 (p = 0,051060).

Con las primeras 9.999 permutaciones se reproducen los 39 de 40 contrastes del cálculo inicial (BI de E2 frente a E3, p = 0,0496). La proximidad al umbral motivó aumentar la precisión. La ejecución final usa el mismo número de permutaciones para los diez pares, prolongando cada secuencia sin cambiar los datos. Conviene informar ambos valores.

[Informe para abrir en el navegador](MICOM/Informe_MICOM.html) · [Resumen de pares](MICOM/MICOM_pares.csv) · [Contrastes por constructo](MICOM/MICOM_detalle.csv)

## Muestra

[Integracion_E2_ADANCO.xlsx](Integracion_E2_ADANCO.xlsx), hoja `Ampliacion`. Se conservan las 385 respuestas anteriores y se añaden 49 de la E2 revisada. La hoja `Refiltrado` también tiene 434 casos, pero cambia un registro de E1. La hoja `Datos` contiene 438. El script lee únicamente `Ampliacion` para estimar el modelo. Las hojas de resultados previos no intervienen en el cálculo.

| Encuesta de origen | E1 | E2 | E3 | E4 | E5 | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Respuestas | 168 | 49 | 55 | 102 | 60 | **434** |

La variable `Encuesta` de la columna Z define los grupos. Se usan los 15 indicadores de A a O (AP1–AP3, PEOU1–PEOU4, PE1–PE4 y BI1–BI4). No se modifican respuestas ni se imputan datos. Las variables demográficas quedan fuera de esta comparación.

## Cómo reproducir el MICOM en R

Mantener la estructura de carpetas y el orden de las filas del Excel. El análisis se ejecutó con R 4.6.2, readxl 1.6.0 y plspm 0.6.0. Las versiones completas se encuentran en [sesion.txt](MICOM/sesion.txt). El cálculo reutiliza rutinas internas de plspm y verifica los pesos contra la función pública `plspm.fit` en los cinco grupos. Se recomienda usar la misma versión del paquete.

Instalar las dependencias una vez desde R si faltan.

```r
install.packages(c("readxl", "plspm"))
```

Ejecutar desde la carpeta `Trabajo final` en una terminal.

```sh
Rscript --vanilla MICOM/verificar.R
Rscript --vanilla MICOM/MICOM.R
```

También se puede ejecutar `source("MICOM/MICOM.R", encoding = "UTF-8")` desde R con esa carpeta como directorio de trabajo. En la consola interactiva y en Windows el cálculo es secuencial. En macOS y Linux, Rscript distribuye los pares entre los núcleos disponibles. Cada par tiene su propia semilla.

- [verificar.R](MICOM/verificar.R) contrasta la hoja `Trazabilidad` y los 15 ítems con las cinco bases limpias. Usa `Tomas_limpio.xlsx` para E2. Esta comprobación opcional escribe [verificacion.csv](MICOM/verificacion.csv) y no altera las bases.
- [MICOM.R](MICOM/MICOM.R) estima los pesos y ejecuta las permutaciones desde cero. Vuelve a generar los dos CSV de resultados y el registro de sesión. Al finalizar, llama a [informe.R](MICOM/informe.R) para regenerar el HTML. Los resultados se guardan en `MICOM/`.

## Modelo y criterio del MICOM

Se estiman las mismas cinco rutas en todos los grupos. AP predice PEOU y PE. PEOU predice PE y BI. PE predice BI. Se utiliza PLS en modo A con esquema factorial, indicadores estandarizados, tolerancia de 10⁻⁶ y un límite de 200 iteraciones.

Para cada par se aplican ambos conjuntos de pesos al mismo conjunto de indicadores estandarizados del par. La correlación entre las dos puntuaciones de cada constructo es *c*. Se permutan las etiquetas conservando los tamaños de los grupos y se vuelven a estimar los pesos en cada permutación. La semilla es `20261216 + 10 × i + j` para Ei y Ej con i menor que j.

El criterio es *c* observada ≥ percentil 5 de su distribución de permutación (cuantil tipo 6 de R, α = 0,05). Un par cumple cuando lo hacen los cuatro constructos. El valor p de cola inferior se calcula como (k + 1) / (B + 1), con k igual al número de correlaciones permutadas menores o iguales a la observada, con tolerancia numérica de 10⁻¹². Las columnas `MC_inf` y `MC_sup` cuantifican la incertidumbre de Monte Carlo mediante un intervalo binomial exacto del 95 %. Los resultados iniciales corresponden a las primeras 9.999 de las 199.999 permutaciones de cada par.

El paso 1 requiere documentar que los grupos comparten el instrumento, la codificación, el tratamiento de los datos y la especificación del modelo. La verificación de celdas permite rastrear los datos utilizados. La equivalencia de los procedimientos de recolección y depuración se revisa con el protocolo del estudio.

Con los pasos 1 y 2 se pueden comparar por MGA los coeficientes estandarizados de las rutas entre encuestas. El MICOM de este estudio se limita al paso 2. La invarianza parcial no acredita homogeneidad para agrupar las cinco encuestas. Véase [Henseler, Ringle y Sarstedt (2016), figura 2 y pp. 412–415](https://ris.utwente.nl/ws/portalfiles/portal/287320134/2016_IMR_Henseler_Ringle_Sarstedt.pdf#page=8).
