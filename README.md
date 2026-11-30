# US Motor Vehicle Traffic Accident (usMVTA) Analysis

The work was developed as a final project for Drake University, academic year 2026-2027.

---

## Project Overview
This project analyzes the US Motor Vehicle Traffic Accident (`usMVTA`) dataset from the `CASdatasets` R package to investigate factors associated with severe injuries in motor vehicle crashes.

The primary objective is to classify crashes according to whether they resulted in a fatal or serious injury and examine how crash characteristics relate to injury severity. Logistic regression, Lasso and Ridge regularization, and Random Forest models are used to evaluate predictive performance. Additionally, K-means clustering is used to identify groups of crash records based on selected numerical characteristics.

The analysis evaluated model performance using ROC curves and Area Under the Curve (AUC), examines variable importance, interprets selected logistic regression coefficients through odds ratios and confidence intervals, and explores cluster characteristics and injury proportions.

### Goals
The goal is to investigate factors associated with severe motor vehicle crash injuries and evaluate the effectiveness of several statistical and machine learning approaches in predicting injury severity.

The project has two primary objectives:

1. **Predictive Analysis**: Evaluate and compare logistic regression, Lasso, Ridge, and Random Forest models in classifying crash records according to injury severity.
2. **Exploratory Analysis**: Identify patterns and characteristics among crash records through K-means clustering and examine differences in severe-injury proportions across clusters.

The response variable, `severe_bin`, is treated as a binary classification outcome, detailed further below.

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

### Variables
There are 49 original variables in the dataset. This project explores 17 of them and the response variable.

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
| HARM_EV | factor | Describes the first injury or damage producting event of the crash. MVT is for motor vehicles in transport. Non-collision includes rollover, fire or explosion, gas inhalation, and more. A character string. |
| HOUR | integer | Discrete number denoting the hour of the accident. Ranges from (0, 23). |
| WEATHER | factor | Weather at the time of the accident. |
| NUM_VEH | factor | The number of vehicles involved. |
| RACE | factor | The race of the individual. A character string that includes 'Unknown'. |
| PREV | factor | Summary of the driving record variables, such as previous accidents or DWIs. An integer, '1' if yes, '0' if no. |

### Methods
The project compares several classification approaches:

- Logistic Regression (MLE): A baseline model was used to estimate the relationship betewen predictors and the binary injury-severity outcome. 
- Lasso Regression: Logistic regression with L1 regularization, using cross-validation.
- Ridge Regression: Logistic regression with L2 regularization, using cross-validation.
- Random Forest: Classification model evaluated using out-of-bag error, cross-validation, and test-set ROC/AUC performance.

The predictive modeling workflow uses a reproducible 70% training and 30% testing split with seed 13.

Model comparisons include ROC curves, AUC values, and predicted probability comparisons. Logistic regression coefficients are also interpreted through exponentiated coefficients and confidence intervals to assess odds ratios.

#### Unsupervised Clustering
K-means clustering is used to explore the patterns in the crash records using the following numerical variables:

- AGE
- NUMOCCS
- MOD_YEAR
- HOUR
- NUM_VEH

These variables are standardized prior to clustering, and then an elbow plot is used to assess the within-cluster sum of squares across candidate cluster counts, and six clusters are selected for the analysis.

The resulting clusters are examined using descriptive summaries, median values of selected variables, and severe-injury proportions.

#### Visualization
The project includes visualizations of:

- Random Forest variable importance
- Injury severity distributions across selected categorical variables
- Severe-injury proportions across age groups and hours of the day
- Severe-injury proportions across K-means clusters
- ROC curve comparisons across the predictive models
- K-means cluster characteristics

### Repository Structure
The repository is organized as follows.

```
├── Graphics
├── R Code
│   ├── CASDataset_Set_Up.R         # Downloading and loading the required package
│   ├── usMVTA_analysis.R           # Analysis of predictive models
│   ├── usMVTA_cleaning.R           # Cleaning and sampling the dataset
│   ├── usMVTA_clustering.R         # K-Means clustering
│   └── usMVTA_graphics.R           # Graphing for visuals
├── .gitignore
├── README.md
```

### Installation and Requirements
This project is conducted in R and is intended to be run in RStudio.

Required packages include:
- CASdatasets
- zoo
- xts
- tidyverse
- pROC
- randomForest
- tidymodels
- glmnet
- forcats
- rpart
- rpart.plot
- reshape2
- RColorBrewer

The project also uses the `scales` package through its namespace for graphical formatting.

The setup script installs the dataset package and initial supporting packages. Each file may have additional packages used specifically for that file, all of which listed above.

Additional packages may be installed from CRAN as necessary, such as `xts` in the case of loading `CASdatasets` if the version of R requires it.

### Reproducing the Analysis
The scripts in this repository are designed to run within a shared R workspace. Each script builds on objects and data created in previous scripts. Therefore, the scripts must be executed sequentially within the same R session rather than independently.

Run the scripts in the following order:

1. CASDataset_Set_Up.R - installs and loads required packages and the dataset.
2. usMVTA_cleaning.R - samples, cleans, and prepares the dataset.
3. usMVTA_analysis.R - performs predictive modeling and model evaluation.
4. usMVTA_clustering.R - performs K-means clustering and analysis.
5. usMVTA_graphics.R - generates visualizations from modeling and clustering results.

If the R session is restarted, the scripts must be rerun in order to recreate the objects required for subsequent analyses.

### Results and Limitations
insert methods here