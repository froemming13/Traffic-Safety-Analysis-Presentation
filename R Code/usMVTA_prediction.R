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

summary(us_subset)

################################
# Data Cleaning ---------------#
################################

# Define the binary outcome
us_subset <- us_subset %>%
  mutate(severe_bin = ifelse(INJ_SEV %in% c("Fatal Injury", "Serious Injury"), 1,
                             ifelse(INJ_SEV %in% c("Minor Injury", "Possible Injury", "No Injury"),
                                    0, NA)
                             )
         )

table(us_subset$INJ_SEV, useNA="ifany")
table(us_subset$severe_bin, useNA = "ifany")

# Imputing NA values as the median
us_subset$severe_bin[is.na(us_subset$severe_bin)] <- median(us_subset$severe_bin, na.rm = TRUE)

us_subset$severe_bin <- as.factor(us_subset$severe_bin)

table(us_subset$severe_bin, useNA="ifany")

# We need to remove variables that should not be in the models.

# ST_CASE, VEH_NO, and PER_NO are identifiers
# INJ_SEV was used to create the response variable
# MAX_SEV describes the highest injury severity in the crash...
#         which can give away information about our response.
# MARITAL was randomly assigned according to the dataset documentation
# Other variables are being left out intially because of high
# missingness or because they are not needed for our first model.
# Confidential information is also removed.

us_subset1 <- us_subset %>%
  select(-c(
         INJ_SEV, VEH_NO, PER_NO, MAX_SEV, MARITAL,
         MAKE, MODEL, MAKEMODEL,
         DR_ZIP, COUNTYNAME, STATENAME, COUNTY, ZCTA,
         SEG, PJ, STRATUM, PSU, SOURCE,
         WEIGHT, DR_DRINK, POP2018,
         DEFORMED))

table(us_subset1$PREV)

# Checking for missing values
colSums(is.na(us_subset1))
colMeans(is.na(us_subset1))

# TRAV_SP (55.67%), DR_SF1 (40.84%), REGION (34.53%),
# CDL_STAT (67.52%), PREV_ACC (70.37%), PREV_SUS (68.38%)
# PREV_DWI (68.39%), PREV_SPD (68.39%)
# These variables will be removed, as they have a high percent
# of missing values that cannot be imputed.

us_subset2 <- us_subset1 %>%
  select(-c(TRAV_SP, DR_SF1, REGION, CDL_STAT,
            PREV_ACC, PREV_SUS, PREV_DWI, PREV_SPD))
summary(us_subset2)

# Now that the variables have been narrowed down,
# further cleaning is required on a case-by-case basis.

# Imputing
us_subset2$AGE[is.na(us_subset2$AGE)] <- median(us_subset2$AGE, na.rm = TRUE)
us_subset2$NUMOCCS[is.na(us_subset2$NUMOCCS)] <- median(us_subset2$NUMOCCS, na.rm = TRUE)
us_subset2$MOD_YEAR[is.na(us_subset2$MOD_YEAR)] <- median(us_subset2$MOD_YEAR, na.rm = TRUE)
us_subset2$HOUR[is.na(us_subset2$HOUR)] <- median(us_subset2$HOUR, na.rm = TRUE)

# Adding missing values to highest-category.
us_subset2$HARM_EV <- as.character(us_subset2$HARM_EV)
us_subset2$HARM_EV[is.na(us_subset2$HARM_EV)] <- "Non-collision"

table(us_subset2$HARM_EV)

us_subset2$HARM_EV <- factor(us_subset2$HARM_EV)

# Adding an "Unknown" Category for Categorical Variables
us_subset2$GENDER <- as.character(us_subset2$GENDER)
us_subset2$GENDER[is.na(us_subset2$GENDER)] <- "Unknown"
us_subset2$GENDER <- as.factor(us_subset2$GENDER)

