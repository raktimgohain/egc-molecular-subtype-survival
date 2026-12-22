# ------------------------------------------------------------
# Cumulative incidence of recurrence by molecular subtype,
# with death as a competing risk
# Curative-intent cohort
#
# A patient who dies without recurrence can no longer recur. Treating
# those deaths as ordinary censoring (1 minus Kaplan-Meier) overstates
# the probability of recurrence. The cumulative incidence function
# accounts for death as a competing event.
#
# Molecular_Subtypes: 1 = GS, 2 = CIN, 3 = MSI, 4 = EBV
# Status: 0 = alive without recurrence at last follow-up (censored)
#         1 = recurrence
#         2 = died without recurrence (competing event)
# RFS_Months: time from curative-intent surgery
#
# Run this script from the repository root.
# ------------------------------------------------------------

library(readxl)
library(cmprsk)
library(dplyr)
library(ggplot2)

# Synthetic dataset created by data/make_synthetic.py
cumulative_incidence <- as.data.frame(read_excel("data/cumulative_incidence.xlsx"))

head(cumulative_incidence)
str(cumulative_incidence)

# Events by subtype
table(Subtype = cumulative_incidence$Molecular_Subtypes, Status = cumulative_incidence$Status)

# Calculate cumulative incidence functions.
# The result holds one curve per subtype and event type, named "<subtype> <status>".
cif_results <- cuminc(ftime = cumulative_incidence$RFS_Months,
                      fstatus = cumulative_incidence$Status,
                      group = cumulative_incidence$Molecular_Subtypes,
                      cencode = 0)

# Gray's test compares the cumulative incidence curves across subtypes.
# Row 1 = recurrence, row 2 = death without recurrence.
print(cif_results$Tests)
gray_p_recurrence <- cif_results$Tests["1", "pv"]

# Cumulative incidence (and its variance) at fixed time points
desired_times <- c(12, 24, 36, 48, 60)
estimates <- timepoints(cif_results, desired_times)
print(round(estimates$est, 3))

# Reshape the curves into one long data frame for plotting
cif_long <- data.frame(time = numeric(), cuminc = numeric(), var = numeric(), group = character())
for (name in names(cif_results)) {
  if (name != "Tests") {
    cif_long <- rbind(cif_long, data.frame(
      time = cif_results[[name]]$time,
      cuminc = cif_results[[name]]$est,
      var = cif_results[[name]]$var,
      group = name
    ))
  }
}

# Split "<subtype> <status>" into two readable columns
cif_long$Subtype <- factor(sub(" .*", "", cif_long$group),
                           levels = c("2", "1", "3", "4"),
                           labels = c("CIN", "GS", "MSI", "EBV"))
cif_long$Event <- factor(sub(".* ", "", cif_long$group),
                         levels = c("1", "2"),
                         labels = c("Recurrence", "Death without recurrence"))

# Keep the recurrence curves only
cif_recurrence_only <- cif_long %>% filter(Event == "Recurrence")

# A curve ends at its group's last event. Extend each one flat to the end of
# the plotted follow-up so that every subtype is drawn across the same range.
# Cumulative incidence never decreases, so the value at the end of the plot
# is the largest estimate reached by then.
plot_end <- 60
cif_recurrence_only <- cif_recurrence_only %>% filter(time <= plot_end)
curve_ends <- cif_recurrence_only %>%
  group_by(Subtype) %>%
  summarize(cuminc = max(cuminc), time = plot_end)
cif_recurrence_only <- bind_rows(cif_recurrence_only, curve_ends) %>% arrange(Subtype, time, cuminc)

p_label <- ifelse(gray_p_recurrence < 0.0001, "Gray's test P < 0.0001",
                  paste0("Gray's test P = ", signif(gray_p_recurrence, 2)))

cumulative_plot <- ggplot(cif_recurrence_only, aes(x = time, y = cuminc, color = Subtype)) +
  geom_step(linewidth = 1) +
  scale_color_manual(values = c("CIN" = "#8D4585", "GS" = "#2E8B57", "MSI" = "#4682B4", "EBV" = "#C21807")) +
  scale_x_continuous(breaks = seq(0, plot_end, 12), limits = c(0, plot_end)) +
  scale_y_continuous(limits = c(0, 1)) +
  annotate("text", x = 2, y = 0.75, label = p_label, hjust = 0) +
  labs(title = "Cumulative incidence of recurrence by molecular subtype",
       x = "Time (months)", y = "Cumulative incidence", color = "") +
  theme_classic() +
  theme(legend.position = c(0.1, 0.9))
print(cumulative_plot)

ggsave("cumulative-incidence-of-recurrence/GitHub_Cumulative_Incidence_of_Recurrence.png",
       cumulative_plot, width = 7, height = 5, dpi = 300)
