# US Motor Vehicle Traffic Accident (usMVTA) Analysis

**Author:** Mikayla Froemming  
**Course:** STAT 172  
**Semester:** Fall 2026

This work was developed as a final project for Drake University, academic year 2026-2027.

---

# Project Overview
This project analyzes the US Motor Vehicle Traffic Accident (`usMVTA`) dataset from the `CASdatasets` R package to investigate factors associated with severe injuries in motor vehicle crashes. Using a sample of 50,000 observations, the project develops and compares several classification models to predict whether an observation resulted in a fatal or serious injury. Logistic regression, Lasso and Ridge regularization, and Random Forest models are used to evaluate predictive performance. Additionally, K-means clustering is used to identify groups of crash records based on selected numerical characteristics.

## Research Question
Which motor vehicle crash and individual characteristics are associated with severe injury outcomes, and how effectively can statistical and machine learning models distinguish between severe and non-severe injury outcomes?

Additionally, can K-means clustering identify meaningful groups of observations with different characteristics and severe-injury proportions?

## Motivation
Understanding the characteristics associated with severe motor vehicle injuries can help identify patterns in crash data and improve the interpretation of factors associated with injury severity. Comparing statistical and machine learning approaches also provides insight into tradeoffs between predictive performance and model interpretability.

## Summary of Findings
Random Forest achieved the highest test-set AUC (0.8439) followed closely by Lasso (0.8375), logistic regression (0.8371), and Ridge (0.8366). The relatively small differences in AUC indicate that the more complex Random Forest model provided a modest improvement in discrimination over logistic regression-based approaches.

The K-means analysis identified six clusters with differing crash-record characteristics and severe-injury proportions. These clusters provide an additional exploratory perspective on patterns within the dataset.

# Data
## Data Sources
The data used in this project come from the `usMVTA` dataset included in the R package `CASdatasets`

- Dataset: usMVTA
- Package: CASdatasets
- Format: R data frame
- Source: CASdatasets R package repository

The dataset is obtained programatically through R rather than downloaded manually as a separate file. The project setup script installs the necessary dataset package and loads the `usMVTA` dataset.
- Warning: code may need to be changed depending on version of R being used.

## Data Preparation
Data preparation and cleaning were performed programatically in `usMVTA_cleaning.R`.

The initial dataset was randomly sampled to obtain 50,000 observations using a reproducible seed of 13. The outcome variable, `severe_bin`, was created to distinguish fatal and serious injuries from minor, possible, or no injuries.

- Severe injury (1): Fatal Injury or Serious Injury
- Non-severe injury (0): Minor Injury, Possible Injury, or No Injury

Records with missing outcome values were imputed using the median of the observed binary outcome.

Variables that are identifiers, redundant with the response, randomly assigned, confidential, or otherwise unsuitable for the initial analysis were removed. Variables with substantial missingness were also excluded. Remaining missing numerical values were imputed using medians, whereas missing categorical values were assigned an "Unknown" category where applicable.

Additional preparation included consolidating vehicle body type categories and converting selected variables to appropriate factor representations.

All data preparation was completed through R code, allowing the process to be reproduced without manual data manipulation.

---

## Variables
There are 49 original variables in the dataset. This project uses 17 predictors in the analysis, and `ST_CASE` kept as an identifier that is not used in the predictive analysis.

Response Variable
| Variable | Type | Description |
|----------|------|-------------|
| severe_bin | Binary Response | Indicates whether a crash resulted in a fatal or serious injury (1) or a minor, possible, or no injury (0). |

