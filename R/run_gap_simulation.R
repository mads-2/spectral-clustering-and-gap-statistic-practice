library(cluster)
source("R/generate_hypercube_clusters.R")

run_gap_simulation <- function() {
  k <- 100
  noise_sd <- 1.0
  dims <- c(6, 5, 4, 3, 2)
  side_lengths <- seq(10, 1, by = -1)
  
  results <- data.frame()
  
  for (n in dims) {
    for (L in side_lengths) {
      message("Running n=", n, " L=", L)
      data <- generate_hypercube_clusters(n, k, L, noise_sd)
      gap <- clusGap(data[,1:n], FUN = kmeans, nstart = 20, iter.max = 50, K.max = n)
      best_k <- maxSE(gap$Tab[, "gap"], gap$Tab[, "SE.sim"], method = "Tibs2001SEmax")
      results <- rbind(results, data.frame(dimension = n, side_length = L, estimated_k = best_k))
    }
  }
  
  write.csv(results, "results/gap_results.csv", row.names = FALSE)
  results
}
# ------------------------------------------------------------------------------
# In this task, you will explore a question in cluster analysis: 
# At what point do distinct groups of data become so close that our algorithms 
# can no longer tell them apart? You will build a tool to generate clustered data 
# and then use the Gap Statistic to probe the limits of cluster identification.
#
# With your data generator ready, create datasets where clusters move progressively closer. 
# We will test a range of dimensions (n) and side lengths. For each combination, you will 
# generate data and use the clusGap function (with kmeans) to estimate the number of clusters.
#
# The clusGap function works by repeatedly calling a clustering algorithm—in our case, kmeans. 
# The kmeans algorithm starts with a random guess for the cluster centers, so a bad start can 
# lead to a poor result. To ensure your clustering is reliable:
#   nstart = 20
#   iter.max = 50
#
# Run a simulation with the following parameters:
# Dimensions (n): Test for n in {6, 5, 4, 3, 2}.
# Side Lengths: For each dimension, test side_length values from 10 down to 1.
# Constants: Use k = 100 points per cluster and noise_sd = 1.0.
# ------------------------------------------------------------------------------
