library(EMLaide)
library(dplyr)
library(readxl)
library(EML)
library(readr)

datatable_metadata <-
  dplyr::tibble(filepath = c("data/file_name.csv",
                             "data/file_name_2.csv"),
                attribute_info = c("data-raw/metadata/file_name_metadata.xlsx",
                                   "data-raw/metadata/file_name_2_metadata.xlsx"),
                datatable_description = c(),
                datatable_url = paste0("https://raw.githubusercontent.com/SRJPE/jpe-pathogen-edi/main/data/",
                                       c()))

excel_path <- "data-raw/metadata/.xlsx"
sheets <- readxl::excel_sheets(excel_path)
metadata <- lapply(sheets, function(x) readxl::read_excel(excel_path, sheet = x))
names(metadata) <- sheets

abstract_docx <- "data-raw/metadata/abstract.docx"
methods_docx <- "data-raw/metadata/methods.md" # original, bulleted methods are in the .docx file

#edi_number <- reserve_edi_id(user_id = Sys.getenv("edi_user_id"), password = Sys.getenv("edi_password"))
edi_number <- "edi.xxxx" # update

dataset <- list() %>%
  add_pub_date() %>%
  add_title(metadata$title) %>%
  add_personnel(metadata$personnel) %>%
  add_keyword_set(metadata$keyword_set) %>%
  add_abstract(abstract_docx) %>%
  add_license(metadata$license) %>%
  add_method(methods_docx) %>%
  add_maintenance(metadata$maintenance) %>%
  add_project(metadata$funding) %>%
  add_coverage(metadata$coverage, metadata$taxonomic_coverage) %>%
  add_datatable(datatable_metadata)

# GO through and check on all units
custom_units <- data.frame(id = c(),
                           unitType = c(),
                           parentSI = c(),
                           multiplierToSI = c(),
                           description = c())


unitList <- EML::set_unitList(custom_units)
eml <- list(packageId = edi_number,
            system = "EDI",
            access = add_access(),
            dataset = dataset,
            additionalMetadata = list(metadata = list(unitList = unitList))
)

EML::write_eml(eml, paste0(edi_number, ".xml"))
EML::eml_validate(paste0(edi_number, ".xml"))

EMLaide::evaluate_edi_package(Sys.getenv("edi_user_id"), Sys.getenv("edi_password"), paste0(edi_number, ".xml"))
View(report_df)
# EMLaide::upload_edi_package(Sys.getenv("edi_user_id"), Sys.getenv("edi_password"), paste0(edi_number, ".xml"))
