# Kaplan-Meier Overall Cancer-Specific Survival by Molecular Subtype

Kaplan-Meier analysis of overall cancer-specific survival (OCSS) across the four molecular subtypes of esophagogastric adenocarcinoma.

This analysis is part of the work published in:

> Walch HS\*, Borpatragohain R\*, Jee J, et al. Clinical Implications of The Cancer Genome Atlas Molecular Classification System in Esophagogastric Cancer. *Clin Cancer Res.* 2025;31(10):1912-1921. doi:[10.1158/1078-0432.CCR-24-3473](https://doi.org/10.1158/1078-0432.CCR-24-3473) (\*co-first authors)

---

# The Question

Do patients with CIN, GS, MSI and EBV tumors have different cancer-specific survival?

# Definitions

- **OCSS** is measured from the date of diagnosis to the date of esophagogastric cancer-related death or last follow-up.
- **Event:** cancer-related death. Patients alive at last follow-up are censored.

# Method

1. Fit a Kaplan-Meier curve for each subtype.
2. Report the median survival and its 95% confidence interval for each subtype.
3. Compare all four curves with the log-rank test (the p-value on the plot).
4. Run pairwise log-rank tests to see which subtypes differ from each other. Six pairs are compared, so the p-values are adjusted with the Benjamini-Hochberg procedure.

The overall log-rank test says only that at least one subtype differs. The pairwise step is what supports a statement such as "EBV and MSI do better than CIN and GS".

# Example Output

![OCSS by molecular subtype](GitHub_OCSS_by_Molecular_Subtype.png)

*Figure generated from synthetic data.*

# Files

```text
overall-cancer-specific-survival/
├── README.md
├── km_ocss_by_molecular_subtype.R
└── GitHub_OCSS_by_Molecular_Subtype.png
```

# Data Availability

The clinical data from the study are patient records and are not in this repository.

The script reads a synthetic dataset from the `data/` folder, created by `data/make_synthetic.py` with invented values. The figure on this page was generated from that synthetic dataset. It shows what the code produces and is not a result from the published study.

To run the script, start from the repository root so that the `data/` path resolves.
