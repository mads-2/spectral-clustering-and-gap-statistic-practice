library(kernlab)

spectral_clustering <- function(x, k, sigma = 0.5) {
  result <- specc(as.matrix(x), 
                  centers = k, 
                  kernel = "rbfdot", 
                  kpar = list(sigma = sigma),
                  iterations = 100)
  
  return(list(cluster = result@.Data))
}

spectral_clustering_wrapper <- function(sigma = 0.5) {
  function(x, k) {
    spectral_clustering(x, k, sigma)
  }
}
