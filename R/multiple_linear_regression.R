# Multiple linear regression: broad field and AI exposure
# Open the RStudio project and run source("R/multiple_linear_regression.R").
# Uses base, stats, and utils, which are included with R.

majors <- read.csv("data/processed/ai_salary_majors_clean.csv",
                   colClasses = c(cip4 = "character"))
stopifnot(nrow(majors) == 285, !anyNA(majors[c("broad_field_short",
              "ai_exposure", "median_starting_salary")]))

# Use the same balanced folds as the random forest comparison.
set.seed(42)
majors$fold_id <- sample(rep(1:5, length.out = nrow(majors)))
results <- data.frame(Fold = as.character(1:5), Baseline_RMSE = NA_real_,
                      Regression_RMSE = NA_real_, Unseen_Majors = 0L)

for (k in 1:5) {
  train_data <- majors[majors$fold_id != k, ]
  test_data <- majors[majors$fold_id == k, ]
  train_data$broad_field_short <- factor(train_data$broad_field_short)
  test_data$broad_field_short <- factor(test_data$broad_field_short,
                                       levels = levels(train_data$broad_field_short))

  model <- lm(median_starting_salary ~ broad_field_short + ai_exposure,
               data = train_data)
  baseline_predictions <- rep(mean(train_data$median_starting_salary), nrow(test_data))
  predictions <- baseline_predictions
  known_fields <- !is.na(test_data$broad_field_short)

  # If a test field was absent from training, use the training mean.
  predictions[known_fields] <- predict(model, newdata = test_data[known_fields, ])
  actual <- test_data$median_starting_salary
  results$Baseline_RMSE[k] <- sqrt(mean((actual - baseline_predictions)^2))
  results$Regression_RMSE[k] <- sqrt(mean((actual - predictions)^2))
  results$Unseen_Majors[k] <- sum(!known_fields)
}

baseline_rmse <- mean(results$Baseline_RMSE)
regression_rmse <- mean(results$Regression_RMSE)
improvement <- 100 * (1 - regression_rmse / baseline_rmse)
results[6, ] <- list("Summary", baseline_rmse, regression_rmse,
                    sum(results$Unseen_Majors))
results$Baseline_RMSE <- round(results$Baseline_RMSE, 0)
results$Regression_RMSE <- round(results$Regression_RMSE, 0)
write.csv(results, "multiple_linear_regression_cv_results.csv", row.names = FALSE)
print(results)
cat("RMSE reduction:", round(improvement, 1), "%\n")

# Full-data fit for describing the exposure association, separate from CV scoring.
final_model <- lm(median_starting_salary ~ broad_field_short + ai_exposure,
                  data = majors)
exposure_coefficient <- coef(summary(final_model))["ai_exposure", ]
print(exposure_coefficient)
