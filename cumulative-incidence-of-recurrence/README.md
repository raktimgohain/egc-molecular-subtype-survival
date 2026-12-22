# Cumulative Incidence of Recurrence with Death as a Competing Risk

Cumulative incidence of recurrence after curative-intent surgery, by molecular subtype, accounting for patients who die without a recurrence.

This analysis is part of the work published in:

> Walch HS\*, Borpatragohain R\*, Jee J, et al. Clinical Implications of The Cancer Genome Atlas Molecular Classification System in Esophagogastric Cancer. *Clin Cancer Res.* 2025;31(10):1912-1921. doi:[10.1158/1078-0432.CCR-24-3473](https://doi.org/10.1158/1078-0432.CCR-24-3473) (\*co-first authors)

---

# The Question

By a given time after surgery, what share of patients in each subtype has had a recurrence?

# Why Not 1 Minus Kaplan-Meier?

A patient who dies without recurrence can never have one. The Kaplan-Meier method would censor that patient, which treats them as if they were still at risk and could recur later. That overstates the probability of recurrence, and the overstatement grows with the number of such deaths.

The **cumulative incidence function** handles this by treating death without recurrence as a **competing event**. Each patient ends in one of three states:

| Status | Meaning |
|---|---|
| 0 | Alive without recurrence at last follow-up (censored) |
| 1 | Recurrence (the event of interest) |
| 2 | Died without recurrence (competing event) |

# Method

1. Estimate the cumulative incidence of recurrence and of death without recurrence for each subtype with `cmprsk::cuminc()`.
2. Compare the subtypes with **Gray's test**, the competing-risks counterpart of the log-rank test.
3. Read the cumulative incidence at 12, 24, 36, 48 and 60 months with `timepoints()`.
4. Plot the recurrence curves.

# Example Output

![Cumulative incidence of recurrence](GitHub_Cumulative_Incidence_of_Recurrence.png)

*Figure generated from synthetic data.*

# Files

```text
cumulative-incidence-of-recurrence/
├── README.md
├── cuminc_recurrence_by_subtype.R
└── GitHub_Cumulative_Incidence_of_Recurrence.png
```

# Data Availability

The clinical data from the study are patient records and are not in this repository.

The script reads a synthetic dataset from the `data/` folder, created by `data/make_synthetic.py` with invented values. The figure on this page was generated from that synthetic dataset. It shows what the code produces and is not a result from the published study.

To run the script, start from the repository root so that the `data/` path resolves.
