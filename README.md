# US Motor Vehicle Traffic Accident (usMVTA) Analysis

The work was developed as a final project for Drake University, academic year 2026-2027.

---

## Project Overview
This project analyzes the US Motor Vehicle Traffic Accident (`usMVTA`) dataset from the `CASdatasets` R package to investigate factors associated with severe injuries in motor vehicle crashes.

The primary objective is to classify crashes according to whether they resulted in a fatal or serious injury and examine how crash characteristics relate to injury severity. Logistic regression, Lasso and Ridge regularization, and Random Forest models are used to evaluate predictive performance. Additionally, K-means clustering is used to identify groups of crash records based on selected numerical characteristics.

The analysis evaluated model performance using ROC curves and Area Under the Curve (AUC), examines variable importance, interprets selected logistic regression coefficients through odds ratios and confidence intervals, and explores cluster characteristics and injury proportions.

### Goals
The goal is to... with two main objectives:

1. Objective 1 here
2. Obejctive 2 here

The problem is treated as a binary classification task. EXPLAIN WHAT THE SUCCESSFUL OR FAILED VARIABLE MEANS HERE.

### Data Sources
The data used in this project come from the `usMVTA` dataset included in the R package `CASdatasets`

- Dataset: usMVTA
- Package: CASdatasets
- Format: R data frame
- Source: CASdatasets R package repository

The dataset is obtained programmatically through R rather than downloaded manually as a separate file. The project setup script installs the necessary dataset package and loads the `usMVTA` dataset.
- Warning: code may need to be changed depending on version of R being used.

## Data Preparation
Data preparation and cleaning are performed programatically in `usMVTA_cleaning.R`.

The initial dataset is randomly sampled to obtain 50,000 observations using a reproducible seed of 13. The outcome variable, `severe_bin`, is created to distinguish fatal and serious injuries from minor, possible, or no injuries.

- Severe injury (1): Fatal Injury or Serious Injury
- Non-severe injury (0): Minor Injury, Possible Injury, or No Injury

Records with missing outcome values are imputed using the median of the observed bianry outcome.

Variables that are identifiers, redundant with the response, randomly assigned, confidential, or otherwise unsuitable for the initial analysis are removed. Variables with substantial missingness are also excluded. Remaining missing numerical values are imputed using medians, whereas missing categorical values are assigned an "Unknown" category where applicable.

Additional preparation includes consolidating vehicle body type categories and converting selected variables to appropriate factor representations.

All data preparation is completed through R code, allowing the process to be reproduced without manual data manipulation.

### Methods
The project compares several classification approaches:

- Logistic Regression (MLE): A baseline model was used to estimate the relationship betewen predictors and the binary injury-severity outcome. 
- Lasso Regression: Logistic regression with L1 regularization, using cross-validation.
- Ridge Regression: Logistic regression with L2 regularization, using cross-validation.
- Random Forest: Classification model evaluated using out-of-bag error, cross-validation, and test-set ROC/AUC performance.

The predictive modeling workflow uses a reproducible 70% training and 30% testing split with seed 13.

Model comparisons include ROC curves, AUC values, and predicted probability comparisons. Logistic regression coefficients are also interpreted through exponentiated coefficients and confidence intervals to assess odds ratios.

#### Unsupervised Clustering
K-means clustering is used to

### Repository Structure
insert methods here

### Installation and Requirements
insert methods here

### Reproducing the Analysis
insert methods here

### Results and Limitations
insert methods here