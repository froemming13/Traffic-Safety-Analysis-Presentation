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
# Cluster 1 is centered around afternoon (3 PM), with a median age of 14.
# Median occupants of 34, with a model year of 2000.
# Important note: 115 of 118 of the records are buses.
# It has an injury rate of 1.69% (2/118).

# Cluster 2
cluster2 <- subset(us_subset2, km_cluster == "2")

summary(cluster2)

## Mid-twenties cluster
# Cluster 2 is centered around afternoon (4 PM), with a median age of 24.
# Median of 2 occupants, with a model year of 1994.
# It has a severe injury rate of 18.37% (1,743/9,487).

# Cluster 3
cluster3 <- subset(us_subset2, km_cluster == "3")

summary(cluster3)

# Early-twenties cluster
# Cluster 3 is centered around late afternoon/evening (5 PM), with a median age of 23.
# Median of 2 occupants, and model year of 2004.
# Mainly collisions against motor vehicles specifically (80.35%).
# It also has a severe injury rate of 13.88% (1,903/13,715).

# Cluster 4
cluster4 <- subset(us_subset2, km_cluster == "4")

summary(cluster4)

## Late-twenties cluster
# Cluster 4 is centered around early morning (6 AM), with a median age of 28.
# Median of 2 occupants, and model year of 2001.
# Also has the highest markings for drinking and speed related crashes.
# Has a larger proportion of fixed-object collisions compared to the other clusters.
# It has a severe injury rate of 25.88% (2,564/9,908)

# Cluster 5
cluster5 <- subset(us_subset2, km_cluster == "5")

summary(cluster5)

## Elderly cluster
# Cluster 5 is centered around afternoon (2 PM), with a median age of 61.
# Median occupants of  1, and a model year of 2001.
# It has a higher severe injury rate than the rest of the clusters, 27.74%

# Cluster 6
cluster6 <- subset(us_subset2, km_cluster == "6")

summary(cluster6)

## Middle-aged cluster
# Cluster 6 is centered around afternoon (2 PM), with a median age of 45.
# Median of 1 occupant, with a model year of 2013.
# It has a severe injury rate of 10.33%, the lowest of the main clusters.

################################
# Interpretations -------------#
################################

# Cluster 1: The bus-related cluster, characterized by extreme
# occupant counts and a very small sample size.

# Cluster 2: The mid-twenties cluster, has older vehicles (median year of 1994).

# Cluster 3: Younger-adults, crashes concentrated in late afternoon (5 PM).

# Cluster 4: Late-twenties and early-morning crashes (6 AM).

# Cluster 5: The elderly cluster, highest severe injury proportion 
# among all six clusters.

# Cluster 6: Middle-aged cluster, newer vehicles, and lowest severe injury
# proportion among the non-bus clusters.

# Biggest separation comes from the numerical variables,
# particularly age, hour, vehicle, model year, and number of occupants.

################################
# Cluster Summary Table -------#
################################

us_subset2$severe_num <- as.numeric(as.character(us_subset2$severe_bin))

cluster_summary <- aggregate(
  cbind(AGE, NUMOCCS, MOD_YEAR, HOUR, NUM_VEH, severe_num) ~ km_cluster,
  data = us_subset2,
  FUN = median
)

cluster_summary

table(us_subset2$km_cluster)

# In relation to the original dataset:

summary(us_subset2)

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

# This allows us to see the proportion of severe injuries each cluster/grouping
# takes up.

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

