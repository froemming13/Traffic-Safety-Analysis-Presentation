# Mikayla Froemming
# 11/18/2026
# CASDataset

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

final_usforest
# OOB rate is 14.73%, about the same as earlier.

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
# We have a specificity of 0.781 and a sensitivity of 0.761
# So, we will predict a non-severe injury 78.1% of the time there is actually
# a non-severe injury.
# We will predict a severe injury 76.1% of the time when a severe
# injury actually occurs.

# Area under the curve is 0.844

# Now we are creating a column of predicted values to see how our forest performs.
pi_star <- coords(rocCurve, "best", ret="threshold")$threshold[1]
pi_star

# Now we use the pi_star cutoff (0.205) to create our predictions.
test.df$forest_pred <- as.factor(ifelse(pi_hat > pi_star, "1", "0"))
test.df

# Compare actual and predicted values
table(test.df$severe_bin, test.df$forest_pred)

# The model correctly classified 9,454 non-severe crashes (true negatives)
# and 2,200 severe crashes (true positives).
# It incorrectly classified 2,656 non-severe crashes as severe (false positives)
# and 690 severe crashes as non-severe (false negatives).

# The model achieved an overall accuracy of 77.7%.

################################
# Logistic Regression ---------#
################################

# Now, we are going to see the relative importance of our variables
# for fitting a logistic regression model.

varImpPlot(final_usforest, type = 1)

# From the provided image, we can see the ranking of our variables.
# This allows me to put each variable in to see how it improves the model.

# I am choosing a binomial family with a logit link to allow for the use of
# odds for future interpretation and odds ratios.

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

################################
# MLE Interpretations ---------#
################################

coef(m9)
beta <- coef(m9)

exp(beta)

confint(m9)
exp(confint(m9))

# The final logistic regression model helps the traffic safety agency identify
# characteristics associated with higher or lower odds of severe injury.
# Odds ratios greater than 1 indicate higher odds, while odds ratios below 1
# indicate lower odds compared with the reference category.
# Confidence intervals that do not include 1 indicate statistically
# significant associations at the 5% significance level.
# These findings can help the agency identify areas for further investigation
# and inform traffic safety planning. They do not establish causation.

## Significant Increases in Odds

# PREVYes: (2.706, 3.074)
# Observations in this category had approximately 171% to 207% higher odds
# of severe injury than those who have not had a previous incident. This may help the agency
# investigate whether previous involvement is associated with injury severity.

# PREVUnknown: (4.978, 6.354)
# Observations with unknown previous involvement had approximately 398% to
# 535% higher odds than those who have not had a previous incident. The agency should investigate
# whether missing or unrecorded information contributes to this pattern.

# AGE: (1.021, 1.024)
# Each additional year of age was associated with approximately 2.1% to 2.4%
# higher odds of severe injury. This can help the agency examine age-related
# differences when developing traffic safety initiatives.

# DRINKINGYes: (2.349, 2.915)
# Observations involving alcohol had approximately 135% to 192% higher odds
# of severe injury than observations without recorded alcohol involvement.
# This supports continued attention to impaired-driving prevention.

# BODY_TYP2-door sedan: (1.059, 1.497)
# These observations had approximately 6% to 50% higher odds than those in 2-3 door hatchbacks. 
# This may be useful when examining differences in injury severity across vehicle types.

# BODY_TYPmotorcycles: (14.659, 25.296)
# Motorcycle observations had approximately 1,366% to 2,430% higher odds
# than those in 2-3 door hatchbacks. This is a particularly strong
# association and suggests motorcycle safety deserves further investigation.

# DRUGSYes: (2.777, 4.064)
# Observations involving drugs had approximately 178% to 306% higher odds
# of severe injury than observations without recorded drug involvement.
# This supports attention to drug-impaired driving prevention.

## Significant Decreases in Odds

# HARM_EVCollision with MVT: (0.257, 0.296)
# These observations had approximately 70% to 74% lower odds of severe injury
# than those who had a collision with a fixed object The agency can use this finding
# to investigate differences in injury severity across collision types.

# HARM_EVCollision with object not fixed: (0.126, 0.166)
# These observations had approximately 83% to 87% lower odds than
# those who had a collision with a fixed object.

# BODY_TYPlight trucks: (0.399, 0.581)
# Light truck observations had approximately 42% to 60% lower odds than
# those in 2-3 door hatchbacks.

# BODY_TYPmedium/heavy trucks: (0.102, 0.193)
# Medium/heavy truck observations had approximately 81% to 90% lower odds
# than those in 2-3 door hatchbacks.

# BODY_TYPbuses: (0.032, 0.201)
# Bus observations had approximately 80% to 97% lower odds than
# those in 2-3 door hatchbacks.

# BODY_TYPother automobiles: (0.049, 0.092)
# These observations had approximately 91% to 95% lower odds than
# those in 2-3 door hatchbacks.

