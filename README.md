# US Motor Vehicle Traffic Accident (usMVTA) Analysis

**Author:** Mikayla Froemming  
**Course:** STAT 172  
**Semester:** Fall 2026

This work was developed as a final project for Drake University, academic year 2026-2027.

---

# Project Overview

This project analyzes the US Motor Vehicle Traffic Accident (`usMVTA`) dataset from the `CASdatasets` R package to investigate factors associated with severe injuries in motor vehicle crashes. Using a sample of 50,000 observations (49,001 after cleaning), the project develops and compares several classification models to predict whether an observation resulted in a fatal or serious injury.

The goal is to provide the agency with evidence that can help it understand injury severity patterns, identify populations and circumstances warranting further investigation, and evaluate how statistical models could support traffic safety planning.

## Intended Client

The intended client for this project is a state or regional traffic safety planning agency responsible for analyzing motor vehicle crashes.

The agency is interested in understanding which crash and individual characteristics are associated with severe injuries. It also wants to evaluate whether crash-record information can help distinguish severe crashes from less severe ones, as well as identify groups of crashes with different characteristics.

The goal of this analysis is to provide evidence that can help the agency better understand injury severity patterns, evaluate areas for further investigation, and support informed traffic safety planning.

## Research Question

How can a traffic safety agency use individual and crash-record characteristics to identify patterns associated with severe injuries, evaluate the ability to classify injury severity, and determine which areas may warrant additional traffic safety attention?

## Motivation

Understanding the characteristics associated with severe motor vehicle injuries can help identify patterns in crash data and improve the interpretation of factors associated with injury severity. Comparing statistical and machine learning approaches also provides insight into tradeoffs between predictive performance and model interpretability.

## Summary of Findings

The analysis identified several characteristics associated with severe injury outcomes and demonstrated how predictive modeling and clustering can provide complementary information for traffic safety planning.

**Predictive Model Performance**

The Random Forest model achieved the highest test-set AUC of 0.8484, compared with 0.841 for Lasso, 0.841 for logistic regression, and 0.840 for Ridge. Its overall accuracy was 78.9%, with 75.0% sensitivity and 79.8% specificity. Although Random Forest performed best among the four models, the relatively small AUC differences suggest that the more complex model provided only a modest improvement over the logistic regression-based approaches.

**Characteristics Associated with Severe Injury**

The descriptive logistic regression model identified several notable associations after accounting for the other variables included in the model:

- **Alcohol involvement:** Observations recorded as having alcohol involvement had approximately 2.63 times the odds of a severe injury outcome compared with observations without recorded alcohol involvement (95% CI: 2.36–2.93).
- **Drug involvement:** Observations recorded as having drug involvement had approximately 3.36 times the odds of a severe injury outcome compared with observations without recorded drug involvement (95% CI: 2.78–4.07).
- **Motorcycles:** Motorcycle observations had approximately 19.10 times the odds of a severe injury outcome compared with the reference vehicle category, (2,3)-door hatchbacks (95% CI: 14.58–25.21).
- **Age:** Each additional year of age was associated with approximately 2.2% higher odds of a severe injury outcome (95% CI for the odds ratio: 1.020–1.023).

These associations identify areas that may warrant additional investigation, particularly impaired-driving prevention, motorcycle safety, and injury patterns across age groups. They represent associations in the available records and should not be interpreted as evidence of causation.

**Distinct Groups Identified Through Clustering**

The K-Means analysis identified six groups based on age, number of occupants, vehicle model year, hour of the day, and number of vehicles. Severe injury status was not used to create the clusters, allowing injury proportions to be examined after the groups were formed.

Several groups stood out:

