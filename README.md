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
Random Forest achieved the highest test-set AUC (0.8439) followed closely by Lasso (0.8375), logistic regression (0.8371), and Ridge (0.8366). The relatively small differences in AUC indicate that the more complex Random Forest model provided a modest improvement in discrimination over logistic regression-based approaches.

The descriptive analysis identified higher odds of severe injury associated with alcohol involvement, drug involvement, and motorcycle observations. The clustering analysis also identified groups with notably different severe injury proportions, particularly the older-individual group (27.74%) and early-morning group (25.88%). Together, these findings give the agency several areas to investigate when evaluating traffic safety initiatives.

The K-means analysis identified six clusters with differing crash-record characteristics and severe-injury proportions. These clusters provide an additional exploratory perspective on patterns within the dataset.

# Data
## Data Sources
The data used in this project come from the `usMVTA` dataset included in the R package `CASdatasets`

- Dataset: usMVTA
- Package: CASdatasets
- Format: R data frame
- Source: CASdatasets R package repository

The dataset is obtained programmatically through R rather than downloaded manually as a separate file. The project setup script installs the necessary dataset package and loads the `usMVTA` dataset.
- Warning: code may need to be changed depending on version of R being used.

## Data Preparation
Data preparation and cleaning were performed programmatically in `usMVTA_cleaning.R`.

The initial dataset was randomly sampled to obtain 50,000 observations using a reproducible seed of 13. The outcome variable, `severe_bin`, was created to distinguish fatal and serious injuries from minor, possible, or no injuries. The sample was reduced to 49,001 after removal of missing `severe_bin` values.

- Severe injury (1): Fatal Injury or Serious Injury
- Non-severe injury (0): Minor Injury, Possible Injury, or No Injury

