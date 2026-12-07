# 04 - Classification models and evaluation (Member 3)

library(tidyverse)
library(caret)
library(rpart)
library(rpart.plot)
library(randomForest)
library(pROC)

#Load the dataset with engineered features
churn <- read_csv("data/clean/churn_features.csv")

#Convert categorical columns to factors
churn <- churn %>%
  mutate(
    Geography      = as.factor(Geography),
    Gender         = as.factor(Gender),
    HasCrCard      = as.factor(HasCrCard),
    IsActiveMember = as.factor(IsActiveMember),
    ZeroBalance    = as.factor(ZeroBalance),
    AgeGroup       = as.factor(AgeGroup),
    HighProducts   = as.factor(HighProducts),
    Exited         = factor(Exited, levels = c(0, 1), labels = c("No", "Yes"))
  )

set.seed(2076)
train_index <- createDataPartition(churn$Exited, p = 0.7, list = FALSE)
train_data  <- churn[train_index, ]
test_data   <- churn[-train_index, ]

#Check that both sets have a similar churn rate
prop.table(table(train_data$Exited))
prop.table(table(test_data$Exited))

#Logistic Regression
log_model <- glm(Exited ~ ., data = train_data, family = binomial)
summary(log_model)

#Predict probabilities on the test set
log_prob <- predict(log_model, newdata = test_data, type = "response")

#Convert probabilities to Yes/No using a 0.5 threshold
log_pred <- factor(if_else(log_prob > 0.5, "Yes", "No"), levels = c("No", "Yes"))

#Evaluate
confusionMatrix(log_pred, test_data$Exited, positive = "Yes", mode = "everything")

#Decision Tree
tree_model <- rpart(Exited ~ ., data = train_data, method = "class")

#Plot the tree and save it
rpart.plot(tree_model, main = "Decision Tree for Customer Churn")

png("report/figures/09_decision_tree.png", width = 900, height = 600)
rpart.plot(tree_model, main = "Decision Tree for Customer Churn")
dev.off()

#Evaluate
tree_pred <- predict(tree_model, newdata = test_data, type = "class")
confusionMatrix(tree_pred, test_data$Exited, positive = "Yes", mode = "everything")

#Random Forest
set.seed(2076)
rf_model <- randomForest(Exited ~ ., data = train_data,
                         ntree = 500, importance = TRUE)
rf_model

#Evaluate
rf_pred <- predict(rf_model, newdata = test_data)
confusionMatrix(rf_pred, test_data$Exited, positive = "Yes", mode = "everything")

#Variable importance plot
varImpPlot(rf_model, main = "Variable Importance - Random Forest")

png("report/figures/10_rf_importance.png", width = 900, height = 600)
varImpPlot(rf_model, main = "Variable Importance - Random Forest")
dev.off()
