# Which College Majors Are Safest from AI — and Do They Pay Well?

CSC 3220 team project analyzing AI occupational exposure and starting salaries across 285 college majors using R.

## How to run

1. Clone or download this repository, then open `ai-job-doomsday-and-pay.Rproj` in RStudio.
2. In the **RStudio Console**, install the required packages (only needed once):

   ```r
   install.packages(c("dplyr", "ggplot2", "ggrepel", "scales",
                      "tidymodels", "randomForest", "rpart", "rpart.plot"))
   ```

3. Run the entire project from the project directory:

   ```r
   source("R/run_all.R")
   ```

The script cleans the dataset, evaluates five models using cross-validation (baseline, broad-field linear regression, multiple linear regression, regression tree, and random forest), and generates plots.

## Where to find the results

- `data/raw/`: original dataset; `data/processed/`: cleaned dataset
- `R/`: analysis scripts and the run-all script
- `results/`: model evaluation CSVs, including `model_comparison.csv`
- `figures/`: generated graphs
- `legacy/`: earlier regression-tree scripts kept for reference

**Data source:** [TidyTuesday, October 20, 2026](https://github.com/rfordatascience/tidytuesday/tree/main/data/2026/2026-10-20).
