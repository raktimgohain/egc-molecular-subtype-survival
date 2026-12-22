# ------------------------------------------------------------
# Cox proportional hazards models for overall cancer-specific survival
#
# This script performs:
# 1. Univariable Cox regression for each variable
# 2. Multivariable Cox regression with all four variables
# 3. A check of the proportional hazards assumption
# 4. Forest plot of the multivariable model
#
# Variables:
# - race_coded       1 = White, 2 = Asian, 3 = Black, 4 = Other
# - Clinical_Stage   1, 2, 3, 4
# - Tumor_Grade      2 = grade 1/2, 3 = grade 3
# - subtype_coded    1 = GS, 2 = CIN, 3 = MSI, 4 = EBV
#
# Outcome: OS_Months, survival_status (1 = cancer-related death, 0 = censored)
#
# Run this script from the repository root.
# ------------------------------------------------------------

library(dplyr)
library(survival)
library(survminer)
library(readxl)

# Synthetic dataset created by data/make_synthetic.py
cox <- read_excel("data/cox_regression.xlsx", sheet = "Cox_regression")

# Convert to dataframe
cox_dataframe <- as.data.frame(cox)

# Convert to factors. The first level of each factor is the reference group.
cox_dataframe$Clinical_Stage <- factor(cox_dataframe$Clinical_Stage,
                                       levels = c(1, 2, 3, 4),
                                       labels = c("Stage 1", "Stage 2", "Stage 3", "Stage 4"))

cox_dataframe$Tumor_Grade <- factor(cox_dataframe$Tumor_Grade,
                                    levels = c(2, 3),
                                    labels = c("Grade 1/2", "Grade 3"))

cox_dataframe$race_coded <- factor(cox_dataframe$race_coded,
                                   levels = c(1, 2, 3, 4),
                                   labels = c("White", "Asian", "Black", "Other"))

# CIN is listed first so that it is the reference subtype
cox_dataframe$subtype_coded <- factor(cox_dataframe$subtype_coded,
                                      levels = c(2, 1, 3, 4),
                                      labels = c("CIN", "GS", "MSI", "EBV"))

# Patients per level, and how many have no race recorded
summary(cox_dataframe[, c("race_coded", "Clinical_Stage", "Tumor_Grade", "subtype_coded")])


## Univariable Cox regression

res.cox <- coxph(Surv(OS_Months, survival_status) ~ Clinical_Stage,
                 data = cox_dataframe)
summary(res.cox)

res.cox <- coxph(Surv(OS_Months, survival_status) ~ Tumor_Grade,
                 data = cox_dataframe)
summary(res.cox)

res.cox <- coxph(Surv(OS_Months, survival_status) ~ race_coded,
                 data = cox_dataframe)
summary(res.cox)

res.cox <- coxph(Surv(OS_Months, survival_status) ~ subtype_coded,
                 data = cox_dataframe)
summary(res.cox)


## Cox multivariable model
# coxph() drops patients with a missing value in any variable of the model,
# so this model uses the patients who have race recorded. The output line
# "(n observations deleted due to missingness)" reports how many were dropped.

fit <- coxph(Surv(OS_Months, survival_status) ~ race_coded +
               Clinical_Stage + Tumor_Grade + subtype_coded, data = cox_dataframe)
fit
summary(fit)


## Proportional hazards assumption
# The Cox model assumes each hazard ratio is constant over follow-up.
# cox.zph() tests this from the scaled Schoenfeld residuals: a small p-value
# for a variable suggests its effect changes over time.

ph_check <- cox.zph(fit)
print(ph_check)


## Forest plot of the multivariable model

forest_plot <- ggforest(fit, data = cox_dataframe)
print(forest_plot)

png("cox-multivariable/GitHub_Cox_Multivariable.png",
    width = 9, height = 7, units = "in", res = 300)
print(forest_plot)
dev.off()
