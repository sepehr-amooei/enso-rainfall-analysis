# 🌧️ ENSO & Seasonal Rainfall Analysis — Brisbane, Australia

> Statistical modelling of the relationship between the El Niño Southern Oscillation (ENSO) and seasonal rainfall at Brisbane Aero station using R.

---

## 📌 Project Overview

This project investigates whether the **Southern Oscillation Index (SOI)** — a proxy measure for ENSO strength — can be used to predict **total seasonal rainfall** at the Brisbane Aero weather station (1949–2022).

ENSO has three phases:
- **El Niño** (SOI < −7) → hotter and drier conditions in eastern Australia
- **La Niña** (SOI > +7) → cooler and wetter conditions in eastern Australia
- **Neutral** (−7 ≤ SOI ≤ +7) → typical conditions

The analysis builds progressively from exploratory visualisation through to formal statistical models, covering simple linear regression, polynomial regression, one-way ANOVA, Tukey multiple comparisons, categorical regression, and a chi-square goodness-of-fit test.

---

## 📁 Repository Structure

```
enso-rainfall-analysis/
│
├── data/
│   ├── total_seasonal_rainfall.csv     # Seasonal rainfall totals at Brisbane Aero
│   └── seasonal_soi_data.csv           # Mean seasonal SOI values and ENSO phase
│
├── plots/
│   ├── 01_soi_vs_rainfall_faceted.png  # Faceted scatter plot — all seasons
│   ├── 02_residuals_vs_fitted.png      # Linear model diagnostics
│   ├── 03_qq_plot_linear.png           # Q-Q plot — linear model residuals
│   ├── 04_anova_qq_plot.png            # Q-Q plot — ANOVA residuals
│   └── 05_anova_residual_plot.png      # Residual plot — ANOVA model
│
├── Assignment2.R                        # Full R analysis script
└── README.md                            # This file
```

---

## 📊 Datasets

| File | Description | Source |
|------|-------------|--------|
| `total_seasonal_rainfall.csv` | Total seasonal precipitation (mm) at Brisbane Aero (1949–2022) | Bureau of Meteorology — GHCNd |
| `seasonal_soi_data.csv` | Mean seasonal SOI value and ENSO phase classification per season/year | Bureau of Meteorology |

Both datasets were merged by `Season` and `Year` to produce a combined dataset of **293 seasonal observations** across 74 years.

---

## 🔍 Analyses Performed

### 1. Data Preprocessing
- Loaded and merged two datasets using `left_join()` on `Season` and `Year`
- Converted `Season` and `Phase` to ordered factors with appropriate levels

### 2. Exploratory Visualisation
- Faceted scatter plot of SOI vs total seasonal precipitation for all four seasons
- Overlay of null model (`y ~ 1`) and linear model (`y ~ x`) using `geom_smooth()`

![Faceted scatter plot — SOI vs Rainfall by Season](plots/01_soi_vs_rainfall_faceted.png)

Summer showed the strongest visual evidence of a linear relationship between SOI and rainfall — the linear model line departed most clearly from the flat null model line.

---

### 3. Simple Linear Regression (Summer)
- Fitted `lm(total_seas_prcp ~ SeasonalSOI)` on Summer data (n = 73)
- Extracted parameter estimates, 95% confidence intervals, and R²
- Assessed model assumptions using residuals vs fitted and Q-Q plots

**Fitted model:**
```
ŷᵢ = 433.44 + 8.49 × SOIᵢ
```

| Parameter | Estimate | 95% CI | p-value |
|-----------|----------|--------|---------|
| β̂₀ (Intercept) | 433.44 mm | (383.22, 483.67) | < 2×10⁻¹⁶ |
| β̂₁ (Slope) | 8.49 mm/unit SOI | (3.15, 13.83) | 0.0023 |

**R² = 0.124** — SOI explains 12.4% of variability in Summer rainfall.

![Residuals vs Fitted — Linear Model](plots/02_residuals_vs_fitted.png)
![Normal Q-Q Plot — Linear Model](plots/03_qq_plot_linear.png)

---

### 4. Polynomial Regression
- Fitted quadratic model using `poly(SeasonalSOI, 2, raw = T)`
- Compared linear vs quadratic model using a partial F-test via `anova()`

**Fitted quadratic model:**
```
ŷᵢ = 394.67 + 8.67 × SOIᵢ + 0.44 × SOIᵢ²
```