- **Older individuals (Cluster 1):** Median age of 61, with a severe injury proportion of 25.55%.
- **Young adults (Cluster 3):** Median age of 23, with most observations occurring in the late afternoon and a severe injury proportion of 18.40%.
- **Early-morning observations (Cluster 4):** Median age of 28, with a severe injury proportion of 25.95% — the highest among the six clusters. This group also had relatively high recorded alcohol and speed involvement.
- **Individuals associated with newer vehicles (Cluster 5):** Median age of 28 and median vehicle model year of 2009, with a severe injury proportion of 10.22%.
- **Bus-related observations (Cluster 6):** Approximately 98.2% of this group involved buses, with a severe injury proportion of 1.79%. However, this cluster contained only 112 observations and should be interpreted cautiously.

Cluster 2 also contained only 27 observations and had an unusually high median recorded number of vehicles (80), making it less suitable for drawing broader conclusions.

**Overall Interpretation**

Together, the results suggest that traffic safety planning can benefit from combining predictive modeling with interpretable statistical analysis and exploratory clustering. Random Forest provided the strongest classification performance, logistic regression identified characteristics associated with severe injury outcomes, and clustering revealed distinct groups with different injury proportions. These findings give the agency several areas to investigate further rather than a single measure or model on which to base safety decisions.

## Presentation

