# Runs every analysis script in order, from the project root.
# Usage: Rscript run_all.R

# RegressionTree.R calls install.packages() on every run, which needs the
# network and asks for a CRAN mirror in a bare terminal. Skip installing.
install.packages <- function(...) invisible(NULL)

scripts <- c(
  "R/clean_data.R",
  "R/multiple_linear_regression.R",
  "random_forest.R",
  "RegressionTree.R",
  "RegTreeCompare.R",
  "R/plot_maker.R"
)

failed <- character(0)

for (script in scripts) {
  cat("\n=== ", script, " ===\n", sep = "")
  status <- tryCatch({
    # source() shares one session, so majors carries into later scripts
    source(script, echo = FALSE, print.eval = TRUE)
    "ok"
  }, error = function(e) {
    paste("FAILED:", conditionMessage(e))
  })
  cat(status, "\n")
  if (startsWith(status, "FAILED")) failed <- c(failed, script)
}

cat("\n", length(scripts) - length(failed), " of ", length(scripts),
    " scripts completed\n", sep = "")
if (length(failed)) cat("Failed:", paste(failed, collapse = ", "), "\n")