# HOUR: (0.979, 0.987)
# Each additional hour was associated with approximately 1.3% to 2.1%
# lower odds of severe injury. The agency could investigate whether
# injury severity patterns differ across times of day.

# MOD_YEAR: (0.961, 0.968)
# Each additional vehicle model year was associated with approximately
# 3.2% to 3.9% lower odds of severe injury. This may warrant further
# investigation into differences across vehicle model years.

## Not Statistically Significant

# The following categories had confidence intervals that included 1.
# Therefore, the model did not provide sufficient evidence of an association
# with severe injury at the 5% significance level:

# HARM_EVNon-collision
# BODY_TYP(4,5)-door hatchback
# BODY_TYPother vehicles
# BODY_TYP4-door sedan
# BODY_TYPconvertible
# BODY_TYPstation wagon
# RACEBlack
# RACEHispanic

# These findings do not establish that these categories have no relationship
# with injury severity. They indicate that the model did not find sufficient
# statistical evidence of an association at the selected significance level.

## Additional Demographic Finding

# RACEWhite: (1.325, 1.805)
# This category had approximately 32% to 81% higher odds than the reference
# race category (Asian). This should be interpreted cautiously and should not be
# treated as evidence that race causes differences in injury severity.
# The agency should consider data quality, exposure differences, and broader
# roadway and social conditions before drawing conclusions.

################################
# Lasso & Ridge ---------------#
################################
RNGkind(sample.kind = "default")
set.seed(13)

test.df <- subset(test.df, select = -c(ST_CASE))

# (1). Logistic regression

lr_mle <- glm(severe_bin ~ .,
              data = train.df,
              family = binomial(link = "logit"))

lr_mle_coefs <- coef(lr_mle)
lr_mle_coefs

# (2). Lasso & Ridge regression

x.train <- model.matrix(severe_bin ~ .,
                        data = train.df)[,-1]

x.test <- model.matrix(severe_bin ~ .,
                       data = test.df)[,-1]

y.train <- as.numeric(as.character(train.df$severe_bin))
y.test <- as.numeric(as.character(test.df$severe_bin))

# Had issues with extra columns, double checking to ensure they match
ncol(x.train)
ncol(x.test)

colnames(x.train)
colnames(x.test)

# Removing extra columns if necessary

x.test <- x.test[, colnames(x.train), drop = FALSE]

# (3). Using cross validation to estimate our models

set.seed(13)

lr_lasso_cv <- cv.glmnet(x.train,
                         y.train,
                         family = binomial(link = "logit"),
                         alpha = 1)

lr_ridge_cv <- cv.glmnet(x.train,
                         y.train,
                         family = binomial(link = "logit"),
                         alpha = 0)

best_lasso_lambda <- lr_lasso_cv$lambda.min
best_ridge_lambda <- lr_ridge_cv$lambda.min


# (4). Fitting final models

final_lasso <- glmnet(x.train, y.train,
                      family = binomial(link = "logit"),
                      alpha = 1,
                      lambda = best_lasso_lambda)

final_ridge <- glmnet(x.train, y.train,
                      family = binomial(link = "logit"),
                      alpha = 0,
                      lambda = best_ridge_lambda)


# (5). Comparing coefficients

lr_lasso_coefs <- coef(final_lasso)
lr_ridge_coefs <- coef(final_ridge)

lr_lasso_coefs
lr_ridge_coefs


# (6). Predicted probabilities

test.df.preds <- test.df %>%
  mutate(mle_pred = predict(lr_mle, newdata = test.df,
                            type = "response"),
         lasso_pred = predict(final_lasso, x.test,
                              type = "response")[,1],
         ridge_pred = predict(final_ridge, x.test,
                              type = "response")[,1])

# The predicted probabilities from the three models were highly
# correlated. This suggests that the models produced very similar predictions
# on the test dataset. Lasso and Ridge regularization did not substantially change
# the overall pattern of predicted probabilities compared to the MLE model.

# MLE and Lasso are 99.92% correlated.
cor(test.df.preds$mle_pred, test.df.preds$lasso_pred)

# MLE and Ridge are 99.54% correlated.
cor(test.df.preds$mle_pred, test.df.preds$ridge_pred)

# Ridge and Lasso are 99.71% correlated.
cor(test.df.preds$ridge_pred, test.df.preds$lasso_pred)

# MLE ROC Curve and Classification
mle_roc <- roc(response = test.df.preds$severe_bin,
                 predictor = test.df.preds$mle_pred,
                 levels = c("0", "1"))

plot(mle_roc, print.thres = TRUE, print.auc = TRUE)

# Find the best threshold
mle_pi_star <- coords(mle_roc, "best", ret = "threshold")$threshold[1]
mle_pi_star

# Create predicted classifications using the threshold
test.df.preds$mle_prediction <- as.factor(
  ifelse(test.df.preds$mle_pred > mle_pi_star, "1", "0")
)

table(test.df.preds$severe_bin, test.df.preds$mle_prediction)

