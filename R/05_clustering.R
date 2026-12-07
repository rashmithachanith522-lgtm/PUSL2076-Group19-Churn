# 05 - Clustering analysis (Member 4)

library(tidyverse)
library(cluster)
library(factoextra)

#Load the dataset with engineered features
churn <- read_csv("data/clean/churn_features.csv")

#Select numeric customer variables for clustering
cluster_vars <- churn %>%
  select(CreditScore, Age, Tenure, Balance, NumOfProducts, EstimatedSalary)

#Scale the variables
cluster_scaled <- scale(cluster_vars)
summary(cluster_scaled)

#find the best number of clusters
set.seed(2076)
p_elbow <- fviz_nbclust(cluster_scaled, kmeans, method = "wss", k.max = 10) +
  labs(title = "Elbow Method for Optimal Number of Clusters")
p_elbow
ggsave("report/figures/11_elbow.png", p_elbow, width = 6, height = 4)

#Silhouette method
set.seed(2076)
sample_index  <- sample(1:nrow(cluster_scaled), 2000)
scaled_sample <- cluster_scaled[sample_index, ]

p_sil <- fviz_nbclust(scaled_sample, kmeans, method = "silhouette", k.max = 10) +
  labs(title = "Silhouette Method for Optimal Number of Clusters")
p_sil
ggsave("report/figures/12_silhouette.png", p_sil, width = 6, height = 4)

#Run k-means with the chosen number of clusters
set.seed(2076)
km_model <- kmeans(cluster_scaled, centers = 3, nstart = 25)

#Number of customers in each cluster
km_model$size

#Average silhouette score (cluster quality: closer to 1 is better)
sil <- silhouette(km_model$cluster[sample_index], dist(scaled_sample))
mean(sil[, 3])

#Visualise clusters (in 2 dimensions using PCA)
p_clusters <- fviz_cluster(km_model, data = cluster_scaled,
                           geom = "point", ellipse.type = "convex",
                           pointsize = 0.5) +
  labs(title = "Customer Segments (K-means)") +
  theme_minimal()
p_clusters
ggsave("report/figures/13_clusters.png", p_clusters, width = 7, height = 5)

#Add cluster labels to the original data
churn$Cluster <- as.factor(km_model$cluster)

#Average values and churn rate for each cluster
cluster_profile <- churn %>%
  group_by(Cluster) %>%
  summarise(
    Customers     = n(),
    Avg_Age       = mean(Age),
    Avg_Balance   = mean(Balance),
    Avg_Products  = mean(NumOfProducts),
    Avg_Credit    = mean(CreditScore),
    Avg_Tenure    = mean(Tenure),
    Churn_Rate    = mean(Exited)
  )
cluster_profile

#Churn rate by cluster chart
p_cluster_churn <- ggplot(cluster_profile, aes(x = Cluster, y = Churn_Rate, fill = Cluster)) +
  geom_col() +
  geom_text(aes(label = scales::percent(Churn_Rate, accuracy = 0.1)), vjust = -0.5) +
  labs(title = "Churn Rate by Customer Segment",
       x = "Cluster", y = "Churn Rate") +
  theme_minimal()
p_cluster_churn
ggsave("report/figures/14_churn_by_cluster.png", p_cluster_churn, width = 6, height = 4)
