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













