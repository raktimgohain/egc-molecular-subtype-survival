# ------------------------------------------------------------
# Kaplan-Meier overall cancer-specific survival (OCSS) by molecular subtype
#
# OCSS is measured from the date of diagnosis to the date of
# esophagogastric cancer-related death or last follow-up.
#
# Molecular_Subtypes_v3: 1 = GS, 2 = CIN, 3 = MSI, 4 = EBV
# Survival_Status:       1 = cancer-related death, 0 = censored
#
# Run this script from the repository root.
# ------------------------------------------------------------

library(readxl)
library(survival)
library(survminer)

# Synthetic dataset created by data/make_synthetic.py
EGAC <- as.data.frame(read_excel("data/ocss_by_molecular_subtype.xlsx"))

# Confirm the grouping variable
table(EGAC$Molecular_Subtypes_v3)

# Fit the Kaplan-Meier model, one curve per molecular subtype
fit <- survfit(Surv(OS_Months, Survival_Status) ~ Molecular_Subtypes_v3, data = EGAC)
print(fit)

# Median survival and 95% confidence interval for each subtype
summary(fit)$table

# Kaplan-Meier output as a data frame, for inspection
d <- data.frame(
  time = fit$time,
  n.risk = fit$n.risk,
  n.event = fit$n.event,
  n.censor = fit$n.censor,
  surv = fit$surv,
  upper = fit$upper,
  lower = fit$lower
)
head(d)

# The log-rank p-value on the plot tests all four subtypes at once.
# Pairwise log-rank tests show which subtypes differ from each other;
# p-values are adjusted with the Benjamini-Hochberg procedure.
pairwise_survdiff(Surv(OS_Months, Survival_Status) ~ Molecular_Subtypes_v3,
                  data = EGAC, p.adjust.method = "BH")

# Kaplan-Meier plot with risk table
km_plot <- ggsurvplot(
  fit,
  pval = TRUE,
  pval.coord = c(96, 0.75),             # Position of the log-rank p-value
  risk.table = TRUE,                    # Add risk table
  risk.table.col = "strata",            # Change risk table color by groups
  risk.table.title = "",
  legend.labs = c("GS", "CIN", "MSI", "EBV"),
  legend = c(0.9, 0.9),
  legend.title = "",
  title = "Overall cancer-specific survival by molecular subtype",
  xlab = "Time (months)",
  ylab = "Percent survival",
  xlim = c(0, 180),
  break.x.by = 12,
  linetype = "solid",
  surv.median.line = "hv",              # Mark median survival
  censor.size = 0.5,
  size = 1,
  ggtheme = theme_classic(),
  palette = c("#2E8B57", "#8D4585", "#4682B4", "#C21807")
)
print(km_plot)

png("overall-cancer-specific-survival/GitHub_OCSS_by_Molecular_Subtype.png",
    width = 9, height = 6.5, units = "in", res = 300)
print(km_plot)
dev.off()
