# =====================================================
# CSC 3220 - Random Forest (Broad Field + AI_Exposure)
# Author: Timothy Chow
# =====================================================
library(randomForest)
library(tidymodels)


# 1. Load and clean the data
majors_clean <- read.csv("data/processed/ai_salary_majors_clean.csv")

majors_clean <- majors_clean |>
  filter(
    !is.na(broad_field_short),
    !is.na(ai_exposure),
    !is.na(median_starting_salary),
    trimws(broad_field_short) != ""
  ) |>
  mutate(broad_field_short = trimws(broad_field_short))

cat("Total majors:", nrow(majors_clean), "\n")


# 2. Create 5 folds for cross-validation
set.seed(42)

majors_clean$fold_id <- sample(
  rep(1:5, length.out = nrow(majors_clean))
)


# With 285 majors, each fold should have 57 
table(majors_clean$fold_id)


# 3. Define the random forest model
forest_model <- rand_forest(
  mode = "regression",
  engine = "randomForest",
  mtry = 1,
  trees = 500
)

# 4. Create a table to hold the results for each fold
results <- data.frame(
  Fold = 1:5,
  Baseline_RMSE = NA,
  Forest_RMSE = NA,
  Unseen_Majors = NA
)


# 5. Train and test the model five times
for (k in 1:5) {
  
  # Hold out fold k for testing and train on the other four
  train_data <- majors_clean[majors_clean$fold_id != k, ]
  test_data <- majors_clean[majors_clean$fold_id == k,]
  
  # Treat broad field as a category
  train_data$broad_field_short <- factor(train_data$broad_field_short)
  
  
  # Match test field names to the fields seen during training
  # A field that was absent from the training becomes NA here
  test_data$broad_field_short <- factor(
    test_data$broad_field_short,
    levels = levels(train_data$broad_field_short)
  )
  
  # Baseline: predict the training group's average salary for every test major
  average_salary <- mean(train_data$median_starting_salary)
  baseline_predictions <- rep(average_salary, nrow(test_data))
  
  # Fit the random forest using only the training majors
  fitted_forest <- fit(
    forest_model,
    median_starting_salary ~ broad_field_short + ai_exposure,
    data = train_data
  )
  
  # Start every major at the baseline prediction
  forest_predictions <- baseline_predictions
  
  # Use the forest's prediction when the field appeared in training
  known_fields <- !is.na(test_data$broad_field_short)
  
  if(any(known_fields)){
    predictions <- predict(
      fitted_forest,
      new_data = test_data[known_fields, , drop = FALSE]
    )
    
    forest_predictions[known_fields] <- predictions$.pred
  }
  
  # Score the models against the actual salaries in this test fold
  actual <- test_data$median_starting_salary
  
  
  results$Baseline_RMSE[k] <- sqrt(mean((actual - baseline_predictions)^2))
  results$Forest_RMSE[k] <- sqrt(mean((actual - forest_predictions)^2))
  results$Unseen_Majors[k] <- sum(!known_fields)
}


# 6. Summarize and display the results


# Average the five RMSE values
baseline_rmse <- mean(results$Baseline_RMSE)
forest_rmse <- mean(results$Forest_RMSE)

cat("Average baseline RMSE: $", round(baseline_rmse, 0), "\n", sep = "")
cat("Average forest RMSE: $", round(forest_rmse, 0), "\n", sep = "")


# Put the averages of the RMSE values and the sum of Unseen_Majors into results
results[6, ] <- list(
  "Summary",
  baseline_rmse,
  forest_rmse,
  sum(results$Unseen_Majors)
)

# Keep full precision so values can be compared across models.
# Display rounded values in the console if desired, not the CSV.

print(results)

# 7. Save the results
write.csv(results, "results/random_forest_results.csv", row.names = FALSE)