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

## Bus-related cluster
# This cluster contains only 118 observations, making it substantially
# smaller than the other clusters. Approximately 97.5% (115/118) of its
# observations involve buses.

# The median age is 14, with a median of 34 occupants and a median vehicle
# model year of 2000. Its severe injury proportion is only 1.69% (2/118).

# Client implication: The agency should examine this group separately
# because bus-related observations have very different characteristics
# from the other groups. However, the small sample size means the low
# severe injury proportion should be interpreted cautiously.

# Cluster 2
cluster2 <- subset(us_subset2, km_cluster == "2")

summary(cluster2)

## Mid-twenties cluster
# The median age is 24, with a median of 2 occupants and a median vehicle
# model year of 1994. This cluster contains 9,487 observations.

# Its severe injury proportion is 18.37% (1,743/9,487).

# Client implication: This group provides an opportunity to investigate
# injury severity among younger individuals and observations involving
# older vehicles. The agency could examine whether vehicle age and other
# characteristics contribute to patterns within this group.

# Cluster 3
cluster3 <- subset(us_subset2, km_cluster == "3")

summary(cluster3)

## Early-twenties cluster
# The median age is 23, with a median of 2 occupants and a median vehicle
# model year of 2004. Observations are centered around 5 PM.
# Approximately 80.35% involve collisions with motor vehicles.

# Its severe injury proportion is 13.88% (1,903/13,715).

# Client implication: The agency could investigate late-afternoon traffic
# patterns and the large representation of motor-vehicle collisions in
# this group. These observations may help identify opportunities for
# targeted traffic safety and collision-prevention initiatives.

# Cluster 4
cluster4 <- subset(us_subset2, km_cluster == "4")

summary(cluster4)

## Late-twenties cluster
# The median age is 28, with a median of 2 occupants and a median vehicle
# model year of 2001. Observations are centered around 6 AM.
# This group also has relatively high recorded alcohol and speed involvement
# and a larger proportion of fixed-object collisions.

# Its severe injury proportion is 25.88% (2,564/9,908).

# Client implication: This group has one of the highest severe injury
# proportions. The agency should consider investigating early-morning
# traffic patterns, impaired driving, speed involvement, and collision
# types when evaluating potential traffic safety initiatives.

# Cluster 5
cluster5 <- subset(us_subset2, km_cluster == "5")

summary(cluster5)

## Elderly cluster
# The median age is 61, with a median of 1 occupant and a median vehicle
# model year of 2001. This group has the highest severe injury proportion
# among all six clusters, at 27.74%.

# Client implication: This finding suggests that observations involving
# older individuals deserve particular attention in traffic safety
# planning. The agency could further investigate age-related injury
# patterns and evaluate whether additional safety education or prevention
# initiatives would be beneficial.

# Cluster 6
cluster6 <- subset(us_subset2, km_cluster == "6")

summary(cluster6)

## Middle-aged cluster
# The median age is 45, with a median of 1 occupant and a median vehicle
# model year of 2013. Observations are centered around 2 PM.
# This group has the lowest severe injury proportion among the larger
# clusters, at 10.33%.

# Client implication: This group provides a useful comparison with
# clusters that have higher severe injury proportions. The agency could
# investigate whether differences in vehicle model year, age, or other
# characteristics help explain the lower proportion.

################################
# Interpretations -------------#
################################

# The six clusters identify groups of observations with different
# characteristics based on age, number of occupants, vehicle model year,
# hour, and number of vehicles.

# Cluster 1: A small, bus-related group with a severe injury proportion
# of 1.69%. Its small sample size requires cautious interpretation.

# Cluster 2: Younger individuals and older vehicles, with an 18.37%
# severe injury proportion.

# Cluster 3: Younger individuals and late-afternoon observations,
# with a 13.88% severe injury proportion.

# Cluster 4: Late-twenties individuals and early-morning observations,
# with a 25.88% severe injury proportion.

# Cluster 5: Older individuals, with the highest severe injury proportion
# of all six clusters at 27.74%.

# Cluster 6: Middle-aged individuals and newer vehicles, with the lowest
# severe injury proportion among the larger clusters at 10.33%.

# Overall, the differences in severe injury proportions suggest that
# certain groups may warrant closer investigation by the agency.
# In particular, Clusters 4 and 5 have substantially higher severe injury
# proportions than Clusters 3 and 6.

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

# Cluster 1: Median age of 14, substantially below the overall median.
# Median occupants of 34, substantially higher than the overall dataset,
# largely reflecting the bus-related records.

# Cluster 2: Median age of 24, below the overall median.
# Median model year of 1994, considerably older than the overall dataset.

# Cluster 3: Median age of 23, below the overall median.
# Median hour of 17 (5 PM), later than the overall median hour.

# Cluster 4: Median age of 28, below the overall median.
# Median hour of 6 AM, considerably earlier than the overall median hour.

# Cluster 5: Median age of 61, substantially above the overall median,
# making it the elderly cluster.

# Cluster 6: Median age of 45, above the overall median.
# Median model year of 2013, newer than the overall median model year.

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
# Clusters 4 and 5 have the highest severe injury proportions, while
# Cluster 6 has the lowest proportion among the larger groups.
# These differences can help the agency prioritize additional analysis
# of the characteristics and circumstances represented in each group.