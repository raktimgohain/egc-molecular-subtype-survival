# Survival Analysis by Molecular Subtype in Esophagogastric Cancer

![R](https://img.shields.io/badge/language-R-blue)
![Survival Analysis](https://img.shields.io/badge/statistics-survival--analysis-green)

This repository contains the survival analysis workflows for a study of the TCGA molecular subtypes (CIN, GS, MSI, EBV) in esophagogastric adenocarcinoma: Kaplan-Meier estimation, Cox proportional hazards regression, and cumulative incidence with a competing risk.

The analyses were developed for the study published in:

> Walch HS\*, Borpatragohain R\*, Jee J, et al. Clinical Implications of The Cancer Genome Atlas Molecular Classification System in Esophagogastric Cancer. *Clin Cancer Res.* 2025;31(10):1912-1921. doi:[10.1158/1078-0432.CCR-24-3473](https://doi.org/10.1158/1078-0432.CCR-24-3473) (\*co-first authors)

The random forest analysis from the same paper is in a separate repository: [egc-neoadjuvant-response-rf](https://github.com/raktimgohain/egc-neoadjuvant-response-rf).

---

# Analyses Included

| Module | Question | Method |
|---|---|---|
| [overall-cancer-specific-survival](overall-cancer-specific-survival) | Does cancer-specific survival differ by molecular subtype? | Kaplan-Meier, log-rank test, pairwise log-rank with Benjamini-Hochberg adjustment |
| [cox-multivariable](cox-multivariable) | Is the subtype prognostic after accounting for race, stage and grade? | Univariable and multivariable Cox regression, proportional hazards check, forest plot |
| [cumulative-incidence-of-recurrence](cumulative-incidence-of-recurrence) | How often does the cancer recur after curative-intent surgery, by subtype? | Cumulative incidence function with death as a competing risk, Gray's test |
| [recurrence-free-survival](recurrence-free-survival) | Does recurrence-free survival differ by molecular subtype? | Kaplan-Meier, log-rank test |

Each module folder has its own README, the R script, and an example figure.

---

# Published Results

These are the results reported in the paper, from the real cohort of 1,438 patients (941 CIN, 344 GS, 103 MSI, 50 EBV).

- **Overall cancer-specific survival (OCSS).** Molecular subtype was associated with OCSS. Patients with EBV or MSI tumors had better OCSS than patients with CIN or GS tumors, which were similarly poor (Figure 2C).
- **Cox multivariable model** (Figure 2D; 734 events, concordance index 0.65). Molecular subtype remained prognostic after accounting for race, clinical stage and tumor grade:

| Molecular subtype | Hazard ratio (95% CI) | P |
|---|---|---|
| CIN | Reference | |
| GS | 1.09 (0.91-1.30) | 0.347 |
| MSI | 0.33 (0.22-0.50) | <0.001 |
| EBV | 0.51 (0.28-0.91) | 0.022 |

- **Recurrence** (curative-intent cohort, n = 606). Patients with CIN tumors had a higher cumulative incidence of recurrence and shorter recurrence-free survival than patients with GS tumors (Figures 3C and 3D).

Race was recorded for 1,387 of the 1,438 patients. A Cox model uses only patients with a value for every variable in it, so the multivariable model, which includes race, is fitted on those 1,387.

---

# Data

No patient data is in this repository. `data/make_synthetic.py` creates four synthetic datasets with the same columns and coding as the study files. Group sizes follow the published cohort; every outcome is simulated with invented effect sizes.

**The figures and numbers in the module folders come from the synthetic data. They show what the code produces and are not results from the study.** The published results are listed above.

| Coding | Values |
|---|---|
| Molecular subtype | 1 = GS, 2 = CIN, 3 = MSI, 4 = EBV |
| Clinical stage | 1, 2, 3, 4 |
| Tumor grade | 2 = grade 1/2, 3 = grade 3 |
| Race | 1 = White, 2 = Asian, 3 = Black, 4 = Other |
| Recurrence status (competing risks) | 0 = censored, 1 = recurrence, 2 = died without recurrence |

---

# Reproducing the Analyses

Run everything from the repository root.

```
python data/make_synthetic.py                                                # optional: the datasets are already in data/
Rscript overall-cancer-specific-survival/km_ocss_by_molecular_subtype.R
Rscript cox-multivariable/cox_ocss_multivariable.R
Rscript cumulative-incidence-of-recurrence/cuminc_recurrence_by_subtype.R
Rscript recurrence-free-survival/km_rfs_by_molecular_subtype.R
```

R packages: `survival`, `survminer`, `cmprsk`, `readxl`, `dplyr`, `ggplot2`. Tested with R 4.5.3, survival 3.8, survminer 0.5.2 and cmprsk 2.2. The data generator needs Python with `numpy`, `pandas` and `openpyxl`.

---

# Repository Structure

```text
egc-molecular-subtype-survival/
├── README.md
├── data/
│   ├── make_synthetic.py
│   ├── ocss_by_molecular_subtype.xlsx
│   ├── cox_regression.xlsx
│   ├── cumulative_incidence.xlsx
│   └── recurrence_free_survival.xlsx
├── overall-cancer-specific-survival/
├── cox-multivariable/
├── cumulative-incidence-of-recurrence/
└── recurrence-free-survival/
```
