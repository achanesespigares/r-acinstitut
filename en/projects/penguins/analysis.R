# The whole analysis, from the raw data to the clean table and the report.
# Run it from the project folder.
library(dplyr)
source("R/clean.R")
source("R/sex_difference.R")

raw_data <- read.csv("data/penguins_raw.csv", check.names = FALSE)
penguins <- clean_penguins(raw_data)
write.csv(penguins, "data/penguins.csv", row.names = FALSE, na = "NA")

testthat::test_dir("tests")

for (sp in c("Adelie", "Chinstrap", "Gentoo")) {
  quarto::quarto_render("report.qmd", execute_params = list(species = sp),
                        output_file = paste0("report-", sp, ".html"))
}
