## =========== DASHBOARD SHINY ===========##
## =========== BASE GAPMINDER ===========##

# install.packages("shiny")
# install.packages("dplyr")
# install.packages("ggplot2")
# install.packages("scales")
# install.packages("plotly")
# install.packages("fixest")

library(shiny)
library(dplyr)
library(ggplot2)
library(scales)
library(plotly)
library(fixest)

# Le cargamos la base al app
Base_final <- readRDS("Base_final.rds")

# Regiones y años disponibles en la base
regiones <- sort(unique(na.omit(Base_final$region)))
anios <- range(Base_final$año, na.rm = TRUE)

# Colores para las regiones
colores_region <- c(
  "africa" = "#E87986",
  "americas" = "#347FAE",
  "asia" = "#4CB7C5",
  "europe" = "#9B7BD1",
  "oceania" = "#E99AB4"
)

tema_grafico <- theme_minimal(base_size = 10) +
  theme(
    plot.background = element_rect(fill = "white", color = NA),
    panel.background = element_rect(fill = "#fbfdff", color = NA),
    panel.grid.major = element_line(color = "#dce6f1", linewidth = 0.35),
    panel.grid.minor = element_line(color = "#edf2f8", linewidth = 0.25),
    axis.title = element_text(color = "#18345f"),
    axis.text = element_text(color = "#324968"),
    legend.title = element_text(color = "#18345f", face = "bold"),
    legend.text = element_text(color = "#324968")
  )

