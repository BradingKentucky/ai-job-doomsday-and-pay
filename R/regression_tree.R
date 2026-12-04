# ============================================================
# CSC 3220 - Regression Tree (5-Fold Cross-Validation)
# Based on Lucas Combs's RegressionTree.R and RegTreeCompare.R.
# Original approaches are preserved in legacy/ for reference.
#
# Target: median_starting_salary
# Predictors: n_occupations + ai_exposure
# Evaluation: the SAME seed-42, balanced 5 folds as other models.
# Internal rpart pruning is selected using TRAINING data only.
# ============================================================

if (!requireNamespace("rpart", quietly = TRUE)) {
  stop("Install the rpart package: install.packages('rpart')")
}
if (!requireNamespace("rpart.plot", quietly = TRUE)) {
  stop("Install rpart.plot: install.packages('rpart.plot')")
}

majors <- read.csv("data/processed/ai_salary_majors_clean.csv",
                   colClasses = c(cip4 = "character"))
required <- c("median_starting_salary", "n_occupations", "ai_exposure")
model_data <- majors[stats::complete.cases(majors[required]), , drop = FALSE]
cat("Regression tree majors:", nrow(model_data), "\n")

set.seed(42)
fold_id <- sample(rep(1:5, length.out = nrow(model_data)))

rmse <- function(actual, predicted) sqrt(mean((actual - predicted)^2))
mae <- function(actual, predicted) mean(abs(actual - predicted))

cv_results <- do.call(rbind, lapply(1:5, function(k) {
  train <- model_data[fold_id != k, , drop = FALSE]
  test  <- model_data[fold_id == k, , drop = FALSE]

  # Baseline must be calculated from each fold's training set.
  train_mean <- mean(train$median_starting_salary)
  baseline_pred <- rep(train_mean, nrow(test))

  tree <- rpart::rpart(
    median_starting_salary ~ n_occupations + ai_exposure,
    data = train, method = "anova"
  )
  cp <- tree$cptable[which.min(tree$cptable[, "xerror"]), "CP"]
  tree <- rpart::prune(tree, cp = cp)
  tree_pred <- predict(tree, newdata = test)

  data.frame(
    Fold = k, Training_Majors = nrow(train), Testing_Majors = nrow(test),
    Baseline_RMSE = rmse(test$median_starting_salary, baseline_pred),
    Tree_RMSE = rmse(test$median_starting_salary, tree_pred),
    Baseline_MAE = mae(test$median_starting_salary, baseline_pred),
    Tree_MAE = mae(test$median_starting_salary, tree_pred)
  )
}))

print(cv_results)
cat("Average baseline RMSE: $", round(mean(cv_results$Baseline_RMSE), 2), "\n")
cat("Average regression tree RMSE: $", round(mean(cv_results$Tree_RMSE), 2), "\n")
cat("Average regression tree MAE: $", round(mean(cv_results$Tree_MAE), 2), "\n")
write.csv(cv_results, "results/regression_tree_cv_results.csv", row.names = FALSE)

# Visual ONLY: fitted on ALL rows after CV evaluation to illustrate the tree.
# This tree diagram is not the held-out test model used for CV scoring.
set.seed(42)
full_tree <- rpart::rpart(
  median_starting_salary ~ n_occupations + ai_exposure,
  data = model_data, method = "anova"
)
full_cp <- full_tree$cptable[
  which.min(full_tree$cptable[, "xerror"]), "CP"
]
full_tree <- rpart::prune(full_tree, cp = full_cp)
png("figures/regression_tree_full_data.png", width = 1600,
    height = 1100, res = 160)
rpart.plot::rpart.plot(full_tree, main = "Regression Tree (Full-Data Fit)")
dev.off()
cat("Regression tree figure saved to figures/regression_tree_full_data.png\n")
