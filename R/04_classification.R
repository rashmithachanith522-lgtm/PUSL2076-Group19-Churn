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

#Step 6: ROC curves and AUC

#Get the predicted probability of "Yes" for each model
tree_prob <- predict(tree_model, newdata = test_data, type = "prob")[, "Yes"]
rf_prob   <- predict(rf_model,   newdata = test_data, type = "prob")[, "Yes"]

# Build ROC curves
log_roc  <- roc(test_data$Exited, log_prob,  levels = c("No", "Yes"), direction = "<")
tree_roc <- roc(test_data$Exited, tree_prob, levels = c("No", "Yes"), direction = "<")
rf_roc   <- roc(test_data$Exited, rf_prob,   levels = c("No", "Yes"), direction = "<")

#AUC values (closer to 1 is better, 0.5 = random guessing)
auc(log_roc)
auc(tree_roc)
auc(rf_roc)

#Plot all ROC curves together and save
p_roc <- ggroc(list(Logistic = log_roc, `Decision Tree` = tree_roc,
                    `Random Forest` = rf_roc)) +
  geom_abline(slope = 1, intercept = 1, linetype = "dashed", colour = "grey") +
  labs(title = "ROC Curves of Classification Models", colour = "Model") +
  theme_minimal()
p_roc
ggsave("report/figures/15_roc_curves.png", p_roc, width = 7, height = 5)

#Tune Random Forest with cross-validation and down-sampling

ctrl <- trainControl(
  method          = "cv",
  number          = 5,
  classProbs      = TRUE,
  summaryFunction = twoClassSummary,
  sampling        = "down"
)

set.seed(2076)
rf_tuned <- train(
  Exited ~ ., data = train_data,
  method    = "rf",
  metric    = "ROC",
  trControl = ctrl,
  tuneGrid  = expand.grid(mtry = c(2, 4, 6, 8)),
  ntree     = 300
)

rf_tuned               
plot(rf_tuned)         

png("report/figures/16_rf_tuning.png", width = 700, height = 500)
plot(rf_tuned, main = "Random Forest Tuning (mtry vs ROC)")
dev.off()

#Evaluate the tuned model on the test set
rf_tuned_pred <- predict(rf_tuned, newdata = test_data)
rf_tuned_prob <- predict(rf_tuned, newdata = test_data, type = "prob")[, "Yes"]
rf_tuned_roc  <- roc(test_data$Exited, rf_tuned_prob, levels = c("No", "Yes"), direction = "<")

confusionMatrix(rf_tuned_pred, test_data$Exited, positive = "Yes", mode = "everything")
auc(rf_tuned_roc)

#Find a better probability threshold for logistic regression

best_threshold <- coords(log_roc, "best", ret = "threshold",
                         best.method = "youden")
best_threshold

log_pred_tuned <- factor(if_else(log_prob > best_threshold$threshold, "Yes", "No"),
                         levels = c("No", "Yes"))

confusionMatrix(log_pred_tuned, test_data$Exited, positive = "Yes", mode = "everything")

#Compare all models in one table
#Save each confusion matrix
log_cm       <- confusionMatrix(log_pred,       test_data$Exited, positive = "Yes")
log_tuned_cm <- confusionMatrix(log_pred_tuned, test_data$Exited, positive = "Yes")
tree_cm      <- confusionMatrix(tree_pred,      test_data$Exited, positive = "Yes")
rf_cm        <- confusionMatrix(rf_pred,        test_data$Exited, positive = "Yes")
rf_tuned_cm  <- confusionMatrix(rf_tuned_pred,  test_data$Exited, positive = "Yes")

#Helper function: take one model's results and return one table row
get_metrics <- function(model_name, cm, roc_obj) {
  tibble(
    Model     = model_name,
    Accuracy  = cm$overall["Accuracy"],
    Precision = cm$byClass["Precision"],
    Recall    = cm$byClass["Recall"],
    F1        = cm$byClass["F1"],
    AUC       = as.numeric(auc(roc_obj))
  )
}

model_comparison <- bind_rows(
  get_metrics("Logistic Regression (0.5)",      log_cm,       log_roc),
  get_metrics("Logistic Regression (tuned)",    log_tuned_cm, log_roc),
  get_metrics("Decision Tree",                  tree_cm,      tree_roc),
  get_metrics("Random Forest",                  rf_cm,        rf_roc),
  get_metrics("Random Forest (tuned + CV)",     rf_tuned_cm,  rf_tuned_roc)
) %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))

model_comparison

#Save the table for the report
write_csv(model_comparison, "report/model_comparison.csv")
