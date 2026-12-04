# =====================================================
# CSC 3220 - Baseline Model (5-Fold Cross-Validation)
# =====================================================

library(dplyr)

set.seed(42)

# 1. Load dataset
majors <- read.csv(
  "data/processed/ai_salary_majors_clean.csv"
)

# 2. Keep majors with a starting salary
majors <- majors %>%
  filter(!is.na(median_starting_salary))

cat("Total college majors:", nrow(majors), "\n")

# Calculate overall average for reference
overallAverage <- mean(majors$median_starting_salary)

cat("Overall Average Starting Salary: $",
    round(overallAverage, 2), "\n")

# 3. Create 5 folds
fold_id <- sample(
  rep(1:5, length.out = nrow(majors))
)

# 4. Create RMSE function
calculateRMSE <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

# Store predictions and results
allPredictions <- rep(NA, nrow(majors))
cvResults <- data.frame()

# 5. Perform 5-fold cross-validation
for (k in 1:5) {
  
  # Split training and testing data
  trainData <- majors[fold_id != k, ]
  testData <- majors[fold_id == k, ]
  
  # Calculate average salary using training data
  baselineAverage <- mean(
    trainData$median_starting_salary
  )
  
  # Predict every test major using that average
  baselinePred <- rep(
    baselineAverage,
    nrow(testData)
  )
  
  # Calculate RMSE for this fold
  foldRMSE <- calculateRMSE(
    testData$median_starting_salary,
    baselinePred
  )
  
  # Save predictions in their original positions
  testRows <- which(fold_id == k)
  allPredictions[testRows] <- baselinePred
  
  # Save fold results
  cvResults <- rbind(
    cvResults,
    data.frame(
      Fold = k,
      Training_Majors = nrow(trainData),
      Testing_Majors = nrow(testData),
      Baseline_Average = baselineAverage,
      RMSE = foldRMSE
    )
  )
}

# 6. Calculate overall cross-validation RMSE
overallRMSE <- calculateRMSE(
  majors$median_starting_salary,
  allPredictions
)

# 7. Display results
cat("\n5-FOLD CROSS-VALIDATION RESULTS\n")
print(cvResults)

cat("\nAverage Fold RMSE: $",
    round(mean(cvResults$RMSE), 2), "\n")

cat("Overall Cross-Validation RMSE: $",
    round(overallRMSE, 2), "\n")

# 8. Save results
write.csv(
  cvResults,
  "results/baseline_cv_results.csv",
  row.names = FALSE
)
