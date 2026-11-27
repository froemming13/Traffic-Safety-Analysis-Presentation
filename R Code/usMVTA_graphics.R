# Mikayla Froemming
# 11/26/2026
# CASDataset

################################
# Graphics --------------------#
################################

# (1). Random Forest Variable Importance
# taken from usMVTA_analysis

rf_importance <- as.data.frame(importance(final_usforest,
                                          type = 1))

rf_importance$variable <- rownames(rf_importance)

rf_importance <- rf_importance %>%
  arrange(desc(MeanDecreaseAccuracy)) %>%
  slice_head(n=10)

ggplot(rf_importance,
       aes(x = reorder(variable, MeanDecreaseAccuracy),
           y = MeanDecreaseAccuracy)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(title = "Top 10 Predictors of Severe Injury",
       subtitle = "Random Forest Variable Importance",
       x = NULL,
       y = "Mean Decrease in Accuracy") +
  theme_minimal()

# (2). Heatmap on categorical variables versus injury severity

heat_vars <- us_subset2 %>%
  select(severe_bin, DRINKING, DRUGS, SPEEDREL, HIT_RUN,
         PER_TYP, HARM_EV, WEATHER)

heat_long <- heat_vars %>%
  pivot_longer(cols = -severe_bin,
               names_to = "variable",
               values_to = "category")

heat_summary <- heat_long %>%
  group_by(variable, severe_bin, category) %>%
  summarise(n = n(), .groups = "drop") %>%
  group_by(variable, severe_bin) %>%
  mutate(prop = n/sum(n))

ggplot(heat_summary,
       aes(x = severe_bin,
           y = category,
           fill = prop)) +
  geom_tile() +
  facet_wrap(~variable, scales = "free_y") +
  labs(title = "Distribution of Characteristics by Severe Injury",
       x = "Severe Injury (0 = No, 1 = Yes)",
       y = NULL,
       fill = "Proportion") +
  theme_minimal()






