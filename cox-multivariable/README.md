# Cox Proportional Hazards Models for Overall Cancer-Specific Survival

Univariable and multivariable Cox regression testing whether molecular subtype is prognostic once race, clinical stage and tumor grade are accounted for.

This analysis is part of the work published in:

> Walch HS\*, Borpatragohain R\*, Jee J, et al. Clinical Implications of The Cancer Genome Atlas Molecular Classification System in Esophagogastric Cancer. *Clin Cancer Res.* 2025;31(10):1912-1921. doi:[10.1158/1078-0432.CCR-24-3473](https://doi.org/10.1158/1078-0432.CCR-24-3473) (\*co-first authors)

---

# The Question

A Kaplan-Meier curve compares subtypes without adjusting for anything else. MSI and EBV tumors are also diagnosed at earlier stages, so their better survival could simply reflect stage. The Cox model asks whether subtype still matters among patients of the same race, stage and grade.

# Method

1. **Univariable models.** One Cox model per variable: clinical stage, tumor grade, race, molecular subtype.
2. **Multivariable model.** All four variables together. Each hazard ratio is then adjusted for the other three.
3. **Proportional hazards check.** `cox.zph()` tests, from the scaled Schoenfeld residuals, whether each hazard ratio is constant over follow-up. A small p-value for a variable suggests its effect changes over time.
4. **Forest plot** of the multivariable model with `ggforest()`.

# Reading the Output

- **Hazard ratio (HR)** above 1 means a higher rate of cancer-related death than the reference group; below 1 means a lower rate.
- **Reference groups:** White, Stage 1, Grade 1/2, CIN.
- A 95% confidence interval that does not include 1 corresponds to p < 0.05.
- The **concordance index** is the share of patient pairs in which the model ranks survival correctly (0.5 = chance, 1 = perfect).

# Missing Values

`coxph()` drops any patient with a missing value in a variable of the model. Race is not recorded for every patient, so the multivariable model is fitted on fewer patients than the cohort, and R reports the number dropped. In the forest plot, the N beside each level is counted from the full dataset, which is why the race rows add up to fewer patients than the other variables.

# Example Output

![Cox multivariable forest plot](GitHub_Cox_Multivariable.png)

*Figure generated from synthetic data.*

# Files

```text
cox-multivariable/
├── README.md
├── cox_ocss_multivariable.R
└── GitHub_Cox_Multivariable.png
```

# Data Availability

The clinical data from the study are patient records and are not in this repository.

The script reads a synthetic dataset from the `data/` folder, created by `data/make_synthetic.py` with invented values. The figure on this page was generated from that synthetic dataset. It shows what the code produces and is not a result from the published study.

To run the script, start from the repository root so that the `data/` path resolves.
