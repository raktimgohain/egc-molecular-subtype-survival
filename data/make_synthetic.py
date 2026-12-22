"""Generate synthetic datasets for every analysis module in this repository.

No patient data is used. Group sizes follow the published cohort (1,438 patients;
606 treated with curative intent), but every outcome is simulated with invented
effect sizes so that the scripts run end to end. Figures and statistics produced
from these files demonstrate the code only; they are not the published results.

Coding used in all files
  molecular subtype : 1 = GS, 2 = CIN, 3 = MSI, 4 = EBV
  clinical stage    : 1, 2, 3, 4
  tumor grade       : 2 = well or moderately differentiated (grade 1/2), 3 = poorly differentiated
  race              : 1 = White, 2 = Asian, 3 = Black, 4 = Other (blank = not recorded)

Run from the repository root:  python data/make_synthetic.py
"""
import numpy as np
import pandas as pd

rng = np.random.default_rng(2025)
OUT = "data/"

# ---------------------------------------------------------------------------
# Cohort A: all patients (n = 1,438), overall cancer-specific survival (OCSS)
# ---------------------------------------------------------------------------
subtype = np.repeat([2, 1, 3, 4], [941, 344, 103, 50])          # CIN, GS, MSI, EBV
n = len(subtype)

# stage distribution differs by subtype (MSI and EBV diagnosed earlier)
stage_probs = {1: [0.03, 0.04, 0.23, 0.70], 2: [0.05, 0.05, 0.25, 0.65],
               3: [0.12, 0.10, 0.38, 0.40], 4: [0.10, 0.10, 0.35, 0.45]}
stage = np.array([rng.choice([1, 2, 3, 4], p=stage_probs[s]) for s in subtype])
grade = np.where(rng.random(n) < np.where(subtype == 1, 0.60, 0.38), 3, 2)
race = rng.choice([1, 2, 3, 4], n, p=[0.83, 0.09, 0.045, 0.035]).astype(float)
race[rng.choice(n, 51, replace=False)] = np.nan                  # race not recorded for some patients

# invented log hazard ratios
log_hr = (np.select([stage == 1, stage == 2, stage == 3], [-1.6, -1.3, -0.45], 0.0)
          + np.where(grade == 3, 0.35, 0.0)
          + np.select([subtype == 1, subtype == 3, subtype == 4], [0.05, -1.0, -0.7], 0.0)
          + np.select([race == 2, race == 3], [-0.35, 0.25], 0.0))
baseline_median = 20.0                                           # months, for stage 4, grade 1/2, CIN, White
event_time = rng.exponential(baseline_median / np.log(2) / np.exp(log_hr))
censor_time = rng.uniform(12, 180, n)
os_months = np.round(np.minimum(event_time, censor_time), 1)
status = (event_time <= censor_time).astype(int)

order = rng.permutation(n)                                       # shuffle rows
cohort_a = pd.DataFrame({"subtype_coded": subtype, "Clinical_Stage": stage, "Tumor_Grade": grade,
                         "race_coded": race, "OS_Months": os_months, "survival_status": status}).iloc[order]

# 1. Kaplan-Meier OCSS by molecular subtype
cohort_a.rename(columns={"subtype_coded": "Molecular_Subtypes_v3", "survival_status": "Survival_Status"})[
    ["Molecular_Subtypes_v3", "OS_Months", "Survival_Status"]].to_excel(OUT + "ocss_by_molecular_subtype.xlsx", index=False)

# 2. Cox regression
cohort_a.to_excel(OUT + "cox_regression.xlsx", sheet_name="Cox_regression", index=False)

# ---------------------------------------------------------------------------
# Cohort B: curative-intent surgery (n = 606), recurrence after surgery
# ---------------------------------------------------------------------------
subtype = np.repeat([2, 1, 3, 4], [341, 164, 61, 40])
n = len(subtype)
recurrence_median = np.select([subtype == 2, subtype == 1, subtype == 3], [30.0, 34.0, 120.0], 200.0)
recurrence_time = rng.exponential(recurrence_median / np.log(2))
death_time = rng.exponential(150.0 / np.log(2), n)               # death without recurrence
censor_time = rng.uniform(12, 96, n)
months = np.round(np.minimum.reduce([recurrence_time, death_time, censor_time]), 1)
# 0 = alive without recurrence at last follow-up, 1 = recurrence, 2 = died without recurrence
event = np.select([(recurrence_time <= death_time) & (recurrence_time <= censor_time),
                   (death_time < recurrence_time) & (death_time <= censor_time)], [1, 2], 0)
order = rng.permutation(n)

# 3. Cumulative incidence of recurrence with death as a competing risk
pd.DataFrame({"Molecular_Subtypes": subtype, "RFS_Months": months, "Status": event}).iloc[order].to_excel(
    OUT + "cumulative_incidence.xlsx", index=False)

# 4. Kaplan-Meier recurrence-free survival (event = recurrence; all others censored)
pd.DataFrame({"Molecular_Subtypes_v3": subtype, "RFS_Months": months, "RFS_Status": (event == 1).astype(int)}).iloc[order].to_excel(
    OUT + "recurrence_free_survival.xlsx", index=False)

print("synthetic datasets written to", OUT)