us_subset2$RACE <- as.character(us_subset2$RACE)
us_subset2$RACE[is.na(us_subset2$RACE)] <- "Unknown"
us_subset2$RACE <- as.factor(us_subset2$RACE)

us_subset2$HIT_RUN <- as.character(us_subset2$HIT_RUN)
us_subset2$HIT_RUN[is.na(us_subset2$HIT_RUN)] <- "Unknown"
us_subset2$HIT_RUN <- as.factor(us_subset2$HIT_RUN)

us_subset2$BODY_TYP <- as.character(us_subset2$BODY_TYP)
us_subset2$BODY_TYP[is.na(us_subset2$BODY_TYP)] <- "Unknown"
us_subset2$BODY_TYP <- as.factor(us_subset2$BODY_TYP)

us_subset2$WEATHER <- as.character(us_subset2$WEATHER)
us_subset2$WEATHER[is.na(us_subset2$WEATHER)] <- "Unknown"
us_subset2$WEATHER <- as.factor(us_subset2$WEATHER)

us_subset2$PREV <- as.character(us_subset2$PREV)
us_subset2$PREV[is.na(us_subset2$PREV)] <- "Unknown"
us_subset2$PREV <- as.factor(us_subset2$PREV)

# Condensing 21 levels down for BODY_TYP
table(us_subset2$BODY_TYP)
us_subset2 <- us_subset2 %>%
  mutate(BODY_TYP = fct_collapse(BODY_TYP, `other vehicles` = c("sedan (unknown door number)",
                                 "large limousine", "hatchback (unknown door number)",
                                 "auto-based pickup", "auto-based panel",
                                 "3-door coupe")))
table(us_subset2$BODY_TYP)

# Finally, removing SPEC_USE as it has minimal reports of special use
us_subset2 <- us_subset2 %>%
  select(-c(SPEC_USE))

# And now, checking the data set.
str(us_subset2)
summary(us_subset2)
colSums(is.na(us_subset2))

################################
# Training & Test Data --------#
################################

# (1.) Split the data in a 70% split with seed 13.

RNGkind(sample.kind = "default")
set.seed(13)
train.idx <- sample(x = 1:nrow(us_subset2), size = 0.7*nrow(us_subset2))

train.df <- us_subset2[train.idx,]
test.df <- us_subset2[-train.idx,]

train.df <- subset(train.df, select = -c(ST_CASE))
str(train.df)

################################
# Baseline Forest -------------#
################################

usforest <- randomForest(severe_bin ~ .,
                         data = train.df,
                         ntree = 500,
                         mtry = 4)

usforest

# Not horrible. OOB at 14.62%

################################
# Tuning Forest ---------------#
################################

# We will be finding a good mtry that optimizes the model.

# (1). Defining our model, our tunable parameter is mtry.
rf_model <- rand_forest(mtry = tune(),
                        trees = 500) %>%
  set_mode("classification") %>%
  set_engine("randomForest")

# (2). Creating a recipe
rf_rec <- recipe(severe_bin ~ .,
                 data = train.df)

# (3). Creating a workflow
rf_wf <- workflow() %>% add_model(rf_model) %>% add_recipe(rf_rec)

# (4). Creating folds for cross validation
set.seed(13)
folds <- vfold_cv(train.df, v = 5)

# (5). Tune the forest
rf_tuned <- tune_grid(
  rf_wf,
  resamples = folds,
  grid = tibble(mtry = c(1:17)),
  metrics = metric_set(roc_auc)
)

# (6). Extracting AUC estimates
rf_results <- rf_tuned %>% collect_metrics()
View(rf_results)

# Now we are going to automatically grab the best mtry value.
best_mtry <- select_best(rf_tuned, metric = "roc_auc")
best_mtry

# Fitting the final forest.
final_usforest <- randomForest(severe_bin ~ .,
                               data = train.df,
                               ntree = 500,
                               mtry = best_params %>% pull(mtry),
                               )

