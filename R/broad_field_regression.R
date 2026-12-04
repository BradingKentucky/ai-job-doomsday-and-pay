
# =====================================================
# CSC 3220 - Broad Field Linear Regression Results
# Author: Emmanuel Zuniga
#
# Target: Median Starting Salary
# Predictor: Broad Field of Study
# Evaluation: 5-Fold Cross-Validation
# Metric: RMSE
# =====================================================

library(dplyr)
library(ggplot2)

set.seed(42)

# 1. Load cleaned dataset
majors <- read.csv(
  "data/processed/ai_salary_majors_clean.csv"
)

# 2. Prepare dataset
majors <- majors %>%
  filter(
    !is.na(broad_field_short),
    is.finite(median_starting_salary),
    trimws(broad_field_short) != ""
  ) %>%
  mutate(
    broad_field_short = trimws(broad_field_short)
  )

cat("Total college majors:", nrow(majors), "\n")

# 3. Create five cross-validation folds
fold_id <- sample(
  rep(1:5, length.out = nrow(majors))
)

# 4. Define RMSE function
rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

# =====================================================
# 5. RUN FIVE-FOLD CROSS-VALIDATION
# =====================================================

cvOutput <- lapply(1:5, function(k) {
  
  # Split data into training and testing
  trainData <- majors[fold_id != k, ]
  testData <- majors[fold_id == k, ]
  
  # Convert broad field into categorical variable
  trainData$broad_field_short <- factor(
    trainData$broad_field_short
  )
  
  testData$broad_field_short <- factor(
    testData$broad_field_short,
    levels = levels(trainData$broad_field_short)
  )
  
  # ---------------------------------------
  # BASELINE MODEL
  # ---------------------------------------
  
  averageSalary <- mean(
    trainData$median_starting_salary
  )
  
  baselinePred <- rep(
    averageSalary,
    nrow(testData)
  )
  
  # ---------------------------------------
  # BROAD FIELD LINEAR REGRESSION
  # ---------------------------------------
  
  fieldModel <- lm(
    median_starting_salary ~ broad_field_short,
    data = trainData
  )
  
  # Start with baseline prediction
  # for unseen broad fields
  fieldPred <- baselinePred
  
  knownFields <- !is.na(
    testData$broad_field_short
  )
  
  if (any(knownFields)) {
    fieldPred[knownFields] <- predict(
      fieldModel,
      newdata = testData[
        knownFields, , drop = FALSE
      ]
    )
  }
  
  # ---------------------------------------
  # CALCULATE FOLD RESULTS
  # ---------------------------------------
  
  foldResults <- data.frame(
    Fold = k,
    Training_Majors = nrow(trainData),
    Testing_Majors = nrow(testData),
    Baseline_RMSE = rmse(
      testData$median_starting_salary,
      baselinePred
    ),
    Field_RMSE = rmse(
      testData$median_starting_salary,
      fieldPred
    )
  )
  
  # Save predictions for visualization
  foldPredictions <- data.frame(
    Fold = k,
    Actual_Salary = testData$median_starting_salary,
    Predicted_Salary = fieldPred
  )
  
  list(
    results = foldResults,
    predictions = foldPredictions
  )
})

# =====================================================
# 6. COMBINE CROSS-VALIDATION RESULTS
# =====================================================

cvResults <- bind_rows(
  lapply(cvOutput, function(x) x$results)
)

cvPredictions <- bind_rows(
  lapply(cvOutput, function(x) x$predictions)
)

cat("\n5-FOLD CROSS-VALIDATION RESULTS\n")
print(cvResults)

# =====================================================
# 7. CALCULATE AVERAGE RMSE
# =====================================================

baselineRMSE <- mean(
  cvResults$Baseline_RMSE
)

fieldRMSE <- mean(
  cvResults$Field_RMSE
)

# Percentage improvement
improvement <- (
  (baselineRMSE - fieldRMSE) / baselineRMSE
) * 100

cat("\nAVERAGE RMSE RESULTS\n")

cat(
  "Baseline RMSE: $",
  round(baselineRMSE, 2), "\n"
)

cat(
  "Broad Field Regression RMSE: $",
  round(fieldRMSE, 2), "\n"
)

cat(
  "RMSE Improvement:",
  round(improvement, 2), "%\n"
)

# Determine whether model beats baseline
if (fieldRMSE < baselineRMSE) {
  cat("\nBroad Field Regression beats the baseline.\n")
} else {
  cat("\nBroad Field Regression does not beat the baseline.\n")
}

# =====================================================
# 8. FIT FINAL MODEL ON ALL MAJORS
# =====================================================

majors$broad_field_short <- factor(
  majors$broad_field_short
)

finalModel <- lm(
  median_starting_salary ~ broad_field_short,
  data = majors
)

cat("\nFINAL LINEAR REGRESSION SUMMARY\n")
print(summary(finalModel))

# Display R-squared
modelSummary <- summary(finalModel)

cat(
  "\nR-squared:",
  round(modelSummary$r.squared, 4), "\n"
)

cat(
  "Adjusted R-squared:",
  round(modelSummary$adj.r.squared, 4), "\n"
)

# =====================================================
# 9. ACTUAL VS. PREDICTED SALARY PLOT
# =====================================================

predictionPlot <- ggplot(
  cvPredictions,
  aes(
    x = Actual_Salary,
    y = Predicted_Salary
  )
) +
  
  geom_point(
    color = "#547C99",
    alpha = 0.6,
    size = 2
  ) +
  
  # Perfect prediction reference
  geom_abline(
    intercept = 0,
    slope = 1,
    color = "#C46528",
    linetype = "dashed",
    linewidth = 1
  ) +
  
  coord_equal() +
  
  labs(
    title = "Actual vs. Predicted Starting Salary",
    subtitle = "Broad Field Linear Regression - 5-Fold CV",
    x = "Actual Starting Salary",
    y = "Predicted Starting Salary",
    caption = paste(
      "Each dot represents one held-out college major.",
      "Dashed line = perfect prediction."
    )
  ) +
  
  scale_x_continuous(
    labels = scales::label_dollar()
  ) +
  
  scale_y_continuous(
    labels = scales::label_dollar()
  ) +
  
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(),
    plot.title = element_text(
      face = "bold",
      size = 17
    )
  )

print(predictionPlot)

# =====================================================
# 10. SAVE RESULTS FOR FINAL REPORT
# =====================================================

write.csv(
  cvResults,
  "results/broad_field_regression_results.csv",
  row.names = FALSE
)

write.csv(
  cvPredictions,
  "results/broad_field_cv_predictions.csv",
  row.names = FALSE
)

ggsave(
  "figures/broad_field_actual_vs_predicted.png",
  plot = predictionPlot,
  width = 10,
  height = 8,
  dpi = 300,
  bg = "white"
)

cat("\nAnalysis completed successfully.\n")