Records with missing outcome values were imputed using the median of the observed binary outcome.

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
| ST_CASE | numeric | Unique case number assigned to each crash. *not used in prediction. |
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
├── Graphics                        # Contains the visualizations generated from the analysis.
├── R Code                          # Contains the scripts for data setup, cleaning, modeling, clustering, and visualization.
│   ├── CASDataset_Set_Up.R         # Downloading and loading the required package.
│   ├── usMVTA_analysis.R           # Analysis of predictive models.
│   ├── usMVTA_cleaning.R           # Cleaning and sampling the dataset.
│   ├── usMVTA_clustering.R         # K-Means clustering.
│   └── usMVTA_graphics.R           # Graphing for visuals.
├── .gitignore
├── README.md
```

## Key Files
### R Code/
Contains the R scripts used to load, prepare, analyze, and visualize the dataset.

- CASDataset_Set_Up.R: Installs and loads the required dataset package and supporting packages, and loads the usMVTA dataset.
- usMVTA_cleaning.R: Randomly samples the initial 50,000 observations, creates the binary response variable, handles missing data, removes unsuitable variables, and prepares the cleaned analysis dataset.
- usMVTA_analysis.R: Performs logistic regression, Lasso, Ridge, and Random Forest modeling. Includes model tuning, evaluation, coefficient interpretation, and ROC/AUC comparisons.
- usMVTA_clustering.R: Performs K-means clustering using selected standardized numerical variables and examines the characteristics of the resulting clusters.
- usMVTA_graphics.R: Generates visualizations of model performance, variable importance, injury severity patterns, and cluster characteristics.

### Graphics/
Contains the visual outputs generated by the analysis scripts, including model comparisons, variable importance plots, injury severity visualizations, and clustering graphs.

- clustering_boxplot.png:
- clustering_elbow_plot.png:
- clustering_severity_plot.png
- random_forest_ageversushour.png:
- random_forest_categorical_heatmap.png:
- random_forest_importancevariables.png:
- rocCurve_comparison_graph.png:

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
4. usMVTA_clustering.R - performs K-means clustering and analysis.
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

The regularization parameter is also selected using cross validation.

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
K-means clustering was used to explore the patterns in the crash records using the following numerical variables:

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
| Logistic Regression (MLE) | 0.8371 |
| Lasso | 0.8375 |
| Ridge | 0.8366 |
| Random Forest | 0.8439 |

Random Forest achieved the highest AUC of 0.8439, followed by Lasso (0.8375), logistic regression (0.8371), and Ridge (0.8366).

Although Random Forest achieved the highest AUC, the differences are relatively small. This suggests that the more flexible approach provided a small improvement in discrimination compared with the logistic regression-based model.

### Classification Performance
In addition to comparing AUC, each model was evaluated using accuracy, sensitivity, and specificity. These measures help explain how well each model identifies crashes based on their actual injury severity.

- Accuracy measures the percentage of all crashes correctly classified.
- Sensitivity measures the percentage of crashes that actually resulted in severe injuries that the model correctly identified.
- Specificity measures the percentage of crashes that did not result in severe injuries that the model correctly identified.

| Model | Accuracy | Sensitivity | Specificity |
|-------|----------|-------------|-------------|
| Logistic Regression (MLE) | 76.2% | 75.9% | 76.2% |
| Lasso | 76.5% | 75.4% | 76.8% |
| Ridge | 76.1% | 76.1% | 76.1% |
| Random Forest | 77.7% | 76.1% | 78.1% |

Random Forest achieved the highest overall specificity and accuracy. The confusion matrix showed it correctly identified 2,200 of 2,890 crashes that resulted in severe injuries. It also correctly identified 9,454 of 12,110 crashes that did not result in a severe injury.

However, it did incorrectly classify 2,656 non-severe crashes as severe, and missed 690 severe-injury crashes. This means it identified approximately 76 out of every 100 severe-injury crashes.

The other three models performed similarly, varying minutely in sensitivity and specificity.

### Descriptive Model Findings
The final descriptive model (m9) was selected after comparing nine logistic regression models using the Bayesian Information Criterion (BIC). Its BIC of 36,961.84 was the lowest of the nine models, indicating the strongest balance between model fit and complexity among the models evaluated.

For the agency, this model helps identify characteristics of individuals and vehicles that are associated with severe injuries or fatalities. The findings can help prioritize areas for further investigation and inform traffic safety planning. The percentages below describe changes in odds, not changes in the probability of an injury occurring. Each comparison accounts for the other variables included in the model.

1. Alcohol and drug involvement are important areas for traffic safety attention.
- Individuals recorded as having alcohol involvement had approximately 135% to 192% higher odds of a severe injury outcome than individuals recorded without alcohol involvement.
- Individuals recorded as having drug involvement had approximately 178% to 306% higher odds than individuals recorded without drug involvement.

These findings support continued attention to impaired-driving prevention, public awareness, and enforcement initiatives. Alcohol and drug involvement stand out as characteristics associated with higher odds of severe injury in the records analyzed.

2. Motorcycle-related records stand out as a major area of concern.
- Motorycle observations had approximately 1,366% to 2,430% higher odds of a severe injury outcome than observations in the reference vehicle category ((2,3)-door hatchback).
- Two-door sedan observations had approximately 6% to 50% higher odds than the reference vehicle category ((2,3)-door hatchback).

The particularly strong motorcycle association suggests that motorcycle safety deserves specific attention in future planning. The agency could investigate motorcycle-related injury patterns and consider whether additional rider education, protective equipment awareness, or targeted safety initiatives are warranted. These results identify an area for investigation; they do not establish which intervention would be most effective.

3. Age is associated with differences in injury severity.
- Each additional year of age was associated with an increase between 1.021 to 1.024 higher odds of a severe injury outcome, holding the other model variables constant.

Although the increase associated with one additional year is relatively small, the relationship accumulates across larger age differences. Age may therefore be useful when examining which populations experience more severe injury outcomes and when considering how safety education and prevention efforts should be targeted.

4. Certain harmful-event and vehicle categories have lower estimated odds.
Compared with their respective reference categories:

- Collisions with motor vehicles were associated with approximately 70% to 75% lower odds of a severe injury outcome, and between 83% to 87%  lower if the collision was with an object that was not fixed in place compared to collisions with fixed object.
- Light trucks were associated with 42 to 60% lower odds compared to 2-3 door hatchbacks.
- Medium/heavy trucks were associated with approximately 81% to 90% lower odds compared to 2-3 door hatchbacks.
- Buses and other automobiles also had lower estimated odds of severe injury outcome compared to 2-3 door hatchbacks.

These comparisons show that injury severity varies across the type of harmful event and vehicles represented in the data. This can be used to examine how injury patterns differ across vehicle and collision categories. However, lower estimated odds should not be interpreted as proof that a certain vehicle or collision is inherently safer.

5. Time and vehicle model year show smaller but significant results.
- Each additional hour was associated with between 1.3% to 2.1% lower odds of a severe injury outcome.
- Each additional model year was associated with 3.2% to 3.9% lower odds.

This suggests that the timing of an observation and the age of the vehicle may provide additional information when examining injury severity. The agency could explore whether particular time periods or older vehicle groups warrant closer investigation. These associations should be considered alongside other factors rather than used as stand-alone indicators of risk.

6. Certain demographic categories require careful interpretation.
- Black observations had approximately 1.047 to 1.46 times the odds of a severe injury outcome than the reference category (Asian).
- Hispanic observations had 1.121 to 1.561 times the odds of a severe injury compared to the reference category (Asian).
- White observations had between 1.325 to 1.805 times the odds of a severe injury compared to the reference category (Asian).

Although these associations were statistically significant, they should not be interpreted as evidence that race causes differences in injury severity. The agency should consider differences in exposure, data quality, roadway conditions, and other broader factors before drawing conclusions. Race should not be used as a stand-alone basis for targeting or allocating traffic safety resources.

### Exploratory Clustering Findings
K-means clustering was used to identify groups of motor vehicle accident observations with similar characteristics. Five numerical variables were included: age, number of occupants, vehicle model year, hour of the day, and number of vehicles. These were all standardized prior to clustering so the differences in measurement scales would not disproportionately influence the results.

The elbow method was used to compare solutions containing between 2 and 15 clusters. Six clusters were selected because the elbow plot suggested diminishing improvements beyond this point.

After identifying the six groups, their characteristics and severe injury proportions were compared. Severe injury status was not used to create the clusters, allowing for more flexibility in examining whether groups formed from other characteristics changed their injury outcomes.

#### Cluster Characteristics and Injury Outcomes

| Cluster | Defining characteristics | Severe injury proportion |
|---------|--------------------------|--------------------------|
| 1 | Bus-related observations (small sample of 118) | 1.69% |
| 2 | Median age 24; older vehicles (median model year 1994) | 18.37% |
| 3 | Median age 23; late-afternoon observations | 13.88% |
| 4 | Median age 28; early-morning observations | 25.88% |
| 5 | Older individuals; median age of 61 | 27.74% |
| 6 | Middle-aged individuals; median age 45; newer vehicles | 10.33% |

#### Key Findings and Implications for the Agency

- Older individuals (Cluster 5): This group had the highest severe injury proportion at 27.74%. The agency should consider investigating injury patterns among older individuals and whether additional safety education or prevention initiatives may be beneficial.
- Early-morning observations (Cluster 4): This group had a severe injury proportion of 25.88%, the second highest among the six clusters. Its characteristics also included relatively high recorded alcohol and speed involvement. This suggests an opportunity to investigate early-morning traffic safety patterns and impaired-driving prevention.
- Younger individuals and late-afternoon observations (Cluster 3): Although this group contained the largest number of observations, its severe injury proportion was 13.88%. The large representation of motor-vehicle collisions provides an additional area for examining collision patterns.
- Middle-aged individuals and newer vehicles (Cluster 6): This group had the lowest severe injury proportion among the larger clusters, at 10.33%. It provides a useful comparison when examining how injury outcomes differ across groups.
- Bus-related observations (Cluster 1): Approximately 97.5% of this cluster involved buses, but it contained only 118 observations. Its 1.69% severe injury proportion should therefore be interpreted cautiously because of the small sample size.

#### Overall Interpretation
The clustering analysis identified meaningful differences in the characteristics, particularly seen in Clusters 4 and 5, which had substantially higher severe injury proportions than Clusters 3 and 6. These findings suggest that age and time-related patterns may be useful areas for further investigation.

The clustering results do complement the predictive and descriptive models. Logistic regression identifies characteristics associated with severe injury outcomes and the predictive models evaluate how accurately injury severity can be classified. Clustering provides another perspective by grouping different observations with similar characteristics together, which can help the agency better understand injury severity patterns and identify areas that require further investigation.

### Recommendation
I recommend that the agency use the Random Forest model as the strongest starting point among the four evaluated approaches for classifying injury severity in motor vehicle accident records. It achieved the highest test AUC (0.8439) and overall accuracy (77.7%), correctly identifying approximately 76% of observations involving severe injuries or fatalities.

However, the model missed 690 severe-injury observations in the test dataset. Therefore, it should be treated as a supplementary analytical tool rather than a stand-alone method for making traffic safety decisions.

I also recommend using the descriptive logistic regression model to examine the characteristics associated with severe injury outcomes. Its odds ratios and confidence intervals provide information that the Random Forest model cannot directly provide, helping the agency understand which characteristics have stronger associations with injury severity.

Finally, the six clusters can help the agency explore groups of observations with different characteristics and severe-injury proportions. These groups could guide additional investigation into patterns that may otherwise be overlooked.

Together, these approaches provide the agency with a way to classify injury severity, understand associated characteristics, and explore distinct patterns in accident records. Before operational use, the predictive model should be evaluated using independently collected data and thresholds selected without using the final test dataset.

## Limitations
Several limitations should be considered when interpreting the results.

- Sampling: The analysis originally uses a randomly selected sample of 50,000 observations rather than the entire dataset. This could limit how well the findings represent the dataset as a whole.
- Missing Data: Missing outcome and predictor values are handled through imputation and categorical recoding. These procedures may introduce uncertainty or affect model estimates.
- Outcome Imputation: Missing binary outcome values are imputed using the median of the observed outcome. This assumes that the imputed values reasonably represent the missing observations.
- Class Imbalance: The distribution of severe and non-severe injury outcomes may influence model performance and the interpretation of classification results.
- Model Assumptions: Logistic regression assumes a linear relationship between continuous predictors and the log-odds of the outcome unless other specifications are included.
- Predictive Interpretation: Model coefficients, variable importance, and predictive performance do not establish causal relationships between crash characteristics and injury severity.
- Classification Threshold Selection: The threshold for the four models were selected using ROC curves generated from the test dataset. Since the same test data was then used to evaluate accuracy, sensitivity, and specificity, these results may be somewhat skewed.
- Clustering: K-means clustering was performed using only five standardized numerical variables: age, number of occupants, vehicle model year, hour, and number of vehicles. Therefore, the resulting groups do not account for every characteristic that may influence injury severity. Severe injury status was not included in the clustering process and was examined afterward to compare outcomes across groups. The six-cluster solution was selected using the elbow method, but other cluster solutions may also be reasonable. Additionally, Cluster 1 contained only 118 observations, making its results less comparable to those of the larger clusters. The severe injury proportions represent patterns in this sample and should not be interpreted as causal relationships or as estimates of future injury risk.

---

## Contact Information
**Name:** Mikayla Froemming
**Email:** mikayla.froemming@drake.edu