
# ============================================================
# CSC 3220 - AI Exposure and Starting Salary Visualizations
# Authors: Lucas and Emmanuel Zuniga
# ============================================================

# 1. Load libraries
library(ggplot2)
library(dplyr)
library(ggrepel)

# 2. Load cleaned dataset
cleanMajor <- read.csv(
  "data/processed/ai_salary_majors_clean.csv"
)

# Set seed for reproducibility
set.seed(42)

# ============================================================
# 3. Prepare Data
# ============================================================

# Dataset for bar chart and dot plot
fieldData <- cleanMajor %>%
  filter(
    !is.na(broad_field_short),
    !is.na(median_starting_salary),
    trimws(broad_field_short) != ""
  )

# Dataset for scatter plot
plotData <- cleanMajor %>%
  filter(
    !is.na(ai_exposure),
    !is.na(median_starting_salary)
  )

# Calculate overall average of major-level median salaries
averageSalary <- mean(
  fieldData$median_starting_salary
)

# Calculate median starting salary by broad field
medianMajorMoney <- fieldData %>%
  group_by(broad_field_short) %>%
  summarise(
    MedStartSalary = median(median_starting_salary),
    NumberOfMajors = n(),
    .groups = "drop"
  ) %>%
  arrange(desc(MedStartSalary))

print(medianMajorMoney)


# ============================================================
# FIGURE 1 - Median Starting Salary by Broad Field
# Author: Lucas
# Template provided by Philip N.
# ============================================================

fancyplot <- ggplot(
  medianMajorMoney,
  aes(
    x = reorder(broad_field_short, MedStartSalary),
    y = MedStartSalary
  )
) +
  
  # Single color for all bars
  geom_col(
    fill = "#547C99",
    width = 0.7
  ) +
  
  # Salary labels
  geom_text(
    aes(label = scales::dollar(MedStartSalary, accuracy = 1)),
    hjust = -0.15,
    size = 4.5,
    color = "#333333"
  ) +
  
  coord_flip() +
  
  labs(
    title = "Median Starting Salary by Broad Field",
    x = "Broad Field of Study",
    y = "Median Starting Salary",
    
    caption = paste0(
      "Figure 1. Median starting salary by broad field ",
      "of study one year after graduation.\n",
      "Each bar represents the median of major-level ",
      "starting salaries within a broad field."
    )
  ) +
  
  scale_y_continuous(
    labels = scales::label_dollar(),
    expand = expansion(mult = c(0, 0.20))
  ) +
  
  theme_minimal(base_size = 16) +
  
  theme(
    panel.grid.minor = element_blank(),
    panel.grid.major.y = element_blank(),
    
    plot.title = element_text(
      face = "bold",
      size = 24,
      margin = ggplot2::margin(b = 15)
    ),
    
    axis.title = element_text(
      size = 18,
      face = "bold",
      color = "grey20"
    ),
    
    axis.title.x = element_text(
      margin = ggplot2::margin(t = 15)
    ),
    
    axis.title.y = element_text(
      margin = ggplot2::margin(r = 15)
    ),
    
    axis.text = element_text(
      size = 14,
      color = "grey25"
    ),
    
    plot.caption = element_text(
      size = 13,
      color = "grey30",
      hjust = 0,
      lineheight = 1.2,
      margin = ggplot2::margin(t = 18)
    ),
    
    plot.background = element_rect(
      fill = "white",
      color = NA
    ),
    
    plot.margin = ggplot2::margin(25, 30, 20, 25)
  )

# Display Figure 1
if (.Platform$OS.type == "windows") {
  windows(width = 14, height = 12)
}

print(fancyplot)

# Save Figure 1
ggsave(
  "figures/figure_1_median_salary_by_field.png",
  plot = fancyplot,
  width = 14,
  height = 12,
  units = "in",
  dpi = 300,
  bg = "white"
)


# ============================================================
# FIGURE 2 - AI Exposure and Starting Salary
# Author: Emmanuel Zuniga
# ============================================================

# Find the column containing major names
possibleMajorColumns <- c(
  "major_name",
  "major",
  "major_title",
  "cip_title",
  "CIPTitle",
  "ciptitle",
  "cip_name",
  "program_name",
  "field_of_study"
)

majorColumn <- intersect(
  possibleMajorColumns,
  names(plotData)
)

# Check that the major name column exists
if (length(majorColumn) == 0) {
  stop(
    paste(
      "Major name column not found. Available columns:",
      paste(names(plotData), collapse = ", ")
    )
  )
}

