# Mikayla Froemming
# 11/26/2026
# CASDataset

library(reshape2)

################################
# K-Means Clustering ----------#
################################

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

# Looking more in depth at cluster 1
cluster1 <- subset(us_subset2, km_cluster == "1")

summary(cluster1)

# Early-twenties cluster
# Cluster 1 is centered around late afternoon/evening (5 PM), with a median age of 23.
# Median of 2 occupants, and model year of 2003.
# Mainly collisions against motor vehicles specifically (80.35%)
# It also has a severe injury rate of 14.27% (1,961 / 11,786)

# Cluster 2
cluster2 <- subset(us_subset2, km_cluster == "2")

summary(cluster2)

## Late-twenties cluster
# Cluster 2 is centered around early morning (6 AM), with a median age of 28.
# Median of 2 occupants, and model year of 2001.
# Also has the highest markings for drinking and speed related crashes (9.57%, and 14.94%).
# Has a larger proportion of fixed-object collisions compared to the other clusters.
# It has a severe injury rate of 25.94% (2,551 / 7,292)

# Cluster 3
cluster3 <- subset(us_subset2, km_cluster == "3")

summary(cluster3)

## Elderly cluster
# Cluster 3 is centered around afternoon (2 PM), with a median age of 61.
# Median occupants of  1, and a model year of 2001.
# It has a higher severe injury rate than the rest of the clusters, 27.44%.

# Cluster 4
cluster4 <- subset(us_subset2, km_cluster == "4")

summary(cluster4)

## Mid-twenties cluster
# Cluster 4 is centered around afternoon (4 PM), with a median age of 25.
# Median of 2 occupants, with a model year of 1994.
# It has a severe injury rate of 18.57%.

# Cluster 5
cluster5 <- subset(us_subset2, km_cluster == "5")

summary(cluster5)

## Middle-aged cluster
# Cluster 5 is centered around afternoon (2 PM), with a median age of 42.
# Median of 1 occupant, with a model year of 2013.
# It has a severe injury rate of 9.84%, the lowest of the main clusters.

# Cluster 6
cluster6 <- subset(us_subset2, km_cluster == "6")

summary(cluster6)

## Bus-related cluster
# Cluster 6 is centered around afternoon (3 PM), with a median age of 14.
# Median occupants of 34, with a model year of 2000.
# Important note: 115 of 118 of the records are buses.
# It has an injury rate of 1.69%.

## Clusters and their most defining characteristics
# Cluster 1 has the youngest population, where most crashes take place
# in the evening.

# Cluster 2 has the late-twenties population, where most crashes take place
# in the early morning (involving more stationary objects).

# Cluster 3 has the elderly population, with the highest severity injury
# proportion.

# Cluster 4 has the mid-twenties population, with the median of older vehicles.

# Cluster 5 has the middle-aged population, newer vehicles, and the lowest
# severe injury proportion among the main clusters.

# Cluster 6 is the bus-related populations, high occupant counts, and a small
# cluster.

# The biggest separation comes from the numerical variables.