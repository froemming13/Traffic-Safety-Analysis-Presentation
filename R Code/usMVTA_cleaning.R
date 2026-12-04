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
library(glmnet)
library(forcats)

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

# Removing NA values to reduce noise or incorrect predictions.
us_subset <- us_subset %>%
  filter(!is.na(severe_bin))

# Convert the binary response into a factor for classification models.
us_subset$severe_bin <- as.factor(us_subset$severe_bin)

# Check the final distribution of the response variable.
table(us_subset$severe_bin, useNA = "ifany")

# Check the sample size after removing missing outcomes.
nrow(us_subset)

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

# Imputing NA's as the median value for specific variables.
us_subset2$AGE[is.na(us_subset2$AGE)] <- median(us_subset2$AGE, na.rm = TRUE)
us_subset2$NUMOCCS[is.na(us_subset2$NUMOCCS)] <- median(us_subset2$NUMOCCS, na.rm = TRUE)
us_subset2$MOD_YEAR[is.na(us_subset2$MOD_YEAR)] <- median(us_subset2$MOD_YEAR, na.rm = TRUE)
us_subset2$HOUR[is.na(us_subset2$HOUR)] <- median(us_subset2$HOUR, na.rm = TRUE)

# Adding missing values to Non-collision.
us_subset2$HARM_EV <- as.character(us_subset2$HARM_EV)
us_subset2$HARM_EV[is.na(us_subset2$HARM_EV)] <- "Non-collision"

table(us_subset2$HARM_EV)

us_subset2$HARM_EV <- factor(us_subset2$HARM_EV)

# Adding an "Unknown" Category for Categorical Variables.
us_subset2 <- us_subset2 %>%
  mutate(
    GENDER = as.character(GENDER),
    GENDER = ifelse(is.na(GENDER), "Unknown", GENDER),
    GENDER = factor(GENDER)
  )

us_subset2 <- us_subset2 %>%
  mutate(
    RACE = as.character(RACE),
    RACE = ifelse(is.na(RACE), "Unknown", RACE),
    RACE = factor(RACE)
  )

us_subset2 <- us_subset2 %>%
  mutate(
    HIT_RUN = as.character(HIT_RUN),
    HIT_RUN = ifelse(is.na(HIT_RUN), "Unknown", HIT_RUN),
    HIT_RUN = factor(HIT_RUN)
  )

us_subset2 <- us_subset2 %>%
  mutate(
    BODY_TYP = as.character(BODY_TYP),
    BODY_TYP = ifelse(is.na(BODY_TYP), "Unknown", BODY_TYP),
    BODY_TYP = factor(BODY_TYP)
  )

us_subset2 <- us_subset2 %>%
  mutate(
    WEATHER = as.character(WEATHER),
    WEATHER = ifelse(is.na(WEATHER), "Unknown", WEATHER),
    WEATHER = factor(WEATHER)
  )

us_subset2 <- us_subset2 %>%
  mutate(
    PREV = as.character(PREV),
    PREV = ifelse(is.na(PREV), "Unknown", PREV),
    PREV = factor(PREV,
                  levels = c("0", "1", "Unknown"),
                  labels = c("No", "Yes", "Unknown"))
  )

# Condensing 21 levels down for BODY_TYP
table(us_subset2$BODY_TYP)
us_subset2 <- us_subset2 %>%
  mutate(BODY_TYP = fct_collapse(BODY_TYP, `other vehicles` = c("sedan (unknown door number)",
                                 "large limousine", "hatchback (unknown door number)",
                                 "auto-based pickup", "auto-based panel",
                                 "3-door coupe")))
table(us_subset2$BODY_TYP)

# Finally, removing SPEC_USE as it has minimal reports of special use.
us_subset2 <- us_subset2 %>%
  select(-c(SPEC_USE))

# And now, checking the data set.
str(us_subset2)
summary(us_subset2)
colSums(is.na(us_subset2))
View(us_subset2)