| Model | R² | F-statistic | p-value |
|-------|-----|-------------|---------|
| Linear | 0.124 | 10.04 (df: 1, 71) | 0.002 |
| Quadratic | 0.188 | 8.12 (df: 2, 70) | 0.001 |

**Partial F-test:** F = 5.549, p = 0.021 → quadratic model is significantly better.

The positive quadratic term (β̂₂ = 0.44) means the curve bends upward — La Niña conditions drive rainfall up more steeply than El Niño drives it down, supporting the "wet gets wetter" hypothesis.

---

### 5. One-Way ANOVA — ENSO Phase
- Tested whether mean Summer rainfall differs across ElNino, Neutral, and LaNina phases
- Checked assumptions: independence, normality (Q-Q plot), constant variance (SD ratio, Bartlett's test)
- Applied Tukey's multiple comparisons to identify which phases differ

**ANOVA result:** F = 5.534 (df: 2, 70), p = 0.006 → significant difference across phases.

![ANOVA Residual Plot](plots/05_anova_residual_plot.png)
![ANOVA Q-Q Plot](plots/04_anova_qq_plot.png)

**Tukey's results:**

| Comparison | Difference | 95% CI | Adjusted p |
|------------|-----------|--------|------------|
| LaNina − ElNino | +199.18 mm | (16.21, 382.16) | 0.030 ✅ |
| LaNina − Neutral | +182.74 mm | (42.08, 323.40) | 0.008 ✅ |
| Neutral − ElNino | +16.44 mm | (−147.52, 180.41) | 0.969 ❌ |

**La Niña summers receive significantly more rainfall than both El Niño and Neutral summers.**

---

### 6. Categorical Regression
- Fitted `lm(total_seas_prcp ~ Phase)` with ElNino as reference category
- Results identical to ANOVA (F = 5.534, p = 0.006)

**Fitted equation:**
```
ŷᵢ = 376.23 + 16.44 × I(Neutral)ᵢ + 199.18 × I(LaNina)ᵢ
```

---

### 7. Chi-Square Goodness-of-Fit Test
- Tested whether ElNino, Neutral, and LaNina occur equally often in Summer
- H₀: each phase occurs with probability 1/3

| Phase | Observed | Expected |
|-------|----------|----------|
| ElNino | 13 | 24.33 |
| Neutral | 40 | 24.33 |
| LaNina | 20 | 24.33 |

**Result:** X² = 16.137, df = 2, p = 0.0003 → phases do not occur equally often. Neutral is over-represented and ElNino is under-represented in Summer.

---

## 🔑 Key Findings

1. **SOI is a statistically significant predictor of Summer rainfall** at Brisbane Aero (linear model: F = 10.04, p = 0.002)
2. **The quadratic model is preferred** over the linear model (partial F-test: p = 0.021), supporting the asymmetric rainfall response to ENSO
3. **La Niña summers produce significantly more rainfall** than both El Niño (+199 mm) and Neutral (+183 mm) summers
4. **El Niño and Neutral summers do not differ significantly** in mean rainfall (Tukey p = 0.969)
5. **SOI explains only 12–19% of Summer rainfall variability** — other climatic factors play a major role
6. **ENSO phases do not occur equally often** in Summer — Neutral dominates (40 of 73 summers)

---

## 🛠️ Tools and Technologies

| Tool | Purpose |
|------|---------|
| R | Primary analysis environment |
| tidyverse | Data manipulation and visualisation |
| ggplot2 | All plots and visualisations |
| broom | Tidy model summaries (`glance()`, `tidy()`) |
| base R stats | `lm()`, `aov()`, `TukeyHSD()`, `chisq.test()`, `confint()`, `predict()`, `anova()` |

---

## ⚖️ Ethical Considerations

- All data is publicly available from the Bureau of Meteorology and sourced through the GHCNd network
- No personal or sensitive data is used in this analysis
- Results are presented with appropriate uncertainty (confidence intervals, p-values, R²) to avoid overstatement of predictive ability
- The low R² values (12–19%) are clearly reported — the models are statistically significant but not highly precise predictors

---

## 👤 Author

**Sepehr Amooeinejad**
- GitHub: [@sepehr-amooei](https://github.com/sepehr-amooei)
- Email: sepehramooei@gmail.com

---

## 📄 License

This project is licensed under the MIT License — feel free to use and adapt the code with attribution.

---

*Analysis completed as part of MXN500 Introduction to Statistics for Data Science — Queensland University of Technology (QUT)*
