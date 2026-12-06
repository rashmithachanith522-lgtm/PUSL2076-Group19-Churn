# 02 - Exploratory data analysis and visualisation (Member 1)

#Load packages
library(tidyverse)
library(corrplot)

#Load the clean dataset
churn <- read_csv("data/clean/churn_clean.csv")


churn <- churn %>%
  mutate(
    Geography      = as.factor(Geography),
    Gender         = as.factor(Gender),
    HasCrCard      = as.factor(HasCrCard),
    IsActiveMember = as.factor(IsActiveMember),
    Exited         = factor(Exited, levels = c(0, 1),
                            labels = c("Stayed", "Churned"))
  )


#Overall churn distribution
p1 <- ggplot(churn, aes(x = Exited, fill = Exited)) +
  geom_bar() +
  labs(title = "Customer Churn Distribution",
       x = "Customer Status", y = "Number of Customers") +
  theme_minimal()
p1
ggsave("report/figures/01_churn_distribution.png", p1, width = 6, height = 4)

#Churn rate by country
p2 <- ggplot(churn, aes(x = Geography, fill = Exited)) +
  geom_bar(position = "fill") +
  labs(title = "Churn Rate by Country",
       x = "Country", y = "Proportion of Customers") +
  theme_minimal()
p2
ggsave("report/figures/02_churn_by_country.png", p2, width = 6, height = 4)

#Churn rate by gender
p3 <- ggplot(churn, aes(x = Gender, fill = Exited)) +
  geom_bar(position = "fill") +
  labs(title = "Churn Rate by Gender",
       x = "Gender", y = "Proportion of Customers") +
  theme_minimal()
p3
ggsave("report/figures/03_churn_by_gender.png", p3, width = 6, height = 4)

#Churn rate by activity status
p4 <- ggplot(churn, aes(x = IsActiveMember, fill = Exited)) +
  geom_bar(position = "fill") +
  labs(title = "Churn Rate by Active Membership",
       x = "Active Member (0 = No, 1 = Yes)", y = "Proportion of Customers") +
  theme_minimal()
p4
ggsave("report/figures/04_churn_by_activity.png", p4, width = 6, height = 4)

#Age distribution by churn status
p5 <- ggplot(churn, aes(x = Age, fill = Exited)) +
  geom_density(alpha = 0.5) +
  labs(title = "Age Distribution by Churn Status",
       x = "Age", y = "Density") +
  theme_minimal()
p5
ggsave("report/figures/05_age_by_churn.png", p5, width = 6, height = 4)

#Balance by churn status
p6 <- ggplot(churn, aes(x = Exited, y = Balance, fill = Exited)) +
  geom_boxplot() +
  labs(title = "Account Balance by Churn Status",
       x = "Customer Status", y = "Balance") +
  theme_minimal()
p6
ggsave("report/figures/06_balance_by_churn.png", p6, width = 6, height = 4)

#Churn rate by number of products
p7 <- ggplot(churn, aes(x = factor(NumOfProducts), fill = Exited)) +
  geom_bar(position = "fill") +
  labs(title = "Churn Rate by Number of Products",
       x = "Number of Products", y = "Proportion of Customers") +
  theme_minimal()
p7
ggsave("report/figures/07_churn_by_products.png", p7, width = 6, height = 4)

#Correlation between numeric variables
numeric_vars <- churn %>%
  select(CreditScore, Age, Tenure, Balance, NumOfProducts, EstimatedSalary)

cor_matrix <- cor(numeric_vars)

png("report/figures/08_correlation.png", width = 700, height = 600)
corrplot(cor_matrix, method = "color", type = "upper",
         addCoef.col = "black", tl.col = "black",
         title = "Correlation Matrix", mar = c(0, 0, 2, 0))
dev.off()

corrplot(cor_matrix, method = "color", type = "upper",
         addCoef.col = "black", tl.col = "black")

