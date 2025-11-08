library(tidyverse)
library(readxl)
library(janitor)


# read data ---------------------------------------------------
raw_data <- read_excel("data-raw/CshastaWaterSamples.xlsx") |>
  clean_names() |> glimpse()


# process/clean data ---------------------------------------------------


# write files ---------------------------------------------------

# write_csv(name, here::here("data", "file_name.csv"))

