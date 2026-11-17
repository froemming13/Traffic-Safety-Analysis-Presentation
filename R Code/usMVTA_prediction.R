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
                        trees = 100) %>%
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
                               mtry = best_mtry %>% pull(mtry),
                               importance = TRUE
                               )


################################
# Forest Results --------------#
################################

# ROC Curve
# Assuming positive event is "1" (Severe Injury)

pi_hat <- predict(final_usforest, test.df, type = "prob")[,"1"]
pi_hat

rocCurve <- roc(response = test.df$severe_bin, 
                predictor = pi_hat, #the predicted probabilities
                levels = c("0","1"))

plot(rocCurve, print.thres = TRUE, print.auc = TRUE)

# Interpretations:
# We have a specificity of 0.783 and a sensitivity of 0.760
# So, we will predict a non-severe injury 78.3% of the time there is actually
# a non-severe injury.
# However, we will predict a severe injury 76.0% of the time when a severe
# injury actually occurs.

# Area under the curve is 0.845

# Now we are creating a column of predicted values to see how our forest performs.
pi_star <- coords(rocCurve, "best", ret="threshold")$threshold[1]
pi_star

# Now we use the pi_star cutoff (0.205) to create our predictions.
test.df$forest_pred <- as.factor(ifelse(pi_hat > pi_star, "1", "0"))
test.df


################################
# Interpretations -------------#
################################

# Now, we are going to see the relative importance of our variables
# for fitting a logistic regression model.

varImpPlot(final_usforest, type = 1)

# From the provided image, we can see the ranking of our variables.
# We can see our top variable is PREV, followed by
# AGE, HARM_EV, DRINKING, and BODY_TYP.

# So, starting with model 1.

m1 <- glm(severe_bin ~ PREV,
          data = us_subset2,
          family = binomial(link = "logit"))

BIC(m1) #47053.75

# Model 2
m2 <- glm(severe_bin ~ PREV + AGE,
          data = us_subset2,
          family = binomial(link="logit"))

BIC(m2) #46103.82

# Model 3
m3 <- glm(severe_bin ~ PREV + AGE + HARM_EV,
          data = us_subset2,
          family = binomial(link="logit"))

BIC(m3) #43350.09

# Model 4
m4 <- glm(severe_bin ~ PREV + AGE + HARM_EV +
            DRINKING,
          data = us_subset2,
          family = binomial(link="logit"))

BIC(m4) #42643.84

# Model 5
m5 <- glm(severe_bin ~ PREV + AGE + HARM_EV +
            DRINKING + BODY_TYP,
          data = us_subset2,
          family = binomial(link="logit"))

BIC(m5) #39303.95

# Model 6
m6 <- glm(severe_bin ~ PREV + AGE + HARM_EV +
            DRINKING + BODY_TYP + HOUR,
          data = us_subset2,
          family = binomial(link="logit"))

BIC(m6) #39261.03

# Model 7
m7 <- glm(severe_bin ~ PREV + AGE + HARM_EV +
            DRINKING + BODY_TYP + HOUR + RACE,
          data = us_subset2,
          family = binomial(link="logit"))

BIC(m7) #37506.89


# Model 8
m8 <- glm(severe_bin ~ PREV + AGE + HARM_EV +
            DRINKING + BODY_TYP + HOUR + RACE +
            MOD_YEAR,
          data = us_subset2,
          family = binomial(link="logit"))

BIC(m8) #37109.16

# Model 9
m9 <- glm(severe_bin ~ PREV + AGE + HARM_EV +
            DRINKING + BODY_TYP + HOUR + RACE +
            MOD_YEAR + DRUGS,
          data = us_subset2,
          family = binomial(link="logit"))

BIC(m9) #36961.84

coef(m9)
beta <- coef(m9)

exp(beta)

confint(m9)
exp(confint(m9))



