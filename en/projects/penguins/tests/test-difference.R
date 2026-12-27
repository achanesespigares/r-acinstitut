source("../R/sex_difference.R")

test_that("sex_difference compares males and females", {
  penguins <- read.csv("../data/penguins.csv")
  d <- sex_difference(penguins, "Adelie")
  expect_equal(d$difference, d$males - d$females)
  expect_gt(d$difference, 0)
  expect_lt(d$p, 0.05)
})

test_that("sex_difference stops with a species that doesn't exist", {
  penguins <- read.csv("../data/penguins.csv")
  expect_error(sex_difference(penguins, "Emperor"), "there are no penguins")
})
