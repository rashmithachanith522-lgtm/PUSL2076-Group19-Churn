# Bank Customer Churn Analysis – PUSL2076 Group 19

## Project overview
This project looks at why customers leave a bank. Using data on 10,000 customers, we cleaned and explored the data in R, built classification models to predict which customers are likely to leave, and grouped customers into segments using k-means clustering. The results can help the bank find at-risk customers early and focus its retention efforts on them.

## Business problem
Customer churn is costly for banks because losing a customer means losing future income, and attracting new customers usually costs more than keeping existing ones. In this dataset, around 20% of customers have left the bank. This project aims to answer three questions: which customers are most likely to leave, what factors drive churn, and which customer groups the bank should focus on to reduce it.

## Stakeholders
- **Retention and marketing managers:** to identify at-risk customers and plan targeted retention campaigns
- **Customer relationship managers:** to contact high-value customers who are likely to leave
- **Senior management:** to understand the main causes of churn and make strategic decisions
- **Product managers:** to review product offerings, since customers with 3–4 products showed very high churn

## Dataset
- **Name:** Churn Modelling
- **Source:** https://www.kaggle.com/datasets/shrutimechlearn/churn-modelling
- **Size:** 10,000 customers, 14 variables
- **Target variable:** `Exited` (1 = customer left the bank)

## Repository structure
```
data/
  raw/                   Original dataset (not modified)
  clean/                 Cleaned dataset and dataset with engineered features
R/
  01_cleaning.R          Data understanding and cleaning
  02_eda.R               Exploratory data analysis and visualisation
  03_features.R          Feature engineering
  04_classification.R    Classification models, tuning and evaluation
  05_clustering.R        K-means clustering and customer segments
report/
  figures/               All charts used in the report
  model_comparison.csv   Comparison of classification models
```

## How to run
1. Open `PUSL2076-Group19-Churn.Rproj` in RStudio.
2. Install the required packages:
```r
install.packages(c("tidyverse", "janitor", "skimr", "corrplot",
                   "caret", "rpart", "rpart.plot", "randomForest",
                   "pROC", "cluster", "factoextra"))
```
3. Run the scripts in order: `01` → `02` → `03` → `04` → `05`.

## Techniques used
- **Classification:** Logistic Regression, Decision Tree and Random Forest, evaluated with accuracy, precision, recall, F1-score and ROC-AUC. The Random Forest was tuned using 5-fold cross-validation and down-sampling to handle class imbalance, and the logistic regression threshold was optimised using Youden's index.
- **Clustering:** K-means clustering with 3 clusters, chosen using the elbow and silhouette methods, to group customers into segments based on credit score, age, tenure, balance, number of products and salary.

## Key results
- **Best model:** Random Forest (tuned with cross-validation and down-sampling) achieved the highest AUC (0.860) and F1-score (0.603), and correctly identified 77% of churning customers (recall 0.766), compared with only 44% for the untuned model.
- **Main churn drivers:** Age and number of products were the strongest factors. Customers aged 40–60 and those with 3–4 products churned much more often, while customers with 2 products had the lowest churn (about 8%). Inactive members and customers in Germany (about 32% churn) were also at higher risk.
- **Highest-risk segment:** High-balance customers with only one product (Cluster 3, 4,169 customers) had the highest churn rate at 25.6%, making them the main target for retention offers.

## Team members
| Name | GitHub | Contribution |
|---|---|---|
| Rashmitha Udawaththa | rashmithachanith522-lgtm | Project setup and GitHub repository, data understanding and cleaning (01), exploratory data analysis and visualisation (02), README, report compilation |
| Sachintha Jayathilaka | dasunjayathilaka | Feature engineering: ZeroBalance, AgeGroup, BalanceSalaryRatio, HighProducts, TenureByAge (03) |
| Thilakamuni Soyza | Nethayasoyza | Classification models (logistic regression, decision tree, random forest), ROC-AUC evaluation, cross-validation tuning, threshold optimisation and model comparison (04) |
| Hasaru Thathsara | hasarudeshan-695 | K-means clustering, elbow and silhouette analysis, customer segment profiling (05) |