# Create labels for individual majors
plotData <- plotData %>%
  mutate(
    plot_label = as.character(.data[[majorColumn[1]]]),
    row_id = row_number()
  )

# Select six majors to highlight
labelMajors <- bind_rows(
  
  # Two highest starting salaries
  plotData %>%
    slice_max(
      median_starting_salary,
      n = 2,
      with_ties = FALSE
    ),
  
  # Two lowest starting salaries
  plotData %>%
    slice_min(
      median_starting_salary,
      n = 2,
      with_ties = FALSE
    ),
  
  # Lowest AI exposure
  plotData %>%
    slice_min(
      ai_exposure,
      n = 1,
      with_ties = FALSE
    ),
  
  # Highest AI exposure
  plotData %>%
    slice_max(
      ai_exposure,
      n = 1,
      with_ties = FALSE
    ),
  
  # Additional candidates if duplicates occur
  plotData %>%
    slice_min(
      ai_exposure,
      n = 6,
      with_ties = FALSE
    )
  
) %>%
  distinct(row_id, .keep_all = TRUE) %>%
  slice_head(n = 6)


# Create scatter plot.  Figure 2 uses two distinct reference lines:
#   Blue solid line = least-squares regression (salary ~ AI exposure)
#   Green dashed line = mean of major-level one-year starting salaries
# Both are descriptive reference lines, NOT cross-validated model results.
scatterAverageSalary <- mean(plotData$median_starting_salary)

salaryExposurePlot <- ggplot(
  plotData,
  aes(
    x = ai_exposure,
    y = median_starting_salary
  )
) +
  
  # Ordinary least-squares trend line (blue solid reference)
  geom_smooth(
    method = "lm",
    formula = y ~ x,
    se = FALSE,
    color = "#2F6EAB",
    linewidth = 1.2
  ) +
  
  # Overall average (drawn AFTER the trend, so its green dashes are
  # visible even when the two lines are almost exactly horizontal)
  geom_hline(
    yintercept = scatterAverageSalary,
    color = "#28865B",
    linetype = "dashed",
    linewidth = 1.05
  ) +
  
  # All college majors
  geom_point(
    color = "#547C99",
    alpha = 0.50,
    size = 2.5
  ) +
  
  # Highlight selected majors
  geom_point(
    data = labelMajors,
    color = "#C46528",
    size = 4
  ) +
  
  # Labels for selected majors
  geom_label_repel(
    data = labelMajors,
    aes(label = plot_label),
    
    size = 4.5,
    color = "#333333",
    fill = "white",
    label.size = NA,
    
    label.padding = grid::unit(0.3, "lines"),
    box.padding = 1,
    point.padding = 0.6,
    
    segment.color = "grey55",
    segment.size = 0.4,
    min.segment.length = 0,
    
    max.overlaps = Inf,
    max.time = 3,
    seed = 42
  ) +
  
  labs(
    title = "AI Exposure and Starting Salary",
    subtitle = paste0(
      "Each dot represents one college major | Overall mean: ",
      scales::dollar(scatterAverageSalary, accuracy = 1)
    ),
    
    x = "AI Exposure Score",
    y = "Median Starting Salary",
    
    caption = paste0(
      "Figure 2. Relationship between AI occupational exposure ",
      "and median starting salary one year after graduation.\n",
      "Blue line = ordinary least-squares trend; ",
      "green dashed line = average of major-level starting salaries.\n",
      "Six majors with extreme salary or AI exposure ",
      "values are highlighted."
    )
  ) +
  
  scale_y_continuous(
    labels = scales::label_dollar(
      scale = 0.001,
      suffix = "k",
      accuracy = 1
    ),
    breaks = scales::breaks_pretty(n = 5),
    expand = expansion(mult = c(0.12, 0.18))
  ) +
  
  scale_x_continuous(
    breaks = scales::breaks_pretty(n = 5),
    expand = expansion(mult = 0.15)
  ) +
  
  theme_minimal(base_size = 16) +
  
  theme(
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    
    panel.grid.major.y = element_line(
      color = "#E5E5E5",
      linewidth = 0.5
    ),
    
    plot.title = element_text(
      face = "bold",
      size = 24,
      margin = ggplot2::margin(b = 8)
    ),
    
    plot.subtitle = element_text(
      size = 16,
      color = "grey35",
      margin = ggplot2::margin(b = 20)
    ),
    
    axis.title = element_text(
      size = 18,
      face = "bold",
      color = "grey20"
    ),
    
    axis.title.x = element_text(
      margin = ggplot2::margin(t = 15)
    ),
    
    axis.title.y = element_text(
      margin = ggplot2::margin(r = 15)
    ),
    
    axis.text = element_text(
      size = 14,
      color = "grey25"
    ),
    
    plot.caption = element_text(
      hjust = 0,
      color = "grey30",
      size = 13,
      lineheight = 1.2,
      margin = ggplot2::margin(t = 18)
    ),
    
    plot.background = element_rect(
      fill = "white",
      color = NA
    ),
    
    plot.margin = ggplot2::margin(25, 30, 20, 25)
  )

# Display Figure 2
if (.Platform$OS.type == "windows") {
  windows(width = 14, height = 9)
}

print(salaryExposurePlot)

# Save Figure 2
ggsave(
  "figures/figure_2_ai_exposure_vs_starting_salary.png",
  plot = salaryExposurePlot,
  width = 14,
  height = 9,
  units = "in",
  dpi = 300,
  bg = "white"
)


# ============================================================
# FIGURE 3 - Starting Salary by Broad Field of Study
# Author: Emmanuel Zuniga
# ============================================================

fieldSalaryPlot <- ggplot(
  medianMajorMoney,
  aes(
    x = MedStartSalary,
    y = reorder(broad_field_short, MedStartSalary)
  )
) +
  
  # Overall average salary reference line
  geom_vline(
    xintercept = averageSalary,
    color = "#28865B",
    linetype = "dashed",
    linewidth = 1.1
  ) +
  
  # Dots representing each broad field
  geom_point(
    color = "#547C99",
    size = 4
  ) +
  
  labs(
    title = "Starting Salary by Broad Field of Study",
    
    subtitle = paste0(
      "Median of major-level salaries | Overall average: ",
      scales::dollar(averageSalary, accuracy = 1)
    ),
    
    x = "Median Starting Salary",
    y = "Broad Field of Study",
    
    caption = paste0(
      "Figure 3. Median starting salary by broad field ",
      "of study one year after graduation.\n",
      "Each dot represents the median of major-level ",
      "starting salaries within a broad field.\n",
      "The dashed line represents the overall mean ",
      "of major-level median salaries."
    )
  ) +
  
  scale_x_continuous(
    labels = scales::label_dollar(
      scale = 0.001,
      suffix = "k",
      accuracy = 1
    ),
    breaks = scales::breaks_pretty(n = 6),
    expand = expansion(mult = c(0.05, 0.12))
  ) +
  
  theme_minimal(base_size = 16) +
  
  theme(
    panel.grid.minor = element_blank(),
    panel.grid.major.y = element_blank(),
    
    panel.grid.major.x = element_line(
      color = "#E5E5E5",
      linewidth = 0.5
    ),
    
    plot.title = element_text(
      face = "bold",
      size = 24,
      margin = ggplot2::margin(b = 8)
    ),
    
    plot.subtitle = element_text(
      size = 16,
      color = "grey35",
      margin = ggplot2::margin(b = 20)
    ),
    
    axis.title = element_text(
      size = 18,
      face = "bold",
      color = "grey20"
    ),
    
    axis.title.x = element_text(
      margin = ggplot2::margin(t = 15)
    ),
    
    axis.title.y = element_text(
      margin = ggplot2::margin(r = 15)
    ),
    
    axis.text.x = element_text(
      size = 15,
      color = "grey25"
    ),
    
    axis.text.y = element_text(
      size = 14,
      color = "grey25"
    ),
    
    plot.caption = element_text(
      hjust = 0,
      color = "grey30",
      size = 13,
      lineheight = 1.2,
      margin = ggplot2::margin(t = 18)
    ),
    
    plot.background = element_rect(
      fill = "white",
      color = NA
    ),
    
    plot.margin = ggplot2::margin(25, 30, 20, 25)
  )

# Display Figure 3
if (.Platform$OS.type == "windows") {
  windows(width = 14, height = 12)
}

print(fieldSalaryPlot)

# Save Figure 3
ggsave(
  "figures/figure_3_starting_salary_by_broad_field.png",
  plot = fieldSalaryPlot,
  width = 14,
  height = 12,
  units = "in",
  dpi = 300,
  bg = "white"
)


# ============================================================
# Completion Message
# ============================================================

cat("\nAll three figures created and saved successfully.\n")
