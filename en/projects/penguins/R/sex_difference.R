# Compares the mass of the males and the females of a species: the two means, their
# difference and the p-value of Welch's t-test (chapter 18).
sex_difference <- function(data, sp) {
  d <- data[data$species == sp & !is.na(data$sex) & !is.na(data$body_mass_g), ]
  if (nrow(d) == 0) stop("there are no penguins of the species ", sp)
  means <- tapply(d$body_mass_g, d$sex, mean)
  test <- t.test(body_mass_g ~ sex, data = d)
  list(species = sp,
       males = unname(means["male"]),
       females = unname(means["female"]),
       difference = unname(means["male"] - means["female"]),
       p = test$p.value)
}