ui <- fluidPage(
  
  tags$head(
    tags$style(HTML("
      body {
  background-color: #f5f8fc;
  color: #102a56;
  font-family: Arial, sans-serif;
}

.encabezado {
  position: relative;
  overflow: hidden;
  background:
    radial-gradient(ellipse at 92% 120%, #b9d3eb 0%, transparent 33%),
    linear-gradient(105deg, #ffffff 0%, #edf4fb 62%, #d8e7f5 100%);
  color: #102a56;
  padding: 14px 24px;
  margin: -15px -15px 18px -15px;
  border-bottom: 1px solid #cbd9e9;
}

.encabezado h1 {
  font-size: 28px;
  font-weight: bold;
  margin: 0;
  color: #102a56;
}

.encabezado p {
  font-size: 16px;
  margin: 4px 0 0 0;
  color: #29466e;
}

.panel-filtros {
  background: linear-gradient(180deg, #e8eff8 0%, #f5f8fc 100%);
  border: 1px solid #d2deec;
  border-radius: 14px;
  padding: 16px;
}

.well {
  background-color: #f2f6fb;
  border: 1px solid #d6e0ec;
  box-shadow: none;
}

.tarjeta {
  min-height: 125px;
  padding: 15px;
  margin-bottom: 14px;
  border: 1px solid #dce6f1;
  border-radius: 16px;
  background: linear-gradient(135deg, #f4f8fd 0%, #e5effa 100%);
  display: flex;
  align-items: center;
  gap: 14px;
  box-shadow: 0 2px 7px rgba(16, 42, 86, 0.06);
}

.tarjeta-icono {
  width: 48px;
  height: 48px;
  min-width: 48px;
  border-radius: 50%;
  background: #d9eafb;
  color: #245b91;
  font-size: 25px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.icono-mortalidad {
  background: #f9e2e7;
  color: #df7180;
}

.tarjeta-texto {
  flex: 1;
}

.tarjeta-titulo {
  color: #18345f;
  font-size: 14px;
  font-weight: bold;
  margin-bottom: 4px;
}

.tarjeta-numero {
  color: #102a56;
  font-size: 27px;
  font-weight: bold;
  line-height: 1.1;
}

.tarjeta-nota {
  color: #596b82;
  font-size: 11px;
  margin-top: 5px;
}

.panel-grafico {
  background: #ffffff;
  border: 1px solid #d3dfed;
  border-radius: 15px;
  padding: 14px 16px 10px 16px;
  margin-bottom: 16px;
  box-shadow: 0 2px 7px rgba(16, 42, 86, 0.06);
}

.titulo-panel {
  color: #102a56;
  font-size: 17px;
  font-weight: bold;
  background: linear-gradient(90deg, #e5edf8 0%, #f1f5fb 100%);
  border-radius: 9px;
  padding: 8px 10px;
  margin: -5px -7px 12px -7px;
}

.nota {
  color: #586a80;
  font-size: 12px;
  margin: 8px 2px 16px 2px;
}

.nav-tabs {
  border-bottom: 2px solid #d5e0ee;
}

.nav-tabs > li > a {
  font-weight: bold;
  color: #17345f;
  border-radius: 12px 12px 0 0;
}

.nav-tabs > li > a:hover {
  background: #edf3fa;
  border-color: #d5e0ee;
}

.nav-tabs > li.active > a,
.nav-tabs > li.active > a:hover,
.nav-tabs > li.active > a:focus {
  background: #e87986;
  color: white;
  border: 1px solid #e87986;
}
    "))
  ),
  
  div(
    class = "encabezado",
    h1("OBSERVATORIO DE MORTALIDAD INFANTIL"),
    p("Factores socioeconómicos y sanitarios · 2000–2018")
  ),
  
  sidebarLayout(
    
    sidebarPanel(
      width = 2,
      
      div(
        class = "panel-filtros",
        h4("Filtros del análisis"),
        
        sliderInput(
          inputId = "periodo",
          label = "Periodo de análisis",
          min = anios[1],
          max = anios[2],
          value = anios,
          step = 1,
          sep = ""
        ),
        
        selectInput(
          inputId = "region",
          label = "Región",
          choices = c("Todas", regiones),
          selected = "Todas"
        ),
        
        selectInput(
          inputId = "pais",
          label = "País",
          choices = c("Todos los países", sort(unique(Base_final$pais))),
          selected = "Todos los países"
        ),
        
        hr(),
        h4("Muestra estadística"),
        p("Muestra equilibrada: países con datos completos para el análisis.")
      )
    ),
    
    mainPanel(
      width = 10,
      
      tabsetPanel(
        
        tabPanel(
          "1. Contexto",
          
          br(),
          
          fluidRow(
            column(
              3,
              div(
                class = "tarjeta",
                div(
                  class = "tarjeta-icono",
                  tags$span(class = "glyphicon glyphicon-globe")
                ),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Países analizados"),
                  div(class = "tarjeta-numero", textOutput("total_paises"))
                )
              )
            ),
            
            column(
              3,
              div(
                class = "tarjeta",
                div(
                  class = "tarjeta-icono",
                  tags$span(class = "glyphicon glyphicon-list-alt")
                ),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Observaciones"),
                  div(class = "tarjeta-numero", textOutput("total_observaciones")),
                  div(class = "tarjeta-nota", "Países por años seleccionados")
                )
              )
            ),
            
            column(
              3,
              div(
                class = "tarjeta",
                div(
                  class = "tarjeta-icono icono-mortalidad",
                  tags$span(class = "glyphicon glyphicon-heart")
                ),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Mortalidad promedio"),
                  div(class = "tarjeta-numero", textOutput("mortalidad_promedio")),
                  div(class = "tarjeta-nota", "Muertes por 1.000 nacidos vivos")
                )
              )
            ),
            
            column(
              3,
              div(
                class = "tarjeta",
                div(
                  class = "tarjeta-icono",
                  tags$span(class = "glyphicon glyphicon-credit-card")
                ),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Ingreso promedio"),
                  div(class = "tarjeta-numero", textOutput("ingreso_promedio")),
                  div(
                    class = "tarjeta-nota",
                    "PIB por habitante, dólares internacionales PPA"
                  )
                )
              )
            )
          ),
          
          fluidRow(
            column(
              6,
              div(
                class = "panel-grafico",
                div(
                  class = "titulo-panel",
                  "Mortalidad de menores de 5 años por país"
                ),
                plotlyOutput("mapa_paises", height = "330px")
              )
            ),
            
            column(
              6,
              div(
                class = "panel-grafico",
                div(
                  class = "titulo-panel",
                  "Evolución de la mortalidad infantil por región"
                ),
                plotOutput("grafico_region", height = "330px")
              )
            )
          ),
          
          fluidRow(
            column(
              6,
              div(
                class = "panel-grafico",
                div(
                  class = "titulo-panel",
                  "Mortalidad promedio en el último año por región"
                ),
                plotOutput("grafico_promedio_region", height = "300px")
              )
            ),
            
            column(
              6,
              div(
                class = "panel-grafico",
                div(
                  class = "titulo-panel",
                  "Ingreso por habitante y mortalidad"
                ),
                plotOutput("grafico_ingreso_mortalidad", height = "300px")
              )
            )
          ),
          
          p(
            class = "nota",
            "El mapa muestra la mortalidad del último año del periodo seleccionado. ",
            "La región filtra los países coloreados; al elegir un país, ese país se resalta. ",
            "El gráfico de ingreso muestra una asociación descriptiva, no una relación causal."
          )
        ),
        
        tabPanel(
          "2. Relaciones",
          
          br(),
          
          h3("Relaciones entre la mortalidad infantil y sus determinantes"),
          p(
            "Explora cómo se relaciona la mortalidad de menores de cinco años ",
            "con los factores socioeconómicos y sanitarios."
          ),
          
          fluidRow(
            column(
              3,
              div(
                class = "tarjeta",
                div(
                  class = "tarjeta-icono",
                  tags$span(class = "glyphicon glyphicon-globe")
                ),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Países"),
                  div(class = "tarjeta-numero", textOutput("rel_paises"))
                )
              )
            ),
            
            column(
              3,
              div(
                class = "tarjeta",
                div(
                  class = "tarjeta-icono",
                  tags$span(class = "glyphicon glyphicon-list-alt")
                ),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Observaciones"),
                  div(class = "tarjeta-numero", textOutput("rel_observaciones"))
                )
              )
            ),
            
            column(
              3,
              div(
                class = "tarjeta",
                div(
                  class = "tarjeta-icono icono-mortalidad",
                  tags$span(class = "glyphicon glyphicon-heart")
                ),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Mortalidad promedio"),
                  div(class = "tarjeta-numero", textOutput("rel_mortalidad")),
                  div(class = "tarjeta-nota", "Muertes por 1.000 nacidos vivos")
                )
              )
            ),
            
            column(
              3,
              div(
                class = "tarjeta",
                div(
                  class = "tarjeta-icono",
                  tags$span(class = "glyphicon glyphicon-ok")
                ),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Muestra completa"),
                  div(class = "tarjeta-numero", textOutput("rel_muestra_completa")),
                  div(class = "tarjeta-nota", "Observaciones completas")
                )
              )
            )
          ),
          
          fluidRow(
            column(
              8,
              
              fluidRow(
                column(
                  6,
                  div(
                    class = "panel-grafico",
                    div(class = "titulo-panel", "Ingreso por habitante y mortalidad"),
                    plotOutput("rel_ingreso", height = "280px")
                  )
                ),
                
                column(
                  6,
                  div(
                    class = "panel-grafico",
                    div(class = "titulo-panel", "Saneamiento básico y mortalidad"),
                    plotOutput("rel_saneamiento", height = "280px")
                  )
                )
              ),
              
              fluidRow(
                column(
                  6,
                  div(
                    class = "panel-grafico",
                    div(class = "titulo-panel", "Gasto corriente en salud y mortalidad"),
                    plotOutput("rel_gasto", height = "280px")
                  )
                ),
                
                column(
                  6,
                  div(
                    class = "panel-grafico",
                    div(class = "titulo-panel", "Vacunación DPT3 y mortalidad"),
                    plotOutput("rel_dpt3", height = "280px")
                  )
                )
              )
            ),
            
            column(
              4,
              
              div(
                class = "panel-grafico",
                div(class = "titulo-panel", "Matriz de correlaciones"),
                plotOutput("rel_correlaciones", height = "370px")
              ),
              
              div(
                class = "panel-grafico",
                div(class = "titulo-panel", "Interpretación"),
                p(
                  "Cada punto representa un país en un año. ",
                  "Los colores identifican las regiones y las líneas resumen ",
                  "la tendencia general. La correlación y la tendencia describen ",
                  "asociaciones; no demuestran causalidad."
                )
              )
            )
          )
        ),
        
        tabPanel(
          "3. Modelos",
          
          br(),
          
          h3("Evidencia econométrica"),
          p(
            "Comparamos modelos para analizar la relación entre la mortalidad ",
            "de menores de cinco años y sus factores asociados."
          ),
          
          fluidRow(
            column(
              3,
              div(
                class = "tarjeta",
                div(class = "tarjeta-icono",
                    tags$span(class = "glyphicon glyphicon-list-alt")),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Observaciones"),
                  div(class = "tarjeta-numero", textOutput("modelo_observaciones"))
                )
              )
            ),
            
            column(
              3,
              div(
                class = "tarjeta",
                div(class = "tarjeta-icono",
                    tags$span(class = "glyphicon glyphicon-globe")),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Países"),
                  div(class = "tarjeta-numero", textOutput("modelo_paises"))
                )
              )
            ),
            
            column(
              3,
              div(
                class = "tarjeta",
                div(class = "tarjeta-icono",
                    tags$span(class = "glyphicon glyphicon-stats")),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "R² within del modelo principal"),
                  div(class = "tarjeta-numero", textOutput("modelo_r2"))
                )
              )
            ),
            
            column(
              3,
              div(
                class = "tarjeta",
                div(
                  class = "tarjeta-icono icono-mortalidad",
                  tags$span(class = "glyphicon glyphicon-heart")
                ),
                div(
                  class = "tarjeta-texto",
                  div(class = "tarjeta-titulo", "Variables asociadas (p < 0.05)"),
                  div(class = "tarjeta-numero", textOutput("modelo_significativas")),
                  div(class = "tarjeta-nota", "En el modelo principal")
                )
              )
            )
          ),
          
          fluidRow(
            column(
              5,
              div(
                class = "panel-grafico",
                div(class = "titulo-panel", "Especificación del modelo"),
                p(
                  strong("Variable explicada: "),
                  "mortalidad de menores de cinco años."
                ),
                p(
                  strong("Variables explicativas: "),
                  "logaritmo del ingreso por habitante, cobertura DPT3, ",
                  "saneamiento básico y gasto corriente en salud."
                ),
                p(
                  strong("Modelo principal: "),
                  "efectos fijos de país y año."
                ),
                p(
                  strong("Errores estándar: "),
                  "agrupados por país."
                ),
                p(
                  class = "nota",
                  "El gasto corriente en salud se mide como porcentaje del PIB."
                )
              )
            ),
            
            column(
              7,
              div(
                class = "panel-grafico",
                div(class = "titulo-panel", "Comparación de modelos"),
                tableOutput("tabla_comparacion")
              )
            )
          ),
          
          fluidRow(
            column(
              6,
              div(
                class = "panel-grafico",
                div(class = "titulo-panel", "Coeficientes del modelo"),
                selectInput(
                  inputId = "modelo_elegido",
                  label = "Selecciona un modelo para ver sus coeficientes:",
                  choices = c(
                    "OLS agrupada" = "ols",
                    "Efectos fijos de país" = "fe_pais",
                    "Efectos fijos de país y año" = "fe_pais_anio"
                  ),
                  selected = "fe_pais_anio"
                ),
                plotOutput("grafico_coeficientes", height = "350px")
              )
            ),
            
            column(
              6,
              div(
                class = "panel-grafico",
                div(class = "titulo-panel", "Resultados detallados"),
                tableOutput("tabla_coeficientes")
              )
            )
          ),
          
          div(
            class = "panel-grafico",
            div(class = "titulo-panel", "Cómo interpretar los resultados"),
            p(textOutput("interpretacion_modelo")),
            p(
              class = "nota",
              "La interpretación describe asociaciones condicionadas al modelo; ",
              "no demuestra causalidad."
            )
          )
        )
      )
    )
  )
)