# Lasso ROC Curve and Classification
lasso_roc <- roc(response = test.df.preds$severe_bin,
               predictor = test.df.preds$lasso_pred,
               levels = c("0", "1"))

plot(lasso_roc, print.thres = TRUE, print.auc = TRUE)

# Find the best threshold
lasso_pi_star <- coords(lasso_roc, "best", ret = "threshold")$threshold[1]
lasso_pi_star

# Create predicted classifications using the threshold
test.df.preds$lasso_prediction <- as.factor(
  ifelse(test.df.preds$lasso_pred > lasso_pi_star, "1", "0")
)

table(test.df.preds$severe_bin, test.df.preds$lasso_prediction)


# Ridge ROC Curve and Classification
ridge_roc <- roc(response = test.df.preds$severe_bin,
                 predictor = test.df.preds$ridge_pred,
                 levels = c("0", "1"))

plot(ridge_roc, print.thres = TRUE, print.auc = TRUE)

# Find the best threshold
ridge_pi_star <- coords(ridge_roc, "best", ret = "threshold")$threshold[1]
ridge_pi_star

# Create predicted classifications using the threshold
test.df.preds$ridge_prediction <- as.factor(
  ifelse(test.df.preds$ridge_pred > ridge_pi_star, "1", "0")
)

table(test.df.preds$severe_bin, test.df.preds$ridge_prediction)

################################
# Model Comparison ------------#
################################

# (1). ROC curves

mle_roc <- roc(response = test.df$severe_bin,
               predictor = test.df.preds$mle_pred,
               levels = c("0","1"))

lasso_roc <- roc(response = test.df$severe_bin,
                 predictor = test.df.preds$lasso_pred,
                 levels = c("0","1"))

ridge_roc <- roc(response = test.df$severe_bin,
                 predictor = test.df.preds$ridge_pred,
                 levels = c("0","1"))

plot(mle_roc, col = "blue", print.auc = TRUE,
     main = "ROC Curve Comparison")

plot(lasso_roc, col = "red", add = TRUE,
     print.auc = TRUE, print.auc.y = 0.4)

plot(ridge_roc, col = "green", add = TRUE,
     print.auc = TRUE, print.auc.y = 0.3)

plot(rocCurve, col = "black", add = TRUE,
     print.auc = TRUE, print.auc.y = 0.2)

legend("bottomright",
       legend = c("MLE", "Lasso", "Ridge", "Random Forest"),
       col = c("blue", "red", "green", "black"),
       lwd = 2)


# (2). AUC values

# The MLE, Lasso, and Ridge models showed a very similar performance.
# Lasso produced the highest AUC among the three, but the difference was minimal
# and suggests that regularization did not meaningfully improve the model's ability
# to differentiate between the outcome. This is because
# the dataset (in the sample), is relatively narrow with 17 variables.
# This result matches the high correlation predictions across the three.
# The separate model (represented by the Random Forest) achieved the highest
# AUC, showing slightly stronger differentiation.

# However, logistic regression remains competitive, and offers the
# advantage of interpretability.

auc(mle_roc) # 0.8371
auc(lasso_roc) # 0.8375
auc(ridge_roc) # 0.8366
auc(rocCurve) # 0.8439

# (3). Specificity and Sensitivity

## Random Forest
# The model correctly classified 9,454 non-severe crashes (true negatives)
# and 2,200 severe crashes (true positives).
# It incorrectly classified 2,656 non-severe crashes as severe (false positives)
# and 690 severe crashes as non-severe (false negatives).

# The model achieved an overall accuracy of 77.7%.
# Its sensitivity was 76.1%, meaning it correctly identified 76.1% of
# crashes that actually resulted in severe injuries or fatalities.
# Its specificity was 78.1%, meaning it correctly identified 78.1% of
# crashes that did not result in severe injuries or fatalities.

## Logistic Regression (MLE)
# The model correctly classified 9,231 non-severe crashes (true negatives)
# and 2,194 severe crashes (true positives).
# It incorrectly classified 2,879 non-severe crashes as severe (false positives)
# and 696 severe crashes as non-severe (false negatives).

# The model achieved an overall accuracy of 76.2%.
# Its sensitivity was 75.9% and its specificity was 76.2%.

## Lasso
# The model correctly classified 9,302 non-severe crashes (true negatives)
# and 2,180 severe crashes (true positives).
# It incorrectly classified 2,808 non-severe crashes as severe (false positives)
# and 710 severe crashes as non-severe (false negatives).

# The model achieved an overall accuracy of 76.5%.
# Its sensitivity was 75.4% and its specificity was 76.8%.

## Ridge
# The model correctly classified 9,218 non-severe crashes (true negatives)
# and 2,200 severe crashes (true positives).
# It incorrectly classified 2,892 non-severe crashes as severe (false positives)
# and 690 severe crashes as non-severe (false negatives).

# The model achieved an overall accuracy of 76.1%.
# Its sensitivity was 76.1% and its specificity was 76.1%.
