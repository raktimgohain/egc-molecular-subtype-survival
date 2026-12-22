# ------------------------------------------------------------
# Kaplan-Meier recurrence-free survival (RFS) by molecular subtype
# Curative-intent cohort
#
# RFS is measured from the date of curative-intent surgery to the
# date of esophagogastric cancer recurrence.
#
# Molecular_Subtypes_v3: 1 = GS, 2 = CIN, 3 = MSI, 4 = EBV
# RFS_Status:            1 = recurrence, 0 = censored
#
# Run this script from the repository root.
# ------------------------------------------------------------

library(readxl)
library(survival)
library(survminer)

# Synthetic dataset created by data/make_synthetic.py
EGAC <- as.data.frame(read_excel("data/recurrence_free_survival.xlsx"))

table(EGAC$Molecular_Subtypes_v3)

# Fit the Kaplan-Meier model, one curve per molecular subtype
fit <- survfit(Surv(RFS_Months, RFS_Status) ~ Molecular_Subtypes_v3, data = EGAC)
print(fit)

# Median RFS and 95% confidence interval for each subtype
# (NA means fewer than half of that group had a recurrence during follow-up)
summary(fit)$table

# Pairwise log-rank tests, Benjamini-Hochberg adjusted
pairwise_survdiff(Surv(RFS_Months, RFS_Status) ~ Molecular_Subtypes_v3,
                  data = EGAC, p.adjust.method = "BH")

# Kaplan-Meier plot with risk table
km_plot <- ggsurvplot(
  fit,
  pval = TRUE,
  risk.table = TRUE,
  risk.table.col = "strata",
  risk.table.title = "",
  legend.labs = c("GS", "CIN", "MSI", "EBV"),
  legend = "top",
  legend.title = "",
  title = "Recurrence-free survival by molecular subtype",
  xlab = "Time (months)",
  ylab = "Recurrence-free survival probability",
  xlim = c(0, 60),
  break.x.by = 12,
  linetype = "solid",
  surv.median.line = "hv",
  censor.size = 0.5,
  size = 1,
  ggtheme = theme_classic(),
  palette = c("#2E8B57", "#8D4585", "#4682B4", "#C21807")
)
print(km_plot)

png("recurrence-free-survival/GitHub_RFS_by_Molecular_Subtype.png",
    width = 8, height = 6.5, units = "in", res = 300)
print(km_plot)
dev.off()
