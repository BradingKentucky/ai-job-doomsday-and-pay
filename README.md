# Which College Majors Are Safest from AI — and Do They Pay Well?

CSC 3220 (Fall 2026) team project examining **occupational AI exposure** and **median starting salary one year after graduation** for 285 U.S. college majors. This project uses R. **AI exposure is not a measured probability of job loss**, and the analysis is descriptive/predictive rather than a causal estimate.

## 1. Requirements

- R and RStudio (the team report notes R **4.5.1**; verify your installed version using `R.version.string`).
- Internet access the first time you install packages (not required just to load the included CSV files).
- Install the required R packages **once**, from the **R Console**:

```r
install.packages(c(
  "dplyr", "ggplot2", "ggrepel", "scales",
  "tidymodels", "randomForest", "rpart", "rpart.plot"
))
```

`stats`, `utils`, `grid`, and `base` are included with R. The random forest uses `tidymodels`/`parsnip` with the `randomForest` engine.

## 2. Open the project

1. Clone this GitHub repository, or unzip the project into a new folder.
2. Double-click **`ai-job-doomsday-and-pay.Rproj`** to open it in RStudio.
3. Confirm the working directory contains `data/`, `R/`, and `README.md`:

```r
getwd()
file.exists("data/raw/ai_salary_majors.csv")  # should print TRUE
```

**Do not** use `setwd()` to point to a different folder. All script paths are relative to the project root.

## 3. One-command run (recommended)

From the RStudio **Console**, run:

```r
source("R/run_all.R")
```

This will check for missing packages and then execute cleaning, the five models, all exploratory plots, and a comparison chart. Generated output is stored under `results/` and `figures/`. If an R package is missing, follow the installation command shown in the error and rerun.

## 4. Run individual scripts (in this order)

First create/update the processed dataset:

```r
source("R/clean_data.R")
```

Then run any model separately:

```r
source("R/baseline_model.R")
source("R/broad_field_regression.R")
source("R/multiple_linear_regression.R")
source("R/regression_tree.R")
source("R/random_forest.R")
```

To generate the exploratory plots and **after all models** create a comparison:

```r
source("R/plot_maker.R")
source("R/compare_models.R")
```

Each active script loads its own dataset; you **do not need** to load `majors` in the global R environment or run the scripts by clicking individual lines. The regression tree scripts in `legacy/` are preserved older approaches; they depend on prior state or use a different split, so **do not use them for the final five-model RMSE comparison**.

## 5. Directory guide

```text
ai-job-doomsday-and-pay/
├── ai-job-doomsday-and-pay.Rproj
├── README.md
├── .gitignore
├── data/
│   ├── raw/ai_salary_majors.csv
│   └── processed/ai_salary_majors_clean.csv
├── R/
│   ├── run_all.R                   # one-command workflow
│   ├── clean_data.R               # clean and validate source data
│   ├── baseline_model.R           # training-mean baseline, 5-fold CV
│   ├── broad_field_regression.R   # broad-field categorical linear model
│   ├── multiple_linear_regression.R  # broad field + AI exposure
│   ├── regression_tree.R          # n_occupations + AI exposure; 5-fold CV
│   ├── random_forest.R            # broad field + AI exposure; 5-fold CV
│   ├── plot_maker.R               # original exploratory figures
│   └── compare_models.R           # final RMSE table and bar plot
├── results/                       # CV output tables and predictions
├── figures/                       # exploratory plots, prediction plots, tree
└── legacy/                        # original tree scripts retained for reference
```

## 6. Expected output files

| Script | Output file(s) |
| --- | --- |
| `clean_data.R` | `data/processed/ai_salary_majors_clean.csv` |
| `baseline_model.R` | `results/baseline_cv_results.csv` |
| `broad_field_regression.R` | `results/broad_field_regression_results.csv`, `results/broad_field_cv_predictions.csv`, `figures/broad_field_actual_vs_predicted.png` |
| `multiple_linear_regression.R` | `results/multiple_linear_regression_cv_results.csv` |
| `regression_tree.R` | `results/regression_tree_cv_results.csv`, `figures/regression_tree_full_data.png` |
| `random_forest.R` | `results/random_forest_results.csv` |
| `plot_maker.R` | `figures/figure_1_median_salary_by_field.png`, `figures/figure_2_ai_exposure_vs_starting_salary.png`, `figures/figure_3_starting_salary_by_broad_field.png` |
| `compare_models.R` | `results/model_comparison.csv`, `figures/model_rmse_comparison.png` |

