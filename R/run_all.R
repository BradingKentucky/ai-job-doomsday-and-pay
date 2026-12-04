# ============================================================
# CSC 3220 - Reproduce data cleaning, plots, and all 5 models
# Open ai-job-doomsday-and-pay.Rproj FIRST.
# Then: source("R/run_all.R")
# ============================================================

if (!file.exists("data/raw/ai_salary_majors.csv")) {
  stop("Open ai-job-doomsday-and-pay.Rproj first and run from its root folder.")
}
packages <- c("dplyr", "ggplot2", "ggrepel", "scales",
              "randomForest", "tidymodels", "rpart", "rpart.plot")
missing_packages <- packages[!vapply(packages, requireNamespace,
                                     quietly = TRUE, FUN.VALUE = logical(1))]
if (length(missing_packages)) {
  stop("Install required R packages first: install.packages(c(",
       paste(sprintf('"%s"', missing_packages), collapse = ", "), "))")
}

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
dir.create("results", recursive = TRUE, showWarnings = FALSE)
dir.create("figures", recursive = TRUE, showWarnings = FALSE)

scripts <- c(
  "R/clean_data.R",
  "R/baseline_model.R",
  "R/broad_field_regression.R",
  "R/multiple_linear_regression.R",
  "R/regression_tree.R",
  "R/random_forest.R",
  "R/plot_maker.R",
  "R/compare_models.R"
)
for (script in scripts) {
  cat("\n================== RUNNING:", script, "==================\n")
  # Each script gets its own variables, so teammates' model objects don't collide.
  source(script, local = new.env(parent = globalenv()))
}
cat("\nAll scripts completed. Check results/ and figures/.\n")
