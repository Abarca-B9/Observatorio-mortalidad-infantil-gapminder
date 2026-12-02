#=========================================#
## =========== PROYECTO SHINY ===========##
## ========== USANDO GAPMINDER ==========##
#=========================================#

## =========== INSTALAMOS LIBRERÍAS ===========##
# install.packages(c("shiny", "bslib", "bsicons", "dplyr", "ggplot2", "plotly", "readr", "DT", "jsonlite", "tidyr"))
# install.packages("WDI")

library(shiny)
library(bslib)
library(bsicons)
library(dplyr)
library(ggplot2)
library(plotly)
library(readr)
library(DT)
library(jsonlite)
library(tidyr)
library(WDI)

## =========== CREAMOS EL PROYECTO ===========##

# Creamos la carpeta del proyecto.
setwd("C:/Users/USER/Desktop/brandon/MAESTRIA/HERRAMIENTAS INFORMÁTICAS I")

dir.create("carpeta_proyecto", recursive = TRUE, showWarnings = FALSE)

## =========== OBTENEMOS LAS BASES DE DATOS ===========##

# Mortalidad de menores de cinco años
mortalidad <- read_csv(
  "https://raw.githubusercontent.com/open-numbers/ddf--gapminder--systema_globalis/master/countries-etc-datapoints/ddf--datapoints--under_five_mortality_from_cme_per_1000_born--by--geo--time.csv",
  show_col_types = FALSE
) |>
  transmute(
    cod_pais = geo,
    año = as.integer(time),
    mortalidad_5anios = under_five_mortality_from_cme_per_1000_born
  )

# PIB por habitante
ingreso <- read_csv(
  "https://raw.githubusercontent.com/open-numbers/ddf--gapminder--gdp_per_capita_cppp/master/ddf--datapoints--income_per_person_gdppercapita_ppp_inflation_adjusted--by--geo--time.csv",
  show_col_types = FALSE
) |>
  transmute(
    cod_pais = geo,
    año = as.integer(time),
    PBI_pc = income_per_person_gdppercapita_ppp_inflation_adjusted
  )

# Países, regiones y código ISO2 para unir el indicador de WDI
paises <- read_csv(
  "https://raw.githubusercontent.com/open-numbers/ddf--gapminder--systema_globalis/master/ddf--entities--geo--country.csv",
  show_col_types = FALSE
) |>
  transmute(
    cod_pais = country,
    pais = name,
    region = world_4region,
    iso2 = toupper(iso3166_1_alpha2)
  )

# Cobertura de vacunación entre niños de un año (%)
dpt3 <- read_csv(
  "https://raw.githubusercontent.com/open-numbers/ddf--gapminder--gapminder_world/master/ddf--datapoints--dtp3_immunized_percent_of_one_year_olds--by--geo--time.csv",
  show_col_types = FALSE
) |>
  transmute(
    cod_pais = geo,
    año = as.integer(time),
    cobertura_dpt3 = dtp3_immunized_percent_of_one_year_olds
  )

# Acceso a saneamiento básico (%)
saneamiento <- read_csv(
  "https://raw.githubusercontent.com/open-numbers/ddf--gapminder--systema_globalis/master/countries-etc-datapoints/ddf--datapoints--at_least_basic_sanitation_overall_access_percent--by--geo--time.csv",
  show_col_types = FALSE
) |>
  transmute(
    cod_pais = geo,
    año = as.integer(time),
    saneamiento_basico = at_least_basic_sanitation_overall_access_percent
  )

# Gasto total en salud de Gapminder (% del PIB)
gasto_total_gapminder <- read_csv(
  "https://raw.githubusercontent.com/open-numbers/ddf--gapminder--systema_globalis/master/countries-etc-datapoints/ddf--datapoints--total_health_spending_percent_of_gdp--by--geo--time.csv",
  show_col_types = FALSE
) |>
  transmute(
    cod_pais = geo,
    año = as.integer(time),
    gasto_total_gapminder = total_health_spending_percent_of_gdp
  )

# Gasto corriente en salud (CHE), indicador SH.XPD.CHEX.GD.ZS.
# Fuente: World Bank WDI, con definición CHE de la OMS.
gasto_corriente_salud <- WDI(
  country = "all",
  indicator = "SH.XPD.CHEX.GD.ZS",
  start = 2000,
  end = 2018
) |>
  transmute(
    iso2 = toupper(iso2c),
    año = as.integer(year),
    gasto_corriente_salud = SH.XPD.CHEX.GD.ZS
  ) |>
  left_join(paises |> select(cod_pais, iso2), by = "iso2") |>
  select(cod_pais, año, gasto_corriente_salud)

## =========== UNIFICAMOS BASE DE DATOS ===========##

# Unimos las bases de datos
datos <- mortalidad |>
  left_join(ingreso, by = c("cod_pais", "año")) |>
  left_join(dpt3, by = c("cod_pais", "año")) |>
  left_join(saneamiento, by = c("cod_pais", "año")) |>
  left_join(gasto_corriente_salud, by = c("cod_pais", "año")) |>
  left_join(gasto_total_gapminder, by = c("cod_pais", "año")) |>
  left_join(paises |> select(cod_pais, pais, region), by = "cod_pais") |>
  filter(año >= 2000, año <= 2018) |>
  arrange(region, pais, año)

# Vemos la base
View(datos)

## =========== ANALIZAMOS LA BASE DE DATOS ===========##
## Nos quedamos con el panel con información completa

Base_datos <- datos |>
  filter(
    !is.na(mortalidad_5anios),
    !is.na(PBI_pc),
    !is.na(cobertura_dpt3),
    !is.na(saneamiento_basico),
    !is.na(gasto_corriente_salud)
  )

# Países con datos completos por año
Base_datos |>
  group_by(año) |>
  summarise(paises_completos = n_distinct(cod_pais))

# Países con datos completos en los 19 años
Base_datos |>
  distinct(cod_pais, año) |>
  count(cod_pais) |>
  filter(n == 19) |>
  nrow()

# Base final para analizar (Todos los países con información completa)
Base_final <- Base_datos |>
  group_by(cod_pais) |>
  filter(n_distinct(año) == 19) |>
  ungroup() |>
  arrange(cod_pais, año)

View(Base_final)

Base_final |>
  summarise(
    paises = n_distinct(cod_pais),
    anios = n_distinct(año),
    observaciones = n()
  )

# Guardamos la base en la carpeta Dashboard
saveRDS(Base_final, file = "carpeta_proyecto/Dashboard_Shiny/Base_final.rds")