The supplied folder includes previously generated team outputs for the models that had CSV results. **Run the scripts yourself in RStudio to refresh them**. The new tree CV results and combined comparison are generated only after running the workflow. Figure 2 has been updated to display a **blue least-squares trend line** and **green dashed overall mean salary reference**, matching the report description; its six highlighted majors remain unchanged. The supplied Figure 2 PNG was recreated as a preview from the same cleaned CSV, but **running `R/plot_maker.R` in RStudio creates the authoritative ggplot version**.

## 7. Evaluation and comparison notes

- Models predict `median_starting_salary` using 285 majors (if the required model columns contain no missing observations).
- Baseline, broad-field regression, multiple regression, random forest, and the revised regression tree all construct balanced **5-fold cross-validation** with `set.seed(42)` and `sample(rep(1:5, length.out = nrow(data)))`.
- In each fold, fit the model on 4/5 of the majors and score on the held-out fifth. Report the **mean of five fold RMSEs**, in dollars; lower is better.
- The baseline is recomputed using training-fold mean salary, not the whole dataset's mean.
- Broad-field regression and multiple regression use the training mean to predict test majors whose categorical broad field did not appear in training.
- The random forest uses the same unseen-field fallback and its existing settings (`mtry = 1`, `trees = 500`).
- The regression tree retains its author's predictors **`n_occupations` and `ai_exposure`** and is pruned using training data. Its new five-fold results are comparable on the same held-out folds, but differences across models mix **predictor choice** with **algorithm choice**.
- R-squared from a full-data `lm()` summary is **not** the same quantity as cross-validated RMSE.
- The scripts assume all 285 rows are eligible for each model; the comparison script warns if baseline fold scores disagree.

### Previously obtained values (verify by rerunning)

| Model | Mean five-fold RMSE |
| --- | ---: |
| Mean-salary baseline | $17,426.62 |
| Broad-field linear regression | $12,468.87 |
| Multiple linear regression (broad field + AI exposure) | $12,617.95 |
| Random forest (broad field + AI exposure) | $12,938 (previous saved CSV, rounded) |
| Regression tree (`n_occupations` + AI exposure) | **Recalculate with `R/regression_tree.R`** |

The original regression tree's one-off 80/20 split does **not** provide a comparable value for this table. Exact random-forest results depend on installed package versions. The model-comparison file uses the latest results generated by the scripts.

## 8. Data provenance

- TidyTuesday dataset (2026-10-20): https://github.com/rfordatascience/tidytuesday/tree/main/data/2026/2026-10-20
- U.S. Department of Education College Scorecard: https://collegescorecard.ed.gov/data/
- AI Occupational Exposure (AIOE): https://github.com/AIOE-Data/AIOE
- NCES CIP code resources: https://nces.ed.gov/ipeds/cipcode/

The included `data/raw/ai_salary_majors.csv` is the input. The cleaning script trims character fields, validates `cip4` codes, checks missing values and potential IQR outliers, keeps plausible values, and writes the processed copy. Eight four-year salary entries are missing; the target (one-year salary) is present for all 285 rows.

## 9. Contributions and safe collaboration

Each model/script retains the relevant teammate's byline where supplied. The regression-tree 5-fold script is a reproducibility revision based on Lucas's two original scripts in `legacy/`; **the team should review and approve this change** before presenting its results. Keep the contribution table in the final report accurate.

For GitHub changes: work on your feature branch, run the workflow, check `git status` and `git diff`, commit reviewed changes, push the branch, and open a pull request into `main`. Never commit credentials or `.Rproj.user/` files. If you already cloned the repository, copy these organized **project contents** into your clone, preserving its `.git/` folder; do not replace your clone with this ZIP.

## 10. Verification status

These files were reviewed for paths, structure, and R code dependencies. **The R scripts have not been executed in the preparation environment**, because R is not installed there. Before submitting, run `source("R/run_all.R")` on a team member's RStudio installation and confirm all output files are regenerated without errors. Report numbers should come from those confirmed runs.
