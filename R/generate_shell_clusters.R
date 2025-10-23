# ------------------------------------------------------------------------------
# Data Generation: Concentric Shells in 3D
# ------------------------------------------------------------------------------

generate_shell_clusters <- function(n_shells, k_per_shell, max_radius, noise_sd = 0.1) {
  radii <- seq(from = max_radius / n_shells, to = max_radius, length.out = n_shells)
  
  total_points <- n_shells * k_per_shell
  data <- matrix(0, nrow = total_points, ncol = 4)
  
  point_idx <- 1
  
  for (shell_id in 1:n_shells) {
    base_radius <- radii[shell_id]
    
    for (i in 1:k_per_shell) {
      theta <- runif(1, 0, 2 * pi)
      phi <- acos(runif(1, -1, 1))
      
      r <- base_radius + rnorm(1, mean = 0, sd = noise_sd)
      
      x <- r * sin(phi) * cos(theta)
      y <- r * sin(phi) * sin(theta)
      z <- r * cos(phi)
      
      data[point_idx, ] <- c(x, y, z, shell_id)
      point_idx <- point_idx + 1
    }
  }
  
  data <- as.data.frame(data)
  colnames(data) <- c("x", "y", "z", "cluster")
  
  return(data)
}
