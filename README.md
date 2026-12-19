# Antropomorfismo e intención de usar IA generativa para buscar información de salud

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
| `AGE` | Edad en años cumplidos | Cuantitativa discreta | Años, modelados como covariable continua de PEOU. |
| `GenAI_EXP` | Experiencia con IAGen en meses | Cuantitativa discreta | Meses, modelados como covariable continua de PEOU. |
| `EDU` | Años declarados de educación formal completada | Cuantitativa discreta | Años declarados, modelados como covariable continua de PEOU. |
| `GEN` | Género declarado | Nominal, con etiquetas de texto o códigos según la encuesta | Nominal codificada como 0 = mujer, 1 = hombre y 2 = prefiere no responder. Variable de agrupación. |
| `OCC` | Situación laboral o de estudio | Nominal, con etiquetas de texto o códigos según la encuesta | Nominal codificada como 0 = estudia, 1 = trabaja, 2 = estudia y trabaja, 3 = desempleo, 4 = jubilación y 5 = otra. Variable de agrupación. |
| `Encuesta` | Encuesta de procedencia | Identificador del archivo de origen | Campo nominal incorporado al consolidar, con códigos 1–5 para E1–E5. Variable de agrupación. |
| Columnas `D_*` | Pertenencia a categorías de género y actividad laboral | Derivadas de `GEN` y `OCC` | Siete columnas binarias (1 indica pertenencia a la categoría). Para el análisis final por grupos se utilizaron directamente `GEN` y `OCC`. |

En E2 y E3, las etiquetas de género y actividad laboral se convirtieron a los códigos comunes. En E4, los códigos de género 1, 2 y 3 se convirtieron en 1, 0 y 2, respectivamente. A los códigos de actividad laboral de E4 se les restó una unidad. Estas operaciones armonizan las categorías y conservan su naturaleza nominal.

## Modelo principal en ADANCO

El modelo explicó el **42,9 % de la variación en la intención de uso**. El antropomorfismo percibido se asoció indirectamente con esa intención a través de la facilidad de uso y la expectativa de desempeño (β = 0,3210, IC del 95 % de 0,2525 a 0,3978).

Se estimó el modelo original con los 15 ítems, incluido AP3, mediante PLS consistente (PLSc), ponderación factorial y 4.999 remuestras bootstrap. Los tres controles continuos se incluyeron como predictores de PEOU.

| Hipótesis y relación | β | IC del 95 % | p bilateral |
| --- | ---: | --- | ---: |
| H1. Antropomorfismo → Facilidad de uso | 0,4522 | 0,3519 a 0,5550 | < 0,001 |
| H2. Antropomorfismo → Expectativa de desempeño | 0,2324 | 0,0882 a 0,3717 | 0,0011 |
| H3. Facilidad de uso → Expectativa de desempeño | 0,4081 | 0,2890 a 0,5322 | < 0,001 |
| H4. Facilidad de uso → Intención de uso | 0,2813 | 0,1533 a 0,4014 | < 0,001 |
| H5. Expectativa de desempeño → Intención de uso | 0,4647 | 0,3493 a 0,5795 | < 0,001 |

| Control hacia la facilidad de uso (PEOU) | β | IC del 95 % | p bilateral |
| --- | ---: | --- | ---: |
| Edad en años | 0,0779 | −0,0166 a 0,1686 | 0,1009 |
| Experiencia con IAGen en meses | 0,1062 | 0,0026 a 0,2023 | 0,0362 |
| Educación formal en años | −0,0021 | −0,0875 a 0,0869 | 0,9608 |

Los R² fueron **0,2118** para facilidad de uso, **0,3052** para expectativa de desempeño y **0,4289** para intención de uso. Los intervalos se calcularon con percentiles del bootstrap.

[Diagrama del modelo](Imagen-modelo.png) · [Proyecto de ADANCO](modelo-antropomorfismo.cmq) · [Base para ADANCO](ADANCO_434_Ampliacion.xlsx) · [Informe de ADANCO](result-antropomorfismo.html)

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

- El SRMR del modelo general fue **0,0408** y superó el percentil 95 del bootstrap (**0,0354**). La prueba rechazó el ajuste exacto al 5 %.
- En el grupo que estudia y trabaja, **2.533 de 9.999 remuestras (25,3 %)** fueron inadmisibles. Las comparaciones laborales se interpretan como exploratorias. En el MGA por encuesta, más de la mitad de las remuestras de E2 y E3 fueron inadmisibles.

## Preguntas del instrumento

Enunciados registrados en el diccionario de datos. Los 15 ítems de los constructos se respondieron en una escala Likert de 1 a 5.

### Ítems del modelo

| Ítem | Enunciado |
| --- | --- |
| `AP1` | Cuando uso IA generativa para buscar información de salud, la herramienta parece natural y no da una sensación de ser falsa o artificial |
| `AP2` | Cuando uso IA generativa para buscar información de salud, la herramienta parece ser consciente de lo que hace |
| `AP3` | Cuando uso IA generativa para buscar información de salud, la herramienta parece más humana y no da la sensación de ser una máquina |
| `PEOU1` | Aprender a usar IA generativa para buscar información de salud me resulta fácil |
| `PEOU2` | Me resulta fácil formular preguntas de salud a una herramienta de IA generativa |
| `PEOU3` | Interactuar con una herramienta de IA generativa para buscar información de salud es claro y comprensible |
| `PEOU4` | Me resulta sencillo obtener respuestas útiles de una herramienta de IA generativa sobre temas de salud |
| `PE1` | Usar IA generativa para buscar información de salud me ayuda a encontrar información de manera más eficiente |
| `PE2` | Usar IA generativa para buscar información de salud me ayuda a comprender mejor temas de salud |
| `PE3` | Usar IA generativa para buscar información de salud mejora mi capacidad para obtener información relevante |
| `PE4` | La IA generativa es útil cuando necesito información inicial sobre un tema de salud |
| `BI1` | Tengo intención de usar IA generativa para buscar información de salud en el futuro |
| `BI2` | Probablemente continuaré usando IA generativa para buscar información de salud |
| `BI3` | Consideraré usar IA generativa cuando necesite orientación informativa inicial sobre salud |
| `BI4` | Es probable que use IA generativa como apoyo para buscar información de salud cuando tenga dudas sobre un tema de salud |

### Preguntas de caracterización

| Variable | Pregunta |
| --- | --- |
| `AGE` | ¿Cuál es su edad en años cumplidos? |
| `GEN` | ¿Con qué género se identifica? |
| `GenAI_EXP` | ¿Cuánto tiempo de experiencia tiene en el uso de IAG (ChatGPT u otros) en meses? |
| `EDU` | ¿Cuál es número de años de educación formal (obligatoria y superior) que ha completado? |
| `OCC` | ¿Cuál es su situación principal actual? |

## Informes y reproducción

- [MICOM entre las cinco encuestas](MICOM/README.md). Procedimiento, código en R, informe y tablas por par y constructo.
- [MGA por encuesta de origen](MGA/README.md). Coeficientes por grupo, 50 contrastes y diagnóstico de remuestreo.
- [MICOM y MGA por género y actividad laboral](MGA_demografico/README.md). Tablas completas y código en R.

Para consultar los informes HTML con sus gráficos y estilos, [descarga el repositorio](https://github.com/a-cartes/antropomorfismo/archive/refs/heads/main.zip), descomprímelo y abre los informes en el navegador.