Main Variables
| Variable | Type | Description |
|----------|------|-------------|
| ST_CASE | numeric | Unique case number assigned to each crash. *not used in prediction. |
| AGE | integer | Discrete age categories. People aged 97 or older are coded as 97. (0,97) |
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
| PREV | factor | Summary of the driving record variables, such as previous accidents or DWIs. An integer, '1' if yes, '0' if no. |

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
- usMVTA_cleaning.R: Randomly samples 50,000 observations, creates the binary response variable, handles missing data, removes unsuitable variables, and prepares the cleaned analysis dataset.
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
- Development Environment: RStudio / Visual Studio Code
- R Version: RStudio 2026.09.0+174 "Autumn Hawkbit" Release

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
library(RColorBrewer)
```

The project also uses the `scales` package through its namespace for graphical formatting.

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
  "RColorBrewer",
  "scales"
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

Runtime: Can take between 30 minutes to an hour.

## Methods
The project compares several classification approaches.

### Logistic Regression (MLE): 
The logistic regression model estimates the probability of severe injury using a logit link. This allows for an interpretable baseline and as a framework for coefficient and odds-ratio interpretation. 

Model coefficients are exponentiated to obtain odds ratios, allowing effects of selected predictors to be interpreted in terms of changes in the odds of a severe injury. Confidence intervals are also examined to assess the uncertainy associated with estimated coefficients.

Model development additionally considers incremental variable selection using Bayseian Information Criterion (BIC).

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
- This sample width is narrow (17 used variables), so regularization effects are negligable.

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
Random Forest is an ensemble classification method using predictions from multiple decision trees. The final classification was determiend through aggregated predictions across the trees.

This project evaluates Random Forest using out-of-bag error and cross-validation. The number of predictors considered at each split (mtry) is tuned using five-fold cross-validation and ROC AUC. The final model is also evaluated using test-set predictions and ROC/AUC performance. Variable importance is examined using Mean Decrease in Accuracy to identify predictors that contribute to the model's predictive performance, and consequentially used in the MLE logistic regression model.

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

### Exploratory Clustering Findings
The K-means analysis identified six clusters based on age, number of occupants, vehicle model year, hour of the accident, and number of vehicles involved.

The clusters were examined using descriptive summaries and severe-injury proportions to explore differences in crash-record characteristics and injury outcomes.

### Recommendation
Based on the model comparison, Random Forest provides the strongest overall discrimination performance among the four evaluated approaches. It achieved the highest test-set AUC (0.8439), accuracy (77.7%), and specificity (78.1%). It correctly identified 76.1% of crashes resulting in severe injuries or fatalities.

However, its improvement over the logistic regression-based models is relatively modest, and it still failed to identify 690 severe-injury crashes. Random Forest is a reasonable choice for predicting injury severity in this analysis, but its predictions should not be treated as a substitute for other traffic safety assessments.

The clustering results provide an additional exploratory tool for understanding differences among groups of crash records. These findings should be interpreted as descriptive patterns, rather than evidence of causal relationships.

## Limitations
Several limitations should be considered when interpreting the results.

- Sampling: The analysis uses a randomly selected sample of 50,000 observations rather than the entire dataset. This could limit how well the findings represent the dataset as a whole.
- Missing Data: Missing outcome and predictor values are handled through imputation and categorical recoding. These procedures may introduce uncertainty or affect model estimates.
- Outcome Imputation: Missing binary outcome values are imputed using the median of the observed outcome. This assumes that the imputed values reasonable represent the missing observations.
- Class Imbalance: The distribution of severe and non-severe injury outcomes may influence model performance and the interpretation of classification results.
- Model Assumptions: Logistic regression assumes a linear relationship between continuous predictors and the log-odds of the outcome unless other specifications are included.
- Predictive Interpretation: Model coefficients, variable importance, and predictive performance do not establish causal relationships between crash characteristics and injury severity.
- Classification Threshold Selection: The threshold for the four models were selected using ROC curves generated from the test dataset. Since the same test data was then used to evaluate accuracy, sensitivity, and specificity, these results may be somewhat skewed.
- Clustering: K-means is sensitive to variable selection, standardization, and the chosen number of clusters. The resulting groups represent exploratory patterns rather than objectively defined crash categories.

---

## Contact Information
**Name:** Mikayla Froemming
**Email:** mikayla.froemming@drake.edu