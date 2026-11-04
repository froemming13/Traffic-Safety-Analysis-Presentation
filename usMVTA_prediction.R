# Mikayla Froemming
# 11/03/2026
# CAS Dataset

rm(list = ls())

# Libraries

library(rpart)
library(rpart.plot) 
library(tidyverse)
library(pROC)
library(randomForest)
library(tidymodels)
library(CASdatasets)

################################
# Data Preparation-------------#
################################

data <- (package = "CASdatasets") #selecting pre-downloaded CASdatasets package

data(usMVTA) #selecting usMVTA from the package

us_whole <- usMVTA #assigning entire dataset to a variable for manipulation

str(us_whole) #checking to ensure dataset was pulled correctly
summary(us_whole) #checking summary of dataset values

set.seed(13) #setting seed to ensure reproducibility

random_sample <- sample(1:nrow(usMVTA), size = 50000) #selecting a sample under the seed
us_subset <- usMVTA[random_sample, ] #putting the subset into a variable for further use

head(us_subset) #checking data in subset
nrow(us_subset) #checking number of rows

################################
# Data Cleaning ---------------#
################################



################################
# Training & Test Data --------#
################################

# (1.) Split the data in a 70% split with seed 13.

RNGkind(sample.kind = "default")

train.idx <- sample(x = 1:nrow(us_subset), size = 0.7*nrow(us_subset))

train.df <- us_subset[train.idx,]
test.df <- us_subset[-train.idx,]

train.df <- subset(train.df, select = -c(ST_CASE))