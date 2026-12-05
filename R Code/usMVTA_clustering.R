# Mikayla Froemming
# 11/26/2026
# CASDataset

library(reshape2)

################################
# K-Means Clustering ----------#
################################
set.seed(13)

View(us_subset2)
str(us_subset2)

cluster_vars <- subset(us_subset2,
                       select = c(AGE, NUMOCCS, MOD_YEAR,
                                  HOUR, NUM_VEH))

str(cluster_vars)
summary(cluster_vars)

################################
# Standardization -------------#
################################

cluster_stand <- apply(cluster_vars, 2, function(x)
  {(x - mean(x)) / sd(x)})

summary(cluster_stand)

################################
# Elbow Plot ------------------#
################################

max <- 15
wss <- (nrow(cluster_stand) - 1) *
  sum(apply(cluster_stand, 2, var))

set.seed(13)

for (i in 2:max) {
  wss[i] <- sum(kmeans(cluster_stand,
                centers = i,
                nstart = 25)$withinss)
}

ggplot() +
  geom_line(aes(x = 1:max, y = wss)) +
  geom_point(aes(x = 1:max, y = wss)) +
  scale_x_continuous(breaks = 1:max) +
  labs(title = "Elbow Plot for Crash Clustering",
       x = "Number of Clusters (k)",
       y = "Total Within-Cluster Sum of Squares") +
  theme_minimal()

# Based on the Elbow Plot, we will choose 6 centers. This is because
# from that point, adding more centers will give us diminishing returns.
set.seed(13)
subset2_kmeans <- kmeans(cluster_stand, centers = 6)

cluster_vars$km_cluster <- as.factor(subset2_kmeans$cluster)

cluster_long <- melt(cluster_vars, id.vars = c("km_cluster"))
View(cluster_long)

ggplot(data = cluster_long) +
  geom_boxplot(aes(x = km_cluster,
                   y = value,
                   fill = km_cluster)) +
  facet_wrap(~variable, scales = "free")

us_subset2$km_cluster <- as.factor(subset2_kmeans$cluster)

################################
# Investigating ---------------#
################################

# Looking more in depth at cluster 1
cluster1 <- subset(us_subset2, km_cluster == "1")

summary(cluster1)

## Older-adult cluster
# This cluster contains 11,541 observations.
# The median age is 61, with a median of 1 occupant and a median vehicle
# model year of 2002. Observations are centered around 2 PM.
# Approximately 83.0% (9,583/11,541) involve collisions with motor vehicles.

# Its severe injury proportion is 25.55% (2,949/11,541).

# Client implication: This group has one of the highest severe injury
# proportions. The agency should investigate injury patterns among older
# individuals and consider whether age-related safety concerns warrant
# additional attention in traffic safety planning.

# Cluster 2
cluster2 <- subset(us_subset2, km_cluster == "2")

summary(cluster2)

## Small, unusual vehicle-related cluster
# This cluster contains only 27 observations, making it substantially
# smaller than the other groups.
# The median age is 43, with a median of 1 occupant and a median vehicle
# model year of 2001. Observations are centered around 11 AM.
# The recorded number of vehicles is unusually high, with a median of 80.

# Its severe injury proportion is 7.41% (2/27).

# Client implication: This group should be interpreted very cautiously
# because of its extremely small sample size. The unusually high recorded
# number of vehicles should also be investigated before drawing conclusions
# about the characteristics of this group.

# Cluster 3
cluster3 <- subset(us_subset2, km_cluster == "3")

summary(cluster3)

## Early-twenties cluster
# This cluster contains 15,034 observations.
# The median age is 23, with a median of 2 occupants and a median vehicle
# model year of 1997. Observations are centered around 5 PM.
# Approximately 79.1% (11,890/15,034) involve collisions with motor vehicles.

# Its severe injury proportion is 18.40% (2,766/15,034).

# Client implication: The agency could investigate late-afternoon traffic
# patterns and the large representation of motor-vehicle collisions in
# this group. These observations may help identify opportunities for
# targeted traffic safety and collision-prevention initiatives.

# Cluster 4
cluster4 <- subset(us_subset2, km_cluster == "4")

summary(cluster4)

## Early-morning, late-twenties cluster
# This cluster contains 10,300 observations.
# The median age is 28, with a median of 1 occupant and a median vehicle
# model year of 2001. Observations are centered around 6 AM.
# This group also has relatively high recorded alcohol and speed involvement
# and a larger proportion of fixed-object collisions.

# Approximately 9.2% (951/10,300) involve recorded alcohol use.
# Approximately 14.4% (1,486/10,300) involve recorded speed involvement.
# Approximately 20.7% (2,131/10,300) involve collisions with fixed objects.

# Its severe injury proportion is 25.95% (2,673/10,300).

# Client implication: This group has the highest severe injury proportion
# among the six clusters. The agency should consider investigating
# early-morning traffic patterns, impaired driving, speed involvement,
# and collision types when evaluating potential traffic safety initiatives.

# Cluster 5
cluster5 <- subset(us_subset2, km_cluster == "5")

