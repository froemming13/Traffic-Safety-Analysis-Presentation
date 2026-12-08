# Mikayla Froemming
# 11/26/2026
# CASDataset
# Citation for graph inspiration:
# https://www.cedricscherer.com/2019/08/05/a-ggplot2-tutorial-for-beautiful-plotting-in-r/

library(RColorBrewer)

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
  geom_col(fill = "#018571") +
  coord_flip() +
  labs(title = "Top 10 Predictors of Severe Injury",
       subtitle = "Random Forest Variable Importance",
       x = NULL,
       y = "Mean Decrease in Accuracy") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold"))

# (2). Heatmap on categorical variables versus injury severity

heat_vars <- us_subset2 %>%
  select(severe_bin, DRINKING, DRUGS, SPEEDREL, HIT_RUN,
         PER_TYP, HARM_EV, WEATHER)

heat_long <- heat_vars %>%
  pivot_longer(cols = -severe_bin,
               names_to = "variable",
               values_to = "category")

heat_summary <- heat_long %>%
  group_by(variable, category) %>%
  summarise(
    severe_rate = mean(severe_bin == 1, na.rm = TRUE),
    n = n(),
    .groups = "drop"
  )

ggplot(heat_summary,
       aes(x = "Severe Injury Proportion",
           y = category,
           fill = severe_rate)) +
  geom_tile() +
  geom_text(aes(label = scales::percent(severe_rate, accuracy = 0.1)),
            size = 3) +
  facet_wrap(~variable, scales = "free_y") +
  scale_fill_gradient(low = "#dfc27d",
                      high = "#018571",
                      labels = scales::percent) +
  labs(title = "Severe Injury Proportion by Category",
       x = NULL,
       y = NULL,
       fill = "Severe Injury\nProportion") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold"))

# (3). Age versus hour of day

us_subset2 <- us_subset2 %>%
  mutate(age_group = cut(AGE,
                         breaks = c(0, 16, 25, 35, 50, 65, 97),
                         include.lowest = TRUE),
         hour_group = HOUR)

age_hour <- us_subset2 %>%
  group_by(age_group, hour_group) %>%
  summarise(severe_rate = mean(severe_num),
            n = n(),
            .groups = "drop")

ggplot(age_hour,
       aes(x = hour_group,
           y = age_group,
           fill = severe_rate)) +
  geom_tile() +
  geom_text(aes(label = scales::percent(severe_rate, accuracy = 0.1)),
            size = 3) +
  scale_fill_gradient(low = "#dfc27d",
                      high = "#018571") +
  scale_x_continuous(breaks = 0:23) +
  labs(title = "Severe Injury Proportion by Age and Hour",
       x = "Hour of Day",
       y = "Age Group",
       fill = "Severe Injury\nProportion") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold"))

# (4). K-means: severe injury proportions by cluster

cluster_injury <- aggregate(
  severe_num ~ km_cluster,
  data = us_subset2,
  FUN = mean
)

ggplot(data = cluster_injury) +
  geom_bar(aes(x = km_cluster, y = severe_num),
           stat = "identity",
           fill="#018571") +
  labs(title = "Severe Injury Proportion by Cluster",
       x = "Cluster",
       y = "Severe Injury Proportion") +
  scale_y_continuous(labels = scales::percent) +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "none")

# (5). ROC Curve comparison

plot(mle_roc, col = "#a6611a", 
     legacy.axes = TRUE,
     lwd = 2.5, lty = 1,
     print.auc = TRUE,print.auc.y = 0.3, print.auc.x = 0.4,
     main = "ROC Curve Comparison",
     xlab = "False Positive Rate",
     ylab = "True Positive Rate")

plot(lasso_roc, col = "#dfc27d", add = TRUE, lwd = 2.5, lty = 2,
     print.auc = TRUE, print.auc.y = 0.225, print.auc.x = 0.4)

plot(ridge_roc, col = "#80cdc1", add = TRUE, lwd = 2.5, lty = 3,
     print.auc = TRUE, print.auc.y = 0.15, print.auc.x = 0.4)

plot(rocCurve, col = "#018571", add = TRUE, lwd = 2.5, lty = 4,
     print.auc = TRUE, print.auc.y = 0.075, print.auc.x = 0.4)

legend("bottomright",
       legend = c("MLE", "Lasso", "Ridge", "Random Forest"),
       col = c("#a6611a", "#dfc27d", "#80cdc1", "#018571"),
       lty = c(1,2,3,4),
       lwd = 2.5,
       cex = 0.9,
       bty = "n")

# (6). Alcohol and Drug Involvement Bar Graph

alcohol_drug <- us_subset2 %>%
  filter(
    DRINKING %in% c("No", "Yes"),
    DRUGS %in% c("No", "Yes")
  ) %>%
  group_by(DRINKING, DRUGS) %>%
  summarise(
    n = n(),
    severe_prop = mean(severe_num, na.rm = TRUE),
    .groups = "drop"
  )

ggplot(data = alcohol_drug) +
  geom_col(aes(x = DRINKING,
               y = severe_prop,
               fill = DRUGS),
           position = "dodge") +
  scale_fill_manual(
    values = c("No" = "#018571",
               "Yes" = "#80cdc1")
  ) +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Severe Injury Proportion by Alcohol and Drug Involvement",
    x = "Alcohol Involvement",
    y = "Severe Injury Proportion",
    fill = "Drug Involvement"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 13),
    axis.title = element_text(face = "bold"),
    legend.position = "right"
  )

# (7). Vehicle Type and Harmful Event Bar Graph

# Summarize the number of observations and severe injury
# proportion for each vehicle type and harmful event.

vehicle_event <- us_subset2 %>%
  filter(
    BODY_TYP %in% c(
      "(2,3)-door hatchback",
      "4-door sedan",
      "motorcycles",
      "light trucks",
      "medium/heavy trucks",
      "utility vehicles"
    ),
    HARM_EV %in% c(
      "Collision with MVT",
      "Collision with fixed object",
      "Collision with object not fixed",
      "Non-collision"
    )
  ) %>%
  group_by(BODY_TYP, HARM_EV) %>%
  summarise(
    n = n(),
    severe_prop = mean(severe_num, na.rm = TRUE),
    .groups = "drop"
  )

ggplot(data = vehicle_event) +
  geom_col(aes(x = HARM_EV,
               y = severe_prop),
           fill = "#018571") +
  facet_wrap(~ BODY_TYP) +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Severe Injury Proportion by Vehicle and Harmful Event",
    x = "Harmful Event",
    y = "Severe Injury Proportion"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 13),
    axis.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1)
  )
