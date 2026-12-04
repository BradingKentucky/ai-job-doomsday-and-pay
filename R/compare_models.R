# ============================================================
# CSC 3220 - Five-model cross-validation comparison
# Requires all five model scripts to have completed successfully.
# The comparison uses the unweighted MEAN of the 5 fold RMSEs.
# ============================================================

library(ggplot2)

get_folds <- function(path) {
  if (!file.exists(path)) stop("Missing results: ", path)
  x <- read.csv(path, stringsAsFactors = FALSE)
  x[!is.na(suppressWarnings(as.integer(x$Fold))), , drop = FALSE]
}
base  <- get_folds("results/baseline_cv_results.csv")
field <- get_folds("results/broad_field_regression_results.csv")
multi <- get_folds("results/multiple_linear_regression_cv_results.csv")
tree  <- get_folds("results/regression_tree_cv_results.csv")
forest<- get_folds("results/random_forest_results.csv")

# Check there are exactly 5 folds in each model's output.
stopifnot(nrow(base) == 5, nrow(field) == 5, nrow(multi) == 5,
          nrow(tree) == 5, nrow(forest) == 5)

baseline_per_fold <- base$RMSE
check_same_baseline <- function(other, label) {
  if (max(abs(other - baseline_per_fold)) > 0.01) {
    warning(label, " uses a different baseline: verify common data/order/folds")
  }
}
check_same_baseline(field$Baseline_RMSE, "Broad field")
check_same_baseline(multi$Baseline_RMSE, "Multiple regression")
check_same_baseline(tree$Baseline_RMSE, "Regression tree")
check_same_baseline(forest$Baseline_RMSE, "Random forest")

comparison <- data.frame(
  Model = c("Mean-salary baseline", "Broad-field linear regression",
            "Multiple linear regression", "Regression tree", "Random forest"),
  Average_RMSE = c(mean(base$RMSE), mean(field$Field_RMSE),
                   mean(multi$Regression_RMSE), mean(tree$Tree_RMSE),
                   mean(forest$Forest_RMSE))
)
comparison$RMSE_Reduction_Percent <- 100 * (
  1 - comparison$Average_RMSE / comparison$Average_RMSE[1]
)
print(comparison)
write.csv(comparison, "results/model_comparison.csv", row.names = FALSE)

chart <- ggplot(
  comparison,
  aes(x = reorder(Model, Average_RMSE), y = Average_RMSE)
) +
  geom_col(fill = "#547C99", width = 0.65) +
  coord_flip() +
  scale_y_continuous(labels = scales::label_dollar()) +
  labs(title = "Five-Model RMSE Comparison",
       subtitle = "Average of five held-out fold RMSE values (lower is better)",
       x = NULL, y = "Average RMSE ($)",
       caption = paste("Models use different feature sets.",
         "This comparison does not isolate the effect of algorithm choice.")) +
  theme_minimal(base_size = 13)
print(chart)
ggsave("figures/model_rmse_comparison.png", chart,
       width = 11, height = 6.5, dpi = 300, bg = "white")