[[View the Final Traffic Safety Analysis Presentation (PDF)](docs/traffic_safety_analysis_presentation.pdf)

# Data

## Data Sources

The data used in this project come from the `usMVTA` dataset included in the R package `CASdatasets`.

- Dataset: usMVTA
- Package: CASdatasets
- Format: R data frame
- Source: CASdatasets R package repository

The dataset is obtained programmatically through R rather than downloaded manually as a separate file. The project setup script installs the necessary dataset package and loads the `usMVTA` dataset.
- Note: code may need to be changed depending on version of R being used.

## Data Preparation

Data preparation and cleaning were performed programmatically in `usMVTA_cleaning.R`.

The initial dataset was randomly sampled to obtain 50,000 observations using a reproducible seed of 13. The outcome variable, `severe_bin`, was created to distinguish fatal and serious injuries from minor, possible, or no injuries. The sample was reduced to 49,001 after removal of missing `severe_bin` values.

- Severe injury (1): Fatal Injury or Serious Injury
- Non-severe injury (0): Minor Injury, Possible Injury, or No Injury

Variables that are identifiers, redundant with the response, randomly assigned, confidential, or otherwise unsuitable for the initial analysis were removed. Variables with substantial missingness were also excluded. Remaining missing numerical values were imputed using medians, whereas missing categorical values were assigned an "Unknown" category where applicable.

Additional preparation included consolidating vehicle body type categories and converting selected variables to appropriate factor representations.

All data preparation was completed through R code, allowing the process to be reproduced without manual data manipulation.

---

## Variables

There are 49 original variables in the dataset. This project uses 17 predictors in the analysis, and `ST_CASE` is kept as an identifier that is not used in the predictive analysis.

Response Variable

| Variable | Type | Description |
|----------|------|-------------|
| severe_bin | Binary Response | Indicates whether a crash resulted in a fatal or serious injury (1) or a minor, possible, or no injury (0). |

Main Variables

| Variable | Type | Description |
|----------|------|-------------|
| ST_CASE | numeric | Unique case number assigned to each crash. This was not used in prediction. |
| AGE | integer | Age in years; individuals aged 97 or older are coded as 97. (0,97) |
| GENDER | factor | A character string either 'Female', 'Male', or 'Unknown'. |
| YEAR | integer | Records the year in which the crash occurred. |
| PER_TYP | factor | Role of the individual, a character string such as 'Passenger' or 'Driver'. |
| DRINKING | factor | Whether the individual was reported as having been drinking. A character string 'Yes', 'No', or 'Unknown'. |
| DRUGS | factor | Whether the individual was under the influence of drugs. A character string either 'Yes', 'No', or 'Unknown'. |
| NUMOCCS | integer | Discrete number of occupants in the vehicle, ranging from (1, 80). |
| MOD_YEAR | integer | Discrete number of the vehicle's model year, ranging from (1900, 2021). |
| HIT_RUN | factor | An indicator of a hit-and-run. A character string 'Yes', 'No', or 'Unknown'. |
| BODY_TYP | factor | Classification of the vehicle based on its configuration, shape, size, and doors. A string. |
| SPEEDREL | factor | Whether the driver's speed was related to the crash. A character string 'Yes', 'No', or 'Unknown'. |
| HARM_EV | factor | Describes the first injury or damage producing event of the crash. MVT is for motor vehicles in transport. Non-collision includes rollover, fire or explosion, gas inhalation, and more. A character string. |
| HOUR | integer | Discrete number denoting the hour of the accident. Ranges from (0, 23). |
| WEATHER | factor | Weather at the time of the accident. |
| NUM_VEH | integer | The number of vehicles involved. |
| RACE | factor | The race of the individual. A character string that includes 'Unknown'. |
| PREV | factor | Summary of the driving record variables, such as previous accidents or DWIs. '1' if yes, '0' if no. |

---

# Repository Structure

The repository is organized as follows.

```text
├── docs/                           # Contains the official presentation given.
│   └── traffic_safety_analysis_presentation.pdf
├── Graphics                        # Contains the visualizations generated from the analysis.
│   ├── clustering_boxplot.png
│   ├── clustering_elbow_plot.png
│   ├── clustering_severity_plot.png
│   ├── random_forest_ageversushour.png
│   ├── random_forest_categorical_heatmap.png
│   ├── random_forest_importancevariables.png
│   ├── rocCurve_comparison_graph.png
│   ├── severe_injury_harmfulevent_plots.png
│   └── severe_injury_impaired_plot.png
├── R Code                          # Contains the scripts for data setup, cleaning, modeling, clustering, and visualization.
│   ├── CASDataset_Set_Up.R         # Downloading and loading the required package.
│   ├── usMVTA_analysis.R           # Analysis of predictive models.
│   ├── usMVTA_cleaning.R           # Cleaning and sampling the dataset.
│   ├── usMVTA_clustering.R         # K-Means clustering.
│   └── usMVTA_graphics.R           # Graphing for visuals.
├── .gitignore
└── README.md
```

## Key Files

### R Code/

Contains the R scripts used to load, prepare, analyze, and visualize the dataset.

- CASDataset_Set_Up.R: Installs and loads the required dataset package and supporting packages, and loads the usMVTA dataset.
- usMVTA_cleaning.R: Randomly samples the initial 50,000 observations, creates the binary response variable, handles missing data, removes unsuitable variables, and prepares the cleaned analysis dataset.
- usMVTA_analysis.R: Performs logistic regression, Lasso, Ridge, and Random Forest modeling. Includes model tuning, evaluation, coefficient interpretation, and ROC/AUC comparisons.
- usMVTA_clustering.R: Performs K-Means clustering using selected standardized numerical variables and examines the characteristics of the resulting clusters.
- usMVTA_graphics.R: Generates visualizations of model performance, variable importance, injury severity patterns, and cluster characteristics.

### Graphics/

Contains the visual outputs generated by the analysis scripts, including model comparisons, variable importance plots, injury severity visualizations, and clustering graphs.

- clustering_boxplot.png: Clustering boxplots compare the distributions of the five numerical variables used in the K-Means analysis, which helps identify the characteristics that distinguish each cluster.
- clustering_elbow_plot.png: Compares the total within-cluster sum of squares across a different number of clusters. The plot shows the curve beginning to flatten after six clusters.
- clustering_severity_plot.png: Compares the percentage of observations resulting in severe injuries across the six clusters. This helps identify groups that may warrant additional investigation.
- random_forest_ageversushour.png: Examines how age and the hour of the day relate to the Random Forest analysis. Provides an additional way to explore patterns involving when observations occur and the ages of the individuals involved. Helps provide context for the agency, and should be viewed as an exploration of patterns in the data rather than direct evidence.
- random_forest_categorical_heatmap.png: Displays severe injury proportions across the categorical variables, such as alcohol/drug involvement, hit-and-run, person type, weather conditions, and more. This helps show what categories are associated with higher severe injury proportions.
- random_forest_importancevariables.png: Ranks the predictors according to their contribution to the model's predictive performance. Uses Mean Decrease in Accuracy to evaluate how much the model's accuracy decreases when a variable is permuted. Helps identify which variables contribute the most to distinguishing between severe and non-severe injury.
- rocCurve_comparison_graph.png: Each curve compares sensitivity against the false positive rate across different classification thresholds. Helps visualize the differences between each model.
- severe_injury_harmfulevent_plots.png: Compares severe injury proportions across different harmful events for selected vehicle types. Helps identify combinations of vehicle types and the harmful event to see where vehicle-specific safety efforts may be valuable.
- severe_injury_impaired_plot.png: Compares severe injury proportions across alcohol and drug involvement. Can help identify potential opportunities for prevention and education.

---

# Software Requirements

## Software

- Programming Language: R
- Development Environment: RStudio 2026.09.0+174 / Visual Studio Code
- R Version: 4.6.1

## Installation and Requirements

This project uses the following R packages:

```r
library(CASdatasets)
library(zoo)
library(xts)
library(tidyverse)
library(pROC)
library(randomForest)
library(tidymodels)
library(glmnet)
library(forcats)
library(rpart)
library(rpart.plot)
library(reshape2)
library(scales)
library(RColorBrewer)
```

The packages listed above are used throughout the project scripts. The setup script installs the dataset package and initial dependencies, while additional packages can be installed as needed.

Additional packages may be installed from CRAN as necessary, such as `xts` in the case of loading `CASdatasets` if the version of R requires it.

This is the code for installing direct packages, however different versions of R can require different loading techniques.

```r
install.packages(c(
  "zoo",
  "xts",
  "tidyverse",
  "pROC",
  "randomForest",
  "tidymodels",
  "glmnet",
  "forcats",
  "rpart",
  "rpart.plot",
  "reshape2",
  "scales",
  "RColorBrewer"
))
```

---

# Reproducing the Analysis

The scripts in this repository are designed to run within a shared R workspace. Each script builds on objects and data created in previous scripts. Therefore, the scripts must be executed sequentially within the same R session rather than independently.

Run the scripts in the following order:

1. CASDataset_Set_Up.R - installs and loads required packages and the dataset.
2. usMVTA_cleaning.R - samples, cleans, and prepares the dataset.
3. usMVTA_analysis.R - performs predictive modeling and model evaluation.
4. usMVTA_clustering.R - performs K-Means clustering and analysis.
5. usMVTA_graphics.R - generates visualizations from modeling and clustering results.

If the R session is restarted, the scripts must be rerun in order to recreate the objects required for subsequent analyses.

Expected Runtime: Can take between 30 minutes to an hour.

## Methods

The project compares several classification approaches.

### Logistic Regression (MLE):

The logistic regression model estimates the probability of severe injury using a logit link. This allows for an interpretable baseline and as a framework for coefficient and odds-ratio interpretation.

Model coefficients are exponentiated to obtain odds ratios, allowing effects of selected predictors to be interpreted in terms of changes in the odds of a severe injury. Confidence intervals are also examined to assess the uncertainty associated with estimated coefficients.

Model development additionally considers incremental variable selection using Bayesian Information Criterion (BIC).

#### Strengths:
- Interpretable coefficients and odds ratios.
- Provides a statistical framework for evaluating associations between predictors and injury severity.
- Computationally efficient and useful as a baseline model.

#### Limitations:
- Assumes linear relationship between predictors and log-odds of the outcome.
- May not capture nonlinear relationships.
- Can be affected by multicollinearity among predictors.
- Can be affected by overfitting if too many variables are added back into the model.

### Lasso Regression

Lasso regression applies an L1 penalty to logistic regression coefficients. Penalty shrinks coefficient estimates towards zero and can reduce some coefficients to exactly zero to perform variable selection.

The regularization parameter was selected using cross-validation.

#### Strengths:
- Performs variable selection by shrinking coefficients to zero.
- Can reduce model complexity.

#### Limitations:
- Coefficient estimates are affected by the regularization penalty.
- Variable selection can be unstable when predictors are highly correlated.
- Regularization can shrink coefficients and may make interpretation less straightforward.

### Ridge Regression:

Ridge regression applies an L2 penalty to logistic regression coefficients. Generally retains all predictors while shrinking coefficient estimates toward zero. This helps reduce the influence of multicollinearity and improve model stability.

The regularization parameter is also selected using cross-validation.

#### Strengths:
- Reduces coefficient magnitudes, resulting in potential improved model stability.
- Helps address multicollinearity concerns.
- Retains all predictors in the model.

#### Limitations:
- Does not generally perform variable selection by elimination.
- Coefficients are shrunk, so direct interpretation is different from unpenalized logistic regression.

### Random Forest:

Random Forest is an ensemble classification method using predictions from multiple decision trees. The final classification was determined through aggregated predictions across the trees.

This project evaluates Random Forest using out-of-bag error and cross-validation. The number of predictors considered at each split (mtry) is tuned using five-fold cross-validation and ROC AUC. The final model is also evaluated using test-set predictions and ROC/AUC performance. Variable importance is examined using Mean Decrease in Accuracy to identify predictors that contribute to the model's predictive performance, and subsequently used in the MLE logistic regression model.

#### Strengths:
- Captures nonlinear relationships and patterns.
- Provides variable importance measure.
- Combines multiple trees to improve predictive stability.

#### Limitations:
- Less interpretable than logistic regression.
- Computationally more intensive.
- Variable importance does not establish causation or indicate the direction of an association.

### Model Evaluation

The predictive modeling workflow used a reproducible 70% training and 30% testing split with seed 13. The training data was used for model fitting and tuning, while the test data was used to evaluate performance.

The models were compared using Receiver Operating Characteristic (ROC) curves and Area Under the Curve (AUC). AUC measures the ability of a model to discriminate between severe and non-severe injury outcomes across classification thresholds.

The project compared the predictive performance of the unpenalized logistic regression, Lasso, Ridge, and Random Forest models. Predicted probabilities are examined across models, and their correlation was evaluated to explore similarities in model predictions.

### Unsupervised Clustering

K-Means clustering was used to explore the patterns in the crash records using the following numerical variables:

- AGE
- NUMOCCS
- MOD_YEAR
- HOUR
- NUM_VEH

These variables were standardized prior to clustering to ensure that differences in measurement scales did not disproportionately influence the distance calculations.

An elbow plot was used to examine the within-cluster sum of squares across candidate cluster counts. Six clusters were selected for further analysis.

The resulting clusters were examined using descriptive summaries, median values of selected variables, and severe-injury proportions.

---

# Results

## Key Findings

### Predictive Model Performance

The four predictive models demonstrated relatively similar discrimination performance, as measured by test-set ROC AUC.

| Model | Test-set AUC |
|-------|--------------|
| Logistic Regression (MLE) | 0.841 |
| Lasso | 0.841 |
| Ridge | 0.840 |
| Random Forest | 0.8484 |

Random Forest achieved the highest AUC of 0.8484, followed closely by Lasso (0.841), logistic regression (0.841), and Ridge (0.840).

Although Random Forest achieved the highest AUC, the differences are relatively small. This suggests that the more flexible approach provided a small improvement in discrimination compared with the logistic regression-based model.

### Classification Performance

In addition to comparing AUC, each model was evaluated using accuracy, sensitivity, and specificity. These measures help explain how well each model identifies observations based on their actual injury severity.

- Accuracy measures the percentage of all observations correctly classified.
- Sensitivity measures the percentage of observations that actually resulted in severe injuries that the model correctly identified.
- Specificity measures the percentage of observations that did not result in severe injuries that the model correctly identified.

| Model | Accuracy | Sensitivity | Specificity |
|-------|----------|-------------|-------------|
| Logistic Regression (MLE) | 74.3% | 77.2% | 75.5% |
| Lasso | 74.1% | 77.4% | 75.2% |
| Ridge | 74.7% | 76.4% | 76.2% |
| Random Forest | 78.9% | 75.0% | 79.8% |

Random Forest achieved the highest overall specificity and accuracy. The confusion matrix showed it correctly identified 2,154 of 2,871 observations that resulted in severe injuries. It also correctly identified 9,439 of 11,830 observations that did not result in a severe injury.

However, it did incorrectly classify 2,391 non-severe observations as severe, and missed 717 severe-injury observations. This means it identified approximately 75 out of every 100 severe-injury observations.

The other three models performed similarly, varying minutely in sensitivity and specificity.

### Descriptive Model Findings

The final descriptive model (m9) was selected after comparing nine logistic regression models using the Bayesian Information Criterion (BIC). Its BIC of 36,695.93 was the lowest of the nine models, indicating the strongest balance between model fit and complexity among the models evaluated.

For the agency, this model helps identify characteristics of individuals and vehicles that are associated with severe injuries or fatalities. The findings can help prioritize areas for further investigation and inform traffic safety planning. The percentages below describe changes in odds, not changes in the probability of an injury occurring. Each comparison accounts for the other variables included in the model.

1. Alcohol and drug involvement are important areas for traffic safety attention.
- Individuals recorded as having alcohol involvement had approximately 135% to 193% higher odds of a severe injury outcome than individuals recorded without alcohol involvement.
- Individuals recorded as having drug involvement had approximately 178% to 307% higher odds than individuals recorded without drug involvement.

These findings support continued attention to impaired-driving prevention, public awareness, and enforcement initiatives. Alcohol and drug involvement stand out as characteristics associated with higher odds of severe injury in the records analyzed.

2. Motorcycle-related records stand out as a major area of concern.
- Motorcycle observations had approximately 1,358% to 2,421% higher odds of a severe injury outcome than observations in the reference vehicle category ((2,3)-door hatchback).
- Two-door sedan observations had approximately 6% to 49% higher odds than the reference vehicle category ((2,3)-door hatchback).

The particularly strong motorcycle association suggests that motorcycle safety deserves specific attention in future planning. The agency could investigate motorcycle-related injury patterns and consider whether additional rider education, protective equipment awareness, or targeted safety initiatives are warranted. These results identify an area for investigation; they do not establish which intervention would be most effective.

3. Age is associated with differences in injury severity.
- Each additional year of age was associated with approximately 2.0% to 2.3% higher odds of a severe injury outcome, holding the other model variables constant.

Although the increase associated with one additional year is relatively small, the relationship accumulates across larger age differences. Age may therefore be useful when examining which populations experience more severe injury outcomes and when considering how safety education and prevention efforts should be targeted.

4. Certain harmful-event and vehicle categories have lower estimated odds.

Compared with their respective reference categories:

- Collisions with motor vehicles were associated with approximately 70% to 74% lower odds of a severe injury outcome, and collisions with an object that was not fixed were associated with approximately 86% to 90% lower odds compared to collisions with fixed objects.
- Light trucks were associated with 42% to 61% lower odds compared to 2-3 door hatchbacks.
- Medium/heavy trucks were associated with approximately 81% to 90% lower odds compared to 2-3 door hatchbacks.
- Buses and other automobiles also had lower estimated odds of severe injury outcome compared to 2-3 door hatchbacks.

These comparisons show that injury severity varies across the type of harmful event and vehicles represented in the data. This can be used to examine how injury patterns differ across vehicle and collision categories. However, lower estimated odds should not be interpreted as proof that a certain vehicle or collision is inherently safer.

5. Time and vehicle model year show smaller but significant results.
- Each additional hour was associated with approximately 1.3% to 2.2% lower odds of a severe injury outcome.
- Each additional model year was associated with approximately 3.2% to 3.9% lower odds.

This suggests that the timing of an observation and the age of the vehicle may provide additional information when examining injury severity. The agency could explore whether particular time periods or older vehicle groups warrant closer investigation. These associations should be considered alongside other factors rather than used as stand-alone indicators of risk.

6. Certain demographic categories require careful interpretation.
- Black observations had approximately 1.05 to 1.46 times the odds of a severe injury outcome than the reference category (Asian).
- Hispanic observations had approximately 1.12 to 1.56 times the odds of a severe injury compared to the reference category (Asian).
- White observations had between 1.33 to 1.81 times the odds of a severe injury compared to the reference category (Asian).

Although these associations were statistically significant, they should not be interpreted as evidence that race causes differences in injury severity. The agency should consider differences in exposure, data quality, roadway conditions, and other broader factors before drawing conclusions. Race should not be used as a stand-alone basis for targeting or allocating traffic safety resources.

### Exploratory Clustering Findings

K-Means clustering was used to identify groups of motor vehicle crash observations with similar characteristics. Five numerical variables were included: age, number of occupants, vehicle model year, hour of the day, and number of vehicles. These were all standardized prior to clustering so the differences in measurement scales would not disproportionately influence the results.

The elbow method was used to compare solutions containing between 2 and 15 clusters. Six clusters were selected because the elbow plot suggested diminishing improvements beyond this point.

After identifying the six groups, their characteristics and severe injury proportions were compared. Severe injury status was not used to create the clusters, allowing for more flexibility in examining whether groups formed from other characteristics changed their injury outcomes.

#### Cluster Characteristics and Injury Outcomes

| Cluster | Defining characteristics | Severe injury proportion |
|---------|--------------------------|--------------------------|
| 1 | Older individuals; median age of 61 | 25.55% |
| 2 | Median age 43; very small group of 27 observations; median NUM_VEH of 80 | 7.41% |
| 3 | Median age 23; late-afternoon observations | 18.40% |
| 4 | Median age 28; early-morning observations | 25.95% |
| 5 | Median age 28; newer vehicles (median model year 2009) | 10.22% |
| 6 | Bus-related observations (small sample of 112) | 1.79% |

#### Key Findings and Implications for the Agency

- Older individuals (Cluster 1): This group had a severe injury proportion of 25.55%, the second highest among the six clusters. The agency should consider investigating injury patterns among older individuals and whether additional safety education or prevention initiatives may be beneficial.
- Early-morning observations (Cluster 4): This group had the highest severe injury proportion at 25.95%. Its characteristics also included relatively high recorded alcohol and speed involvement. This suggests an opportunity to investigate early-morning traffic safety patterns and impaired-driving prevention.
- Younger individuals and late-afternoon observations (Cluster 3): This group contained the largest number of observations, with a severe injury proportion of 18.40%. The large representation of motor-vehicle collisions provides an additional area for examining collision patterns.
- Late-twenties individuals and newer vehicles (Cluster 5): This group had a severe injury proportion of 10.22%. The agency could investigate whether differences in vehicle model year, age, or other characteristics help explain this pattern.
- Bus-related observations (Cluster 6): Approximately 98.2% of this cluster involved buses, but it contained only 112 observations. Its 1.79% severe injury proportion should therefore be interpreted cautiously because of the small sample size.
- Small group with unusual vehicle counts (Cluster 2): This group contained only 27 observations and had a severe injury proportion of 7.41%. Its median recorded number of vehicles was 80, so its characteristics and results should be interpreted cautiously.

#### Overall Interpretation

The clustering analysis identified differences in the characteristics, particularly seen in Clusters 1 and 4, which had substantially higher severe injury proportions than Clusters 5 and 6. These findings suggest that age and time-related patterns may be useful areas for further investigation.

### Recommendation

Based on the findings, I recommend that the agency consider the following actions:

1. Use Random Forest as a supplementary injury-severity classification tool.
Random Forest achieved the strongest overall predictive performance, with a test-set AUC of 0.8484 and accuracy of 78.9%. It correctly identified approximately 75% of observations involving severe injuries. The model could help the agency examine patterns in existing records and identify observations that warrant closer review. However, it missed 717 severe-injury observations in the test dataset, so it should not be used as a stand-alone screening or decision-making tool.

2. Prioritize further investigation into impaired driving and motorcycle safety.
The descriptive logistic regression results showed substantially higher odds of severe injury associated with recorded alcohol involvement, drug involvement, and motorcycle observations. The agency should consider reviewing existing impaired-driving prevention efforts, motorcycle safety education, and relevant injury patterns. These findings identify areas for further investigation, not proof that any particular intervention will reduce injuries.

3. Use the clustering results to guide more focused traffic safety research.
The older-individual and early-morning groups had the highest severe injury proportions, at 25.55% and 25.95%, respectively. The agency could investigate whether roadway conditions, driving circumstances, vehicle characteristics, or other factors help explain these patterns. The young-adult group also represents a substantial portion of the observations and may warrant additional examination. The small bus-related and unusual vehicle-count clusters should be interpreted cautiously rather than used as the basis for broad policy decisions.

4. Validate the models before considering operational use.
Before incorporating the predictive model into agency workflows, its performance should be evaluated on independently collected data. Classification thresholds should also be selected using training or validation data rather than the final test dataset. This would provide a more reliable assessment of how the model may perform on new observations.

Together, these recommendations provide a starting point for using the analysis to support traffic safety research, identify areas for further investigation, and inform future prevention planning. The results should supplement—not replace—professional judgment and additional evaluation.

## Limitations

Several limitations should be considered when interpreting the results.

- Sampling: The analysis originally uses a randomly selected sample of 50,000 observations rather than the entire dataset. This could limit how well the findings represent the dataset as a whole.
- Missing Data: Missing outcome and predictor values are handled through imputation and categorical recoding. These procedures may introduce uncertainty or affect model estimates.
- Outcome Imputation: Missing binary outcome values are imputed using the median of the observed outcome. This assumes that the imputed values reasonably represent the missing observations.
- Class Imbalance: The distribution of severe and non-severe injury outcomes may influence model performance and the interpretation of classification results.
- Model Assumptions: Logistic regression assumes a linear relationship between continuous predictors and the log-odds of the outcome unless other specifications are included.
- Predictive Interpretation: Model coefficients, variable importance, and predictive performance do not establish causal relationships between crash characteristics and injury severity.
- Classification Threshold Selection: The optimal classification thresholds were selected using ROC curves calculated from the test dataset, following the steps demonstrated in class. The selected thresholds were then used to calculate accuracy, sensitivity, and specificity. Because the test dataset was also used to select the thresholds, these classification metrics may provide a somewhat optimistic estimate of performance on completely new observations.
- Clustering: K-Means clustering was performed using only five standardized numerical variables: age, number of occupants, vehicle model year, hour, and number of vehicles. Therefore, the resulting groups do not account for every characteristic that may influence injury severity. Severe injury status was not included in the clustering process and was examined afterward to compare outcomes across groups. The six-cluster solution was selected using the elbow method, but other cluster solutions may also be reasonable. Additionally, Clusters 2 and 6 contained only 27 and 112 observations, respectively, making their results less comparable to those of the larger clusters. Cluster 2 also had an unusually high median recorded number of vehicles. The severe injury proportions represent patterns in this sample and should not be interpreted as causal relationships or as estimates of future injury risk.

---
### References
Follett, L. (2026).
[Data Mining and General Linear Mining Notes]. Drake University.

Scherer, C. (2019, August 5). A ggplot2 tutorial for beautiful plotting in R.
https://www.cedricscherer.com/2019/08/05/a-ggplot2-tutorial-for-beautiful-plotting-in-r/

## Contact Information

**Name:** Mikayla Froemming  
**Email:** mikayla.froemming@drake.edu