# 03 - Feature engineering (Member 2)

#Load packages
library(tidyverse)

#Load clean dataset
churn <- read_csv("data/clean/churn_clean.csv")

#Convert categorical columns back to factors
churn <- churn %>%
  mutate(
    Geography      = as.factor(Geography),
    Gender         = as.factor(Gender),
    HasCrCard      = as.factor(HasCrCard),
    IsActiveMember = as.factor(IsActiveMember),
    Exited         = as.factor(Exited)
  )

#Create new features
churn_features <- churn %>%
  mutate(
    #Zero balance flag
    ZeroBalance = as.factor(if_else(Balance == 0, 1, 0)),
    
    #Age groups
    AgeGroup = cut(Age,
                   breaks = c(17, 30, 45, 60, Inf),
                   labels = c("18-30", "31-45", "46-60", "60+")),
    
    #Balance to salary ratio
    BalanceSalaryRatio = Balance / EstimatedSalary,
    
    #High number of products flag
    HighProducts = as.factor(if_else(NumOfProducts >= 3, 1, 0)),
    
    #Tenure relative to age
    TenureByAge = Tenure / Age
  )

#Check the new features
summary(churn_features[, c("ZeroBalance", "AgeGroup",
                           "BalanceSalaryRatio", "HighProducts", "TenureByAge")])

#Churn rate for each new feature (to show they are useful)
churn_features %>%
  group_by(AgeGroup) %>%
  summarise(churn_rate = mean(Exited == "1"))

churn_features %>%
  group_by(ZeroBalance) %>%
  summarise(churn_rate = mean(Exited == "1"))

churn_features %>%
  group_by(HighProducts) %>%
  summarise(churn_rate = mean(Exited == "1"))

#Save the dataset with new features
write_csv(churn_features, "data/clean/churn_features.csv")
