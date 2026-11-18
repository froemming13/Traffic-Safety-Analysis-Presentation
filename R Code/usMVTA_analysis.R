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
# We will predict a severe injury 76.0% of the time when a severe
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


################################
# Lasso & Ridge ---------------#
################################
RNGkind(sample.kind = "default")
set.seed(13)

train2.idx <- sample(x = 1:nrow(us_subset2), size = 0.7*nrow(us_subset2))

train2.df <- us_subset2[train.idx,]
test2.df <- us_subset2[-train.idx,]
train2.df <- subset(train2.df, select = -c(ST_CASE))
test2.df <- subset(test2.df, select = -c(ST_CASE))

# (1). Logistic regression

lr_mle <- glm(severe_bin ~ .,
              data = train2.df,
              family = binomial(link = "logit"))

lr_mle_coefs <- coef(lr_mle)
lr_mle_coefs


# (2). Lasso & Ridge regression

x.train <- model.matrix(severe_bin ~ .,
                        data = train2.df)[,-1]

x.test <- model.matrix(severe_bin ~ .,
                       data = test2.df)[,-1]

y.train <- as.numeric(as.character(train2.df$severe_bin))
y.test <- as.numeric(as.character(test2.df$severe_bin))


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

cor(test.df.preds$mle_pred, test.df.preds$lasso_pred)
cor(test.df.preds$mle_pred, test.df.preds$ridge_pred)
cor(test.df.preds$ridge_pred, test.df.preds$lasso_pred)

################################
# Model Comparison ------------#
################################

# (1). ROC curves

mle_roc <- roc(response = test.df$severe_bin,
               predictor = test.df.preds$mle_pred,
               levels = c("0","1"))

lasso_roc <- roc(response = test2.df$severe_bin,
                 predictor = test2.df.preds$lasso_pred,
                 levels = c("0","1"))

ridge_roc <- roc(response = test2.df$severe_bin,
                 predictor = test2.df.preds$ridge_pred,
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

auc(mle_roc)
auc(lasso_roc)
auc(ridge_roc)
auc(rocCurve)

