# Turns the raw data from Palmer Station into the clean table: short column names,
# species and sex in one word, and the year instead of the date.
clean_penguins <- function(raw_data) {
  raw_data |>
    rename(island = Island, bill_length_mm = `Culmen Length (mm)`,
           bill_depth_mm = `Culmen Depth (mm)`, flipper_length_mm = `Flipper Length (mm)`,
           body_mass_g = `Body Mass (g)`) |>
    mutate(species = case_when(startsWith(Species, "Adelie") ~ "Adelie",
                               startsWith(Species, "Chinstrap") ~ "Chinstrap",
                               startsWith(Species, "Gentoo") ~ "Gentoo"),
           sex = case_when(Sex == "MALE" ~ "male", Sex == "FEMALE" ~ "female"),
           year = as.integer(substr(`Date Egg`, 1, 4))) |>
    select(species, island, bill_length_mm, bill_depth_mm, flipper_length_mm,
           body_mass_g, sex, year)
}
