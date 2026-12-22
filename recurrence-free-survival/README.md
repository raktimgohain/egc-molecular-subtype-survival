# Kaplan-Meier Recurrence-Free Survival by Molecular Subtype

Kaplan-Meier analysis of recurrence-free survival (RFS) across the four molecular subtypes, in patients who had curative-intent surgery.

This analysis is part of the work published in:

> Walch HS\*, Borpatragohain R\*, Jee J, et al. Clinical Implications of The Cancer Genome Atlas Molecular Classification System in Esophagogastric Cancer. *Clin Cancer Res.* 2025;31(10):1912-1921. doi:[10.1158/1078-0432.CCR-24-3473](https://doi.org/10.1158/1078-0432.CCR-24-3473) (\*co-first authors)

---

# The Question

After curative-intent surgery, does the time to recurrence differ by molecular subtype?

# Definitions

- **RFS** is measured from the date of curative-intent surgery to the date of esophagogastric cancer recurrence.
- **Event:** recurrence. Patients without a recurrence are censored at last follow-up.

# Method

1. Fit a Kaplan-Meier curve for each subtype.
2. Report median RFS with its 95% confidence interval. A median of `NA` means fewer than half of that group had a recurrence during follow-up.
3. Compare the curves with the log-rank test, then pairwise with Benjamini-Hochberg adjustment.

# Relation to the cumulative incidence analysis

This analysis censors a patient who dies without recurrence. The [cumulative incidence module](../cumulative-incidence-of-recurrence) treats that death as a competing event instead. The two answer slightly different questions and are reported together in the paper.

# Example Output

![RFS by molecular subtype](GitHub_RFS_by_Molecular_Subtype.png)

*Figure generated from synthetic data.*

# Files

```text
recurrence-free-survival/
├── README.md
├── km_rfs_by_molecular_subtype.R
└── GitHub_RFS_by_Molecular_Subtype.png
```

# Data Availability

The clinical data from the study are patient records and are not in this repository.

The script reads a synthetic dataset from the `data/` folder, created by `data/make_synthetic.py` with invented values. The figure on this page was generated from that synthetic dataset. It shows what the code produces and is not a result from the published study.

To run the script, start from the repository root so that the `data/` path resolves.
