# Observatorio de Mortalidad Infantil

### Factores socioeconómicos y sanitarios · 2000–2018

Dashboard interactivo desarrollado en **R y Shiny** para explorar la mortalidad de menores de cinco años y su relación con factores económicos y sanitarios en distintos países.

> **Pregunta de análisis:** ¿En qué medida el ingreso por habitante, la cobertura de vacunación DPT3, el acceso a saneamiento básico y el gasto corriente en salud se relacionan con la mortalidad de menores de cinco años en los países analizados durante el periodo 2000–2018?

## Dashboard

- **Aplicación publicada:** [Agregar aquí el enlace cuando esté disponible]
- **Video de presentación:** [Agregar aquí el enlace al video]
- **Repositorio:** [Observatorio de Mortalidad Infantil en GitHub](https://github.com/Abarca-B9/Observatorio-mortalidad-infantil-gapminder)

## Vista previa

Agrega aquí una captura de la primera pestaña. Guarda la imagen en `docs/capturas/` y actualiza el nombre del archivo si es distinto.

![Pestaña Contexto del Observatorio de Mortalidad Infantil](docs/capturas/contexto.png)

## Secciones del dashboard

### 1. Contexto

Presenta un panorama general de la mortalidad infantil mediante indicadores resumidos, un mapa por país, la evolución por región y gráficos comparativos. Los filtros permiten seleccionar el periodo, la región y los países.

### 2. Relaciones

Explora la asociación entre la mortalidad de menores de cinco años y los factores incluidos en el análisis: ingreso por habitante, cobertura DPT3, saneamiento básico y gasto corriente en salud. Incluye gráficos de dispersión y herramientas para comparar las variables.

### 3. Evidencia econométrica

Compara especificaciones econométricas y presenta los coeficientes estimados, sus errores estándar e intervalos de confianza. La sección permite examinar modelos agrupados y modelos con efectos fijos de país y año.

Los resultados describen asociaciones estadísticas. **No deben interpretarse por sí solos como evidencia de causalidad.**

## Datos

La base analítica contiene **171 países** observados durante **19 años (2000–2018)**, para un total de **3.249 observaciones** en la muestra equilibrada.

Las variables analizadas son:

- Mortalidad de menores de cinco años, por cada 1.000 nacidos vivos.
- Ingreso por habitante.
- Cobertura de vacunación DPT3.
- Acceso a saneamiento básico.
- Gasto corriente en salud como porcentaje del PIB.

Los indicadores de mortalidad, ingreso, vacunación y saneamiento se obtuvieron de repositorios de datos de Gapminder. El indicador de gasto corriente en salud se obtuvo del Banco Mundial (WDI), indicador `SH.XPD.CHEX.GD.ZS`.

- [Documentación de datos de Gapminder](https://www.gapminder.org/data/documentation/)
- [Indicador de gasto corriente en salud del Banco Mundial](https://data.worldbank.org/indicator/SH.XPD.CHEX.GD.ZS)

La aplicación utiliza la base preparada `Dashboard_Shiny/Base_final.rds`. El script `PROYECTO.R` documenta la preparación de los datos.

## Estructura del repositorio

```text
Observatorio-mortalidad-infantil-gapminder/
├── Dashboard_Shiny/
│   ├── app.R
│   └── Base_final.rds
├── PROYECTO.R
├── docs/
│   └── capturas/
└── README.md
```

## Ejecutar la aplicación

1. Descarga o clona este repositorio.
2. Abre RStudio.
3. Abre `Dashboard_Shiny/app.R`.
4. Asegúrate de que `Base_final.rds` esté en la misma carpeta que `app.R`.
5. Instala los paquetes que aparecen al inicio de `app.R` si todavía no están instalados.
6. Ejecuta la aplicación con **Run App**.

## Alcance y limitaciones

- El análisis cubre los años 2000–2018.
- La muestra equilibrada facilita la comparación entre países a lo largo del periodo, pero limita el análisis a los países con datos completos para las variables incluidas.
- Las relaciones observadas son descriptivas o econométricas; no demuestran causalidad.
- Los resultados pueden variar según los filtros seleccionados y la especificación del modelo.

## Autoría

Proyecto académico para el curso **Herramientas Informáticas I** elaborado por:
1. **Abarca Silva, Brandon Enrique**
2. **Gersin Volf Beron Campos**
3. **Integrante 3**
4. **Integrante 4**
5. **Integrante 5**

## Licencia

[Indica aquí la licencia seleccionada para el proyecto, si corresponde.]
