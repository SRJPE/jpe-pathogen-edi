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
  mutate(method = tolower(method)) |>
  mutate(sample_date = as.Date(sample_date),
         method = case_when(method == "24 hr composite" ~ "24 hour composite",
                            method == "seine" ~ "grab",
                            TRUE ~ tolower(method)),
         study_type = case_when(study_type == "Index" ~ "index",
                                study_type %in% c("longtitudinal", "Longitudinal") ~ "longitudinal",
                                TRUE ~ study_type),
         method = case_when(study_type == "beach seine" ~ "grab",
                            # study_type == "longitudinal" ~ "grab",
                            TRUE ~ method),
         # study_type = case_when(method == "24 hour composite" ~ "index",
         #                        TRUE ~ study_type),
         spores_l_cs_average = round(spores_l_cs_average, 2),
         bottle_number = as.character(bottle_number)) |>
  mutate(study_type = if_else(method == "24 hour composite" & study_type == "longitudinal",
                              "index", study_type, missing = study_type),
         method = if_else(method == "seine", "grab", method)) |>

  rename(latitude = unique_locations_water_latitude,
         longitude = unique_locations_water_longitude) |>
  relocate(c(latitude, longitude, river_mile), .after = last_col()) |>
  relocate(method, .after = water_sample_location) |>
  relocate(c(study_type, spores_l_cs_average), .after = method) |>
  select(-c(low_flow_channel_flow_cfs, high_flow_channel_flow_cfs, tao_flow_cfs)) |>
  filter(study_type != "myxospore") |> # Alana decided to exclude this
  glimpse()

# 1If study type = beach seine then method should just be grab sample, right?  Yes!
# 2.Study type = longitudinal then method should just be grab sample. Yes!
# 3. I'm interpreting composite method as the 24-hour sampler which would only be associated with Study type= index Yes!


# write files ---------------------------------------------------
write_csv(pathogen_data_clean, "data/pathogen_data.csv")

