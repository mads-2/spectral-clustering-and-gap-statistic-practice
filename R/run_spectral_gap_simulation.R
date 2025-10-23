# ------------------------------------------------------------------------------
# Task 2 — Spectral Clustering on Concentric Shells
# BIOS 611 - Spectral Clustering Assignment
# ------------------------------------------------------------------------------

library(cluster)
library(plotly)
library(htmlwidgets)
source("R/generate_shell_clusters.R")

# ------------------------------------------------------------------------------
# Core spectral clustering implementation (fixed)
# ------------------------------------------------------------------------------
spectral_clustering_binary <- function(x, k, d_threshold = 1) {
  n <- nrow(x)
  dist_matrix <- as.matrix(dist(x))

  # Step 1: Binary adjacency matrix
  A <- (dist_matrix < d_threshold) * 1
  diag(A) <- 0

  # Step 2: Degree matrix and Laplacian
  D <- diag(rowSums(A))
  L <- D - A

  # Step 3: Symmetric normalized Laplacian
  D_inv_sqrt <- diag(1 / sqrt(diag(D) + 1e-10))
  L_sym <- D_inv_sqrt %*% L %*% D_inv_sqrt

  # Step 4: Eigen-decomposition (take k smallest eigenvectors)
  eig <- eigen(L_sym, symmetric = TRUE)
  order_asc <- order(eig$values, decreasing = FALSE)
  U <- eig$vectors[, order_asc[1:k], drop = FALSE]

  # Step 5: Row-normalization (Ng–Jordan–Weiss)
  row_norms <- sqrt(rowSums(U^2)) + 1e-12
  U_norm <- U / row_norms

  # Step 6: K-means in spectral space
  km <- kmeans(U_norm, centers = k, nstart = 25, iter.max = 200)
  list(cluster = km$cluster)
}

# ------------------------------------------------------------------------------
# Wrapper for clusGap compatibility
# ------------------------------------------------------------------------------
spectral_wrapper <- function(d_threshold = 1) {
  function(x, k) spectral_clustering_binary(x, k, d_threshold)
}

# ------------------------------------------------------------------------------
# 3D Visualization helper (default colors)
# ------------------------------------------------------------------------------
plot_shells_3d <- function(data, clusters = NULL, title = "Concentric Shells") {
  plot_ly(
    x = data[, 1], y = data[, 2], z = data[, 3],
    type = "scatter3d", mode = "markers",
    color = clusters,
    marker = list(size = 3)
  ) %>%
    layout(
      title = title,
      scene = list(
        xaxis = list(title = "X"),
        yaxis = list(title = "Y"),
        zaxis = list(title = "Z")
      )
    )
}

# ------------------------------------------------------------------------------
# Main simulation loop with tagged CSV output
# ------------------------------------------------------------------------------
run_spectral_gap_simulation <- function(save_plots = TRUE) {
  set.seed(123)
  n_shells <- 4
  k_per_shell <- 100
  noise_sd <- 0.1
  d_threshold <- as.numeric(Sys.getenv("D", "1.0"))        # 👈 your current working threshold
  max_radii <- seq(10, 0.5, by = -0.5)

  # Create results directories
  if (!dir.exists("results")) dir.create("results")
  if (!dir.exists("results/plots")) dir.create("results/plots")

  # Create CSV filename tagged by d_threshold
  csv_filename <- sprintf("results/spectral_gap_results_d%.1f.csv", d_threshold)
  results <- data.frame()
  spectral_fun <- spectral_wrapper(d_threshold = d_threshold)

  for (max_r in max_radii) {
    message("🔹 Running max_radius = ", max_r)
    data <- generate_shell_clusters(n_shells, k_per_shell, max_r, noise_sd)

    tryCatch({
      # Compute Gap statistic
      gap <- clusGap(
        data[, 1:3],
        FUN = spectral_fun,
        K.max = n_shells + 2,
        B = 50,
        verbose = FALSE
      )

      # Select k with largest Gap value
      best_k <- which.max(gap$Tab[, "gap"])

      # Run spectral clustering to get labels
      res <- spectral_clustering_binary(data[, 1:3], k = best_k, d_threshold = d_threshold)
      data$pred_cluster <- factor(res$cluster)

      # Save interactive 3D Plotly visualization
      if (save_plots) {
        plot_name <- sprintf("spectral_clustered_d%.1f_r%.1f_n%d.html",
                             d_threshold, max_r, best_k)
        plot_path <- file.path("results/plots", plot_name)

        plt <- plot_ly(
          data,
          x = ~x, y = ~y, z = ~z,
          color = ~pred_cluster,
          type = "scatter3d", mode = "markers",
          marker = list(size = 3)
        ) %>%
          layout(
            title = paste0("Spectral Clustering: d=", d_threshold,
                           " | radius=", max_r,
                           " | clusters=", best_k),
            scene = list(
              xaxis = list(title = "X"),
              yaxis = list(title = "Y"),
              zaxis = list(title = "Z")
            )
          )

        htmlwidgets::saveWidget(plt, plot_path, selfcontained = TRUE)
        message("💾 Saved 3D plot: ", plot_path)
      }

      # Record results
      results <- rbind(
        results,
        data.frame(
          max_radius = max_r,
          estimated_k = best_k,
          d_threshold = d_threshold
        )
      )

      # Save progress to tagged CSV
      write.csv(results, csv_filename, row.names = FALSE)
      message("✅ Estimated k = ", best_k)

    }, error = function(e) {
      message("⚠️ Error at max_radius = ", max_r, ": ", e$message)
    })
  }

  message("🎉 Results written to ", csv_filename)
  return(results)
}

# ------------------------------------------------------------------------------
# Run simulation if executed directly
# ------------------------------------------------------------------------------
if (sys.nframe() == 0) {
  run_spectral_gap_simulation(save_plots = TRUE)
}