summary(cluster5)

## Late-twenties cluster with newer vehicles
# This cluster contains 11,987 observations.
# The median age is 28, with a median of 2 occupants and a median vehicle
# model year of 2009. Observations are centered around 4 PM.

# Its severe injury proportion is 10.22% (1,225/11,987).

# Client implication: This group has a relatively low severe injury
# proportion compared with Clusters 1, 3, and 4.
# The agency could investigate whether differences in vehicle model year,
# age, or other characteristics help explain this pattern.

# Cluster 6
cluster6 <- subset(us_subset2, km_cluster == "6")

summary(cluster6)

## Bus-related cluster
# This cluster contains only 112 observations, making it substantially
# smaller than the other groups. Approximately 98.2% (110/112) of its
# observations involve buses.

# The median age is 14, with a median of 34 occupants and a median vehicle
# model year of 2000. Its severe injury proportion is only 1.79% (2/112).

# Client implication: The agency should examine this group separately
# because bus-related observations have very different characteristics
# from the other groups. However, the small sample size means the low
# severe injury proportion should be interpreted cautiously.

################################
# Interpretations -------------#
################################

# The six clusters identify groups of observations with different
# characteristics based on age, number of occupants, vehicle model year,
# hour, and number of vehicles.

# Cluster 1: Older individuals, with a 25.55% severe injury proportion.

# Cluster 2: A very small group with unusual recorded vehicle counts
# and a 7.41% severe injury proportion. Its small sample size requires
# cautious interpretation.

# Cluster 3: Younger individuals and late-afternoon observations,
# with an 18.40% severe injury proportion.

# Cluster 4: Late-twenties individuals and early-morning observations,
# with the highest severe injury proportion at 25.95%.

# Cluster 5: Late-twenties individuals and newer vehicles,
# with a 10.22% severe injury proportion.

# Cluster 6: A small, bus-related group with a severe injury proportion
# of 1.79%. Its small sample size requires cautious interpretation.

# Overall, the differences in severe injury proportions suggest that
# certain groups may warrant closer investigation by the agency.
# In particular, Clusters 1 and 4 have the highest severe injury
# proportions, while Clusters 5 and 6 have lower proportions.

# These clusters are exploratory groupings, not evidence that age,
# vehicle model year, or time of day directly causes injury severity.

################################
# Cluster Summary Table -------#
################################

us_subset2$severe_num <- as.numeric(as.character(us_subset2$severe_bin))

# Compare the median characteristics of each cluster.
cluster_summary <- aggregate(
  cbind(AGE, NUMOCCS, MOD_YEAR, HOUR, NUM_VEH, severe_num) ~ km_cluster,
  data = us_subset2,
  FUN = median
)

cluster_summary

table(us_subset2$km_cluster)

# The original dataset has a median age of 32 and a median model year
# of approximately 2002.

# Cluster 1: Median age of 61, substantially above the overall median.
# Median occupants of 1 and median model year of 2002.
# This is the older-adult cluster.

# Cluster 2: Median age of 43, above the overall median.
# Median occupants of 1 and median model year of 2001.
# This cluster contains only 27 observations and has an unusually
# high median number of vehicles (80).

# Cluster 3: Median age of 23, below the overall median.
# Median occupants of 2 and median model year of 1997.
# Median hour of 17 (5 PM), later than the overall median hour.

# Cluster 4: Median age of 28, below the overall median.
# Median occupants of 1 and median hour of 6 AM,
# considerably earlier than the overall median hour.

# Cluster 5: Median age of 28, below the overall median.
# Median model year of 2009, newer than the overall median model year.
# Median hour of 16 (4 PM).

# Cluster 6: Median age of 14, substantially below the overall median.
# Median occupants of 34, substantially higher than the overall dataset,
# largely reflecting the bus-related records.

################################
# Injury Rate by Cluster ------#
################################

# Compare the proportion of severe injury observations across clusters.
# This helps the agency identify groups with relatively higher
# and lower severe injury proportions.

cluster_injury <- aggregate(
  severe_num ~ km_cluster,
  data = us_subset2,
  FUN = mean
)

ggplot(data = cluster_injury) +
  geom_bar(aes(x = km_cluster, y = severe_num),
           stat = "identity") +
  labs(title = "Severe Injury Proportion by Cluster",
       x = "Cluster",
       y = "Severe Injury Proportion") +
  scale_y_continuous(labels = scales::percent) +
  theme_minimal()

# Client implication:
# Clusters 1 and 4 have the highest severe injury proportions,
# at 25.55% and 25.95%, respectively.
# Cluster 3 also has a relatively high severe injury proportion
# of 18.40%.

# Cluster 5 has a lower severe injury proportion of 10.22%.
# Cluster 2 has a severe injury proportion of 7.41%, but its
# small sample size of only 27 observations requires caution.
# Cluster 6 has the lowest severe injury proportion at 1.79%,
# although it contains only 112 observations.

# These differences can help the agency prioritize additional analysis
# of the characteristics and circumstances represented in each group.