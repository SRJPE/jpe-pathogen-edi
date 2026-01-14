library(tidyverse)
library(readxl)
library(janitor)


# read data ---------------------------------------------------
raw_data <- read_excel("data-raw/CshastaWaterSamples_v2.xlsx") |>
  clean_names() |>
  glimpse()

# process/clean data ---------------------------------------------------
pathogen_data_clean <- raw_data |>
  select(- site_name, -comments, -sample_name,-time, -turbidity) |>
  mutate(sample_date = as.Date(sample_date),
         method = case_when(method == "24 hr Composite" ~ "24 hour composite",
                            TRUE ~ tolower(method)),
         study_type = case_when(study_type == "Index" ~ "index",
                                study_type %in% c("longtitudinal", "Longitudinal") ~ "longitudinal",
                                TRUE ~ study_type)) |>
  rename(latitude = unique_locations_water_latitude,
         longitude = unique_locations_water_longitude,
         lfc_flow = low_flow_channel_flow_cfs,
         tao_flow = tao_flow_cfs,
         hfc_flow = high_flow_channel_flow_cfs) |>
  relocate(c(latitude, longitude, river_mile), .after = last_col()) |>
  relocate(method, .after = water_sample_location) |>
  relocate(c(study_type, spores_l_cs_average), .after = method) |>
  filter(study_type != "myxospore") |> # Alana decided to exclude this
  glimpse()

# TODO there are 43 entries with spores_l_cs_average == NA


# write files ---------------------------------------------------
# write_csv(pathogen_data_clean, "data/pathogen_data.csv")

