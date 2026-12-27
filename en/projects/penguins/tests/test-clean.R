source("../R/clean.R")

test_that("clean_penguins keeps the rows and renames the categories", {
  raw <- read.csv("../data/penguins_raw.csv", check.names = FALSE)
  clean <- clean_penguins(raw)
  expect_equal(nrow(clean), nrow(raw))
  expect_setequal(unique(clean$species), c("Adelie", "Chinstrap", "Gentoo"))
  expect_setequal(unique(clean$sex), c("male", "female", NA))
  expect_true(all(clean$year %in% 2007:2009))
})
