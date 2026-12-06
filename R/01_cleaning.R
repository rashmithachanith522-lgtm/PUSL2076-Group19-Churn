# 01 - Data understanding and cleaning (Member 1)

library(tidyverse)
library(janitor)
library(skimr)

#Load the raw dataset
churn_raw <- read_csv("data/raw/Churn_Modelling.csv")


head(churn_raw)
str(churn_raw)
summary(churn_raw)
skim(churn_raw)


#Missing values in each column
colSums(is.na(churn_raw))

#Duplicate rows
sum(duplicated(churn_raw))

#Number of unique customers
n_distinct(churn_raw$CustomerId)

#Check categorical values are consistent
table(churn_raw$Geography)
table(churn_raw$Gender)
table(churn_raw$Exited)

#Remove identifier columns
churn_clean <- churn_raw %>%
  select(-c(RowNumber, CustomerId, Surname))

#Convert categorical variables to factors
churn_clean <- churn_clean %>%
  mutate(
    Geography      = as.factor(Geography),
    Gender         = as.factor(Gender),
    HasCrCard      = as.factor(HasCrCard),
    IsActiveMember = as.factor(IsActiveMember),
    Exited         = as.factor(Exited)
  )


(str(churn_clean))

boxplot(churn_clean$Age, main = "Age", horizontal = TRUE)
boxplot(churn_clean$CreditScore, main = "Credit Score", horizontal = TRUE)
boxplot(churn_clean$Balance, main = "Balance", horizontal = TRUE)
boxplot(churn_clean$EstimatedSalary, main = "Estimated Salary", horizontal = TRUE)

age_q1  <- quantile(churn_clean$Age, 0.25)
age_q3  <- quantile(churn_clean$Age, 0.75)
age_iqr <- IQR(churn_clean$Age)
sum(churn_clean$Age < age_q1 - 1.5 * age_iqr |
      churn_clean$Age > age_q3 + 1.5 * age_iqr)

cs_q1  <- quantile(churn_clean$CreditScore, 0.25)
cs_q3  <- quantile(churn_clean$CreditScore, 0.75)
cs_iqr <- IQR(churn_clean$CreditScore)
sum(churn_clean$CreditScore < cs_q1 - 1.5 * cs_iqr |
      churn_clean$CreditScore > cs_q3 + 1.5 * cs_iqr)

# Customers with zero balance
sum(churn_clean$Balance == 0)

# Customers with very low estimated salary
sum(churn_clean$EstimatedSalary < 1000)

write_csv(churn_clean, "data/clean/churn_clean.csv")




