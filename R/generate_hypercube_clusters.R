# R/generate_hypercube_clusters.R
generate_hypercube_clusters <- function(n, k, side_length, noise_sd = 1.0) {
  # n = dimensions (and number of clusters)
  # k = number of points per cluster
  # side_length = distance of cluster centers from origin along each axis
  
  centers <- diag(rep(side_length, n)) # n "positive corners"
  clusters <- lapply(1:n, function(i) {
    mvtnorm::rmvnorm(k, mean = centers[i,], sigma = diag(noise_sd^2, n))
  })
  data <- do.call(rbind, clusters)
  cluster_id <- rep(1:n, each = k)
  data.frame(data, cluster = factor(cluster_id))
}
# ------------------------------------------------------------------------------
# In this task, you will explore a question in cluster analysis: 
# At what point do distinct groups of data become so close that our algorithms 
# can no longer tell them apart? You will build a tool to generate clustered data 
# and then use the Gap Statistic to probe the limits of cluster identification.
#
# First, write a function to generate data. This function must generate n clusters, 
# each containing k points, within an n-dimensional space. The cluster centers are 
# located at the “positive corners” of an n-dimensional hypercube with a specified side_length.
#
# The positive corners are the points:
# (𝐿, 0, … , 0), (0, 𝐿, 0, … , 0), … , (0, … , 0, 𝐿).
#
# The clusGap function works by repeatedly calling a clustering algorithm—in our case, kmeans. 
# The kmeans algorithm starts with a random guess for the cluster centers, so a bad start can 
# lead to a poor result. To ensure your clustering is reliable:
#   nstart = 20: This tells kmeans to try 20 diﬀerent random starting points and pick the best outcome.
#   iter.max = 50: This gives the algorithm enough iterations to find a stable solution.
#
# Finally, visualize the simulation results and provide an interpretation. 
# Create plots showing the estimated number of clusters as a function of the side length 
# for each dimension. Include a reference line indicating the true number of clusters. 
# For each dimension, at what s
#
# For example, in 3D with the cluster centers are , , and .
# 𝐿= 1 ⟨1, 0, 0⟩ ⟨0, 1, 0⟩ ⟨0, 0, 1⟩
#
# Your function should have the following signature: 
#   generate_hypercube_clusters(n, k, side_length, noise_sd = 1.0)
#
# n: The number of dimensions and clusters.
# k: The number of points per cluster.
# side_length: The distance of cluster centers from the origin along the axes.
# noise_sd: The standard deviation of the Gaussian noise, controlling cluster spread.
#
# With your data generator ready, create datasets where clusters move progressively closer. 
# We will test a range of dimensions (n) and side lengths. For each combination, you will 
# generate data and use the clusGap function (with kmeans) to estimate the number of clusters.
#
# Run a simulation with the following parameters:
# Dimensions (n): Test for n in {6, 5, 4, 3, 2}.
# Side Lengths: For each dimension, test side_length values from 10 down to 1.
# Constants: Use k = 100 points per cluster and noise_sd = 1.0.
# ------------------------------------------------------------------------------