server <- function(input, output, session) {
  
  # Actualiza la lista de países según la región elegida
  observe({
    datos_region <- Base_final
    
    if (input$region != "Todas") {
      datos_region <- datos_region |>
        filter(region == input$region)
    }
    
    updateSelectInput(
      session,
      "pais",
      choices = c("Todos los países", sort(unique(datos_region$pais))),
      selected = "Todos los países"
    )
  })
  
  # Datos que respetan los filtros de periodo, región y país
  datos_filtrados <- reactive({
    
    datos <- Base_final |>
      filter(
        año >= input$periodo[1],
        año <= input$periodo[2]
      )
    
    if (input$region != "Todas") {
      datos <- datos |>
        filter(region == input$region)
    }
    
    if (input$pais != "Todos los países") {
      datos <- datos |>
        filter(pais == input$pais)
    }
    
    datos
  })
  
  # Datos para el mapa: último año elegido y región seleccionada
  datos_mapa <- reactive({
    
    datos <- Base_final |>
      filter(año == input$periodo[2])
    
    if (input$region != "Todas") {
      datos <- datos |>
        filter(region == input$region)
    }
    
    datos
  })
  
  # Tarjetas de resumen
  output$total_paises <- renderText({
    n_distinct(datos_filtrados()$pais)
  })
  
  output$total_observaciones <- renderText({
    comma(nrow(datos_filtrados()))
  })
  
  output$mortalidad_promedio <- renderText({
    round(
      mean(datos_filtrados()$mortalidad_5anios, na.rm = TRUE),
      1
    )
  })
  
  output$ingreso_promedio <- renderText({
    promedio <- mean(datos_filtrados()$PBI_pc, na.rm = TRUE)
    
    label_dollar(
      prefix = "$ ",
      accuracy = 1
    )(promedio)
  })
  
  # Mapa mundial interactivo
  output$mapa_paises <- renderPlotly({
    
    datos <- datos_mapa() |>
      mutate(cod_pais = toupper(cod_pais))
    
    # Al seleccionar un país, solo ese queda coloreado
    if (input$pais != "Todos los países") {
      datos <- datos |>
        mutate(
          mortalidad_mapa = ifelse(
            pais == input$pais,
            mortalidad_5anios,
            NA_real_
          )
        )
    } else {
      datos <- datos |>
        mutate(mortalidad_mapa = mortalidad_5anios)
    }
    
    datos <- datos |>
      mutate(
        informacion = ifelse(
          is.na(mortalidad_mapa),
          paste0(pais, "<br>Sin dato para los filtros seleccionados"),
          paste0(
            pais,
            "<br>Mortalidad: ",
            round(mortalidad_mapa, 1),
            " por cada 1.000 nacidos vivos"
          )
        )
      )
    
    plot_ly(
      data = datos,
      type = "choropleth",
      locations = ~cod_pais,
      locationmode = "ISO-3",
      z = ~mortalidad_mapa,
      text = ~informacion,
      hovertemplate = "%{text}<extra></extra>",
      colors = c("#d9edf8", "#2d78a8"),
      marker = list(
        line = list(color = "white", width = 0.5)
      ),
      colorbar = list(
        title = "Muertes por<br>1.000 nacidos vivos"
      )
    ) |>
      layout(
        geo = list(
          scope = "world",
          projection = list(type = "natural earth"),
          showframe = FALSE,
          showcoastlines = TRUE,
          coastlinecolor = "white",
          showland = TRUE,
          landcolor = "#e8eff8",
          showcountries = TRUE,
          countrycolor = "white",
          lataxis = list(range = c(-60, 85))
        ),
        margin = list(l = 0, r = 0, t = 0, b = 0)
      )
  })
  
  # Evolución anual por región
  output$grafico_region <- renderPlot({
    
    datos <- datos_filtrados()
    
    if (input$region == "Todas" &&
        input$pais == "Todos los países") {
      
      datos <- datos |>
        group_by(region, año) |>
        summarise(
          mortalidad = mean(mortalidad_5anios, na.rm = TRUE),
          .groups = "drop"
        ) |>
        mutate(region_color = tolower(region))
      
      ggplot(
        datos,
        aes(
          x = año,
          y = mortalidad,
          color = region_color,
          group = region
        )
      ) +
        geom_line(linewidth = 1.1) +
        geom_point(size = 1.5) +
        scale_color_manual(
          values = colores_region,
          name = "Región"
        ) +
        labs(
          x = "Año",
          y = "Muertes por 1.000 nacidos vivos"
        ) +
        tema_grafico +
        theme(
          panel.border = element_rect(
            color = "#d5e0ec",
            fill = NA
          )
        )
      
    } else {
      
      datos <- datos |>
        group_by(año) |>
        summarise(
          mortalidad = mean(mortalidad_5anios, na.rm = TRUE),
          .groups = "drop"
        )
      
      ggplot(
        datos,
        aes(x = año, y = mortalidad)
      ) +
        geom_line(
          color = "#078b8b",
          linewidth = 1.2
        ) +
        geom_point(
          color = "#078b8b",
          size = 1.8
        ) +
        labs(
          x = "Año",
          y = "Muertes por 1.000 nacidos vivos"
        ) +
        tema_grafico +
        theme(
          panel.border = element_rect(
            color = "#d5e0ec",
            fill = NA
          )
        )
    }
  })
  
  # Mortalidad promedio por región en el último año seleccionado
  output$grafico_promedio_region <- renderPlot({
    
    datos <- Base_final |>
      filter(año == input$periodo[2])
    
    if (input$region != "Todas") {
      datos <- datos |>
        filter(region == input$region)
    }
    
    if (input$pais != "Todos los países") {
      datos <- datos |>
        filter(pais == input$pais)
    }
    
    datos <- datos |>
      group_by(region) |>
      summarise(
        mortalidad = mean(mortalidad_5anios, na.rm = TRUE),
        .groups = "drop"
      ) |>
      mutate(region_color = tolower(region))
    
    ggplot(
      datos,
      aes(
        x = reorder(region, mortalidad),
        y = mortalidad,
        fill = region_color
      )
    ) +
      geom_col(show.legend = FALSE) +
      geom_text(
        aes(label = round(mortalidad, 1)),
        hjust = -0.2,
        size = 3.5
      ) +
      coord_flip() +
      scale_fill_manual(values = colores_region) +
      expand_limits(y = max(datos$mortalidad, na.rm = TRUE) * 1.12) +
      labs(
        x = NULL,
        y = "Muertes por 1.000 nacidos vivos"
      ) +
      tema_grafico +
      theme(
        panel.border = element_rect(
          color = "#d5e0ec",
          fill = NA
        )
      )
  })
  
  # Relación entre ingreso y mortalidad en el último año elegido
  output$grafico_ingreso_mortalidad <- renderPlot({
    
    datos <- datos_filtrados() |>
      filter(año == input$periodo[2]) |>
      mutate(region_color = tolower(region))
    
    grafico <- ggplot(
      datos,
      aes(
        x = PBI_pc,
        y = mortalidad_5anios,
        color = region_color
      )
    ) +
      geom_point(size = 2.5, alpha = 0.8) +
      scale_color_manual(
        values = colores_region,
        name = "Región"
      ) +
      scale_x_log10(
        labels = label_comma()
      ) +
      labs(
        x = "PIB por habitante (escala logarítmica)",
        y = "Muertes por 1.000 nacidos vivos"
      ) +
      tema_grafico +
      theme(
        panel.border = element_rect(
          color = "#d5e0ec",
          fill = NA
        )
      )
    
    # La línea se calcula si hay al menos dos países seleccionados
    if (nrow(datos) > 1) {
      grafico <- grafico +
        geom_smooth(
          aes(group = 1),
          method = "lm",
          se = FALSE,
          color = "#102a4c",
          linewidth = 1
        )
    }
    
    grafico
  })
  
  # Resúmenes de la pestaña Relaciones
  output$rel_paises <- renderText({
    n_distinct(datos_filtrados()$pais)
  })
  
  output$rel_observaciones <- renderText({
    comma(nrow(datos_filtrados()))
  })
  
  output$rel_mortalidad <- renderText({
    round(
      mean(datos_filtrados()$mortalidad_5anios, na.rm = TRUE),
      1
    )
  })
  
  output$rel_muestra_completa <- renderText({
    datos <- datos_filtrados()
    
    variables <- datos |>
      select(
        mortalidad_5anios,
        PBI_pc,
        saneamiento_basico,
        gasto_corriente_salud,
        cobertura_dpt3
      )
    
    sum(complete.cases(variables))
  })
  
  
  # Función para dibujar cada relación
  grafico_relacion <- function(datos, variable_x, etiqueta_x, usar_log = FALSE) {
    
    datos <- datos |>
      mutate(region_color = tolower(region))
    
    grafico <- ggplot(
      datos,
      aes(
        x = .data[[variable_x]],
        y = mortalidad_5anios,
        color = region_color
      )
    ) +
      geom_point(alpha = 0.65, size = 1.8) +
      scale_color_manual(
        values = colores_region,
        name = "Región"
      ) +
      labs(
        x = etiqueta_x,
        y = "Muertes por 1.000 nacidos vivos"
      ) +
      tema_grafico +
      theme(
        panel.border = element_rect(
          color = "#d5e0ec",
          fill = NA
        )
      )
    
    # El ingreso se muestra en escala logarítmica
    if (usar_log) {
      grafico <- grafico +
        scale_x_log10(labels = label_comma())
    }
    
    # Agrega la línea de tendencia cuando hay suficientes valores distintos
    if (nrow(datos) > 2 && n_distinct(datos[[variable_x]]) > 2) {
      grafico <- grafico +
        geom_smooth(
          aes(group = 1),
          method = "loess",
          se = FALSE,
          color = "#102a4c",
          linewidth = 1
        )
    }
    
    grafico
  }
  
  
  # Los cuatro gráficos de dispersión
  output$rel_ingreso <- renderPlot({
    grafico_relacion(
      datos = datos_filtrados(),
      variable_x = "PBI_pc",
      etiqueta_x = "PIB por habitante (escala logarítmica)",
      usar_log = TRUE
    )
  })
  
  output$rel_saneamiento <- renderPlot({
    grafico_relacion(
      datos = datos_filtrados(),
      variable_x = "saneamiento_basico",
      etiqueta_x = "Acceso a saneamiento básico (%)"
    )
  })
  
  output$rel_gasto <- renderPlot({
    grafico_relacion(
      datos = datos_filtrados(),
      variable_x = "gasto_corriente_salud",
      etiqueta_x = "Gasto corriente en salud (% del PIB)"
    )
  })
  
  output$rel_dpt3 <- renderPlot({
    grafico_relacion(
      datos = datos_filtrados(),
      variable_x = "cobertura_dpt3",
      etiqueta_x = "Cobertura de vacunación DPT3 (%)"
    )
  })
  
  
  # Matriz de correlaciones
  output$rel_correlaciones <- renderPlot({
    
    datos <- datos_filtrados() |>
      select(
        Mortalidad = mortalidad_5anios,
        Ingreso = PBI_pc,
        Saneamiento = saneamiento_basico,
        Gasto_salud = gasto_corriente_salud,
        DPT3 = cobertura_dpt3
      )
    
    matriz <- cor(datos, use = "complete.obs")
    
    datos_matriz <- as.data.frame(as.table(matriz))
    names(datos_matriz) <- c("variable_x", "variable_y", "correlacion")
    
    ggplot(
      datos_matriz,
      aes(
        x = variable_x,
        y = variable_y,
        fill = correlacion
      )
    ) +
      geom_tile(color = "white") +
      geom_text(
        aes(label = round(correlacion, 2)),
        size = 3
      ) +
      scale_fill_gradient2(
        low = "#347FAE",
        mid = "white",
        high = "#E87986",
        midpoint = 0,
        limits = c(-1, 1)
      ) +
      labs(
        x = NULL,
        y = NULL,
        fill = "Correlación"
      ) +
      tema_grafico +
      theme(
        axis.text.x = element_text(angle = 45, hjust = 1),
        panel.grid = element_blank()
      )
  })
  
  # Observaciones completas que se usarán en los modelos
  datos_modelo <- reactive({
    
    variables_modelo <- datos_filtrados() |>
      select(
        cod_pais,
        año,
        mortalidad_5anios,
        PBI_pc,
        cobertura_dpt3,
        saneamiento_basico,
        gasto_corriente_salud
      )
    
    variables_modelo <- variables_modelo[
      complete.cases(variables_modelo),
    ]
    
    variables_modelo
  })
  
  
  # Estima los tres modelos usando la misma muestra
  modelos_estimados <- reactive({
    
    datos <- datos_modelo()
    
    shiny::validate(
      shiny::need(
        n_distinct(datos$cod_pais) > 1 &&
          n_distinct(datos$año) > 1,
        "Para estimar los modelos de efectos fijos, selecciona al menos dos países y dos años."
      )
    )
    
    modelo_ols <- feols(
      mortalidad_5anios ~
        log(PBI_pc) +
        cobertura_dpt3 +
        saneamiento_basico +
        gasto_corriente_salud,
      data = datos,
      cluster = ~cod_pais
    )
    
    modelo_fe_pais <- feols(
      mortalidad_5anios ~
        log(PBI_pc) +
        cobertura_dpt3 +
        saneamiento_basico +
        gasto_corriente_salud |
        cod_pais,
      data = datos,
      cluster = ~cod_pais
    )
    
    modelo_fe_pais_anio <- feols(
      mortalidad_5anios ~
        log(PBI_pc) +
        cobertura_dpt3 +
        saneamiento_basico +
        gasto_corriente_salud |
        cod_pais + año,
      data = datos,
      cluster = ~cod_pais
    )
    
    list(
      ols = modelo_ols,
      fe_pais = modelo_fe_pais,
      fe_pais_anio = modelo_fe_pais_anio
    )
  })
  
  
  # Tarjetas de resumen de la tercera pestaña
  output$modelo_observaciones <- renderText({
    comma(nrow(datos_modelo()))
  })
  
  output$modelo_paises <- renderText({
    n_distinct(datos_modelo()$cod_pais)
  })
  
  output$modelo_r2 <- renderText({
    modelo <- modelos_estimados()[["fe_pais_anio"]]
    
    round(
      fixest::fitstat(
        modelo,
        "wr2",
        simplify = TRUE
      ),
      3
    )
  })
  
  output$modelo_significativas <- renderText({
    modelo <- modelos_estimados()[["fe_pais_anio"]]
    tabla <- summary(modelo)$coeftable
    
    cantidad <- sum(tabla[, 4] < 0.05)
    
    paste(cantidad, "de", nrow(tabla))
  })
  
  
  # Tabla que compara los tres modelos
  output$tabla_comparacion <- renderTable({
    
    modelos <- modelos_estimados()
    
    r2_total <- c(
      fixest::fitstat(modelos$ols, "r2", simplify = TRUE),
      fixest::fitstat(modelos$fe_pais, "r2", simplify = TRUE),
      fixest::fitstat(modelos$fe_pais_anio, "r2", simplify = TRUE)
    )
    
    r2_within <- c(
      "—",
      format(
        round(
          fixest::fitstat(modelos$fe_pais, "wr2", simplify = TRUE),
          3
        ),
        nsmall = 3
      ),
      format(
        round(
          fixest::fitstat(modelos$fe_pais_anio, "wr2", simplify = TRUE),
          3
        ),
        nsmall = 3
      )
    )
    
    data.frame(
      Modelo = c(
        "OLS agrupada",
        "Efectos fijos de país",
        "Efectos fijos de país y año"
      ),
      `Efectos de país` = c("No", "Sí", "Sí"),
      `Efectos de año` = c("No", "No", "Sí"),
      Observaciones = c(
        nobs(modelos$ols),
        nobs(modelos$fe_pais),
        nobs(modelos$fe_pais_anio)
      ),
      Países = n_distinct(datos_modelo()$cod_pais),
      `R² total` = round(r2_total, 3),
      `R² within` = r2_within,
      check.names = FALSE
    )
  })
    
  # Tabla con coeficientes, errores estándar e intervalos de confianza
  output$tabla_coeficientes <- renderTable({
    
    modelo <- modelos_estimados()[[input$modelo_elegido]]
    tabla <- summary(modelo)$coeftable
    
    resultados <- data.frame(
      Variable = rownames(tabla),
      Coeficiente = tabla[, 1],
      `Error estándar` = tabla[, 2],
      `IC 95%` = paste0(
        "[",
        round(tabla[, 1] - 1.96 * tabla[, 2], 3),
        ", ",
        round(tabla[, 1] + 1.96 * tabla[, 2], 3),
        "]"
      ),
      `p-valor` = ifelse(
        tabla[, 4] < 0.001,
        "<0.001",
        format(round(tabla[, 4], 3), nsmall = 3)
      ),
      check.names = FALSE
    )
    
    resultados$Variable <- dplyr::recode(
      resultados$Variable,
      "log(PBI_pc)" = "Ingreso por habitante (log)",
      "cobertura_dpt3" = "Cobertura DPT3",
      "saneamiento_basico" = "Saneamiento básico",
      "gasto_corriente_salud" = "Gasto corriente en salud"
    )
    
    resultados
  })
  
  
  # Gráfico de coeficientes con intervalos de confianza
  output$grafico_coeficientes <- renderPlot({
    
    modelo <- modelos_estimados()[[input$modelo_elegido]]
    tabla <- summary(modelo)$coeftable
    
    coeficientes <- data.frame(
      variable = rownames(tabla),
      estimado = tabla[, 1],
      error = tabla[, 2]
    ) |>
      mutate(
        inferior = estimado - 1.96 * error,
        superior = estimado + 1.96 * error,
        variable = dplyr::recode(
          variable,
          "log(PBI_pc)" = "Ingreso (log)",
          "cobertura_dpt3" = "Vacunación DPT3",
          "saneamiento_basico" = "Saneamiento básico",
          "gasto_corriente_salud" = "Gasto corriente en salud"
        )
      )
    
    ggplot(
      coeficientes,
      aes(
        x = reorder(variable, estimado),
        y = estimado
      )
    ) +
      geom_hline(
        yintercept = 0,
        linetype = "dashed",
        color = "#7b8794"
      ) +
      geom_pointrange(
        aes(
          ymin = inferior,
          ymax = superior
        ),
        color = "#347FAE",
        linewidth = 0.7
      ) +
      coord_flip() +
      labs(
        x = NULL,
        y = "Coeficiente estimado e intervalo de confianza 95%"
      ) +
      tema_grafico +
      theme(
        panel.border = element_rect(
          color = "#d5e0ec",
          fill = NA
        )
      )
  })
  output$interpretacion_modelo <- renderText({
    
    modelo <- modelos_estimados()[["fe_pais_anio"]]
    tabla <- summary(modelo)$coeftable
    
    nombres <- c(
      "log(PBI_pc)" = "ingreso por habitante",
      "cobertura_dpt3" = "cobertura DPT3",
      "saneamiento_basico" = "saneamiento básico",
      "gasto_corriente_salud" = "gasto corriente en salud"
    )
    
    nombres_variables <- rownames(tabla)
    textos <- character(length(nombres_variables))
    
    for (i in seq_along(nombres_variables)) {
      variable <- nombres_variables[i]
      nombre_legible <- nombres[variable]
      coeficiente <- tabla[i, 1]
      p_valor <- tabla[i, 4]
      
      if (p_valor < 0.05) {
        direccion <- ifelse(
          coeficiente < 0,
          "se asocia con menor mortalidad",
          "se asocia con mayor mortalidad"
        )
        
        textos[i] <- paste(
          "El",
          nombre_legible,
          direccion,
          "(p =",
          format(round(p_valor, 3), nsmall = 3),
          ")"
        )
      } else {
        textos[i] <- paste(
          "Para",
          nombre_legible,
          "no se observa evidencia estadística suficiente de asociación",
          "(p =",
          format(round(p_valor, 3), nsmall = 3),
          ")"
        )
      }
    }
    
    paste(textos, collapse = ". ")
  })
}
# Run the application
shinyApp(ui = ui, server = server)
