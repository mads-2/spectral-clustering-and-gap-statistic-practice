# ------------------------------------------------------------------------------
# Enlarged, Properly Spaced Grid Dashboards for Spectral Clustering Plots
# BIOS 611 - Spectral Clustering Assignment
# ------------------------------------------------------------------------------
# - Twice the number of necessary rows (more breathing room)
# - Slightly larger embedded plots
# - Fully sandboxed (no overlapping JS)
# ------------------------------------------------------------------------------

library(htmltools)

combine_plots_for_threshold <- function(d_threshold) {
  plot_dir <- "results/plots"

  # Include only .html plots (exclude _files directories)
  files <- list.files(
    plot_dir,
    pattern = sprintf("d%.1f.*\\.html$", d_threshold),
    full.names = TRUE
  )

  if (length(files) == 0) {
    message("⚠️ No plots found for d_threshold = ", d_threshold)
    return(invisible(NULL))
  }

  # Sort by radius ascending
  files <- files[order(as.numeric(sub(".*_r([0-9.]+)_.*", "\\1", basename(files))))]

  # Extract radii for labeling
  radii <- sub(".*_r([0-9.]+)_.*", "\\1", basename(files))
  n_plots <- length(files)

  # ---- Compute grid dimensions ----
  n_cols <- ceiling(sqrt(n_plots))
  n_rows <- ceiling(2 * (n_plots / n_cols))  # double the vertical space
  total_boxes <- n_rows * n_cols

  message(sprintf("🧩 d=%.1f → %d plots → grid %d×%d", d_threshold, n_plots, n_rows, n_cols))

  # Add filler cells at bottom if needed
  if (n_plots < total_boxes) {
    filler_count <- total_boxes - n_plots
    files <- c(files, rep(NA, filler_count))
    radii <- c(radii, rep("", filler_count))
  }

  # ---- Build table layout ----
  table_rows <- list()
  idx <- 1
  for (r in 1:n_rows) {
    row_cells <- list()
    for (c in 1:n_cols) {
      if (!is.na(files[idx])) {
        unique_id <- paste0("plotbox_", gsub("[^0-9]", "", radii[idx]), "_", idx)
        cell <- tags$td(
          style = "width:25%; height:320px; text-align:center; vertical-align:top;
                   border:1px solid #ddd; border-radius:8px; background:#fafafa;
                   padding:6px; overflow:hidden; position:relative;",
          tags$h5(
            sprintf("Radius = %s", radii[idx]),
            style = "font-family:Arial; margin:4px; color:#333;"
          ),
          tags$div(
            id = unique_id,
            style = "width:100%; height:260px; overflow:hidden;
                     display:flex; justify-content:center; align-items:center;
                     position:relative; background:white;",
            tags$iframe(
              srcdoc = paste(readLines(files[idx]), collapse = "\n"),
              style = "width:100%; height:260px; border:none;
                       transform:scale(0.85);
                       transform-origin:center center;"
            )
          )
        )
      } else {
        cell <- tags$td(
          style = "width:25%; height:320px; border:1px solid transparent;"
        )
      }
      row_cells <- append(row_cells, list(cell))
      idx <- idx + 1
    }
    table_rows <- append(table_rows, list(tags$tr(row_cells)))
  }

  # ---- Full HTML page ----
  page <- tagList(
    tags$h2(
      sprintf("Spectral Clustering Dashboard — d_threshold = %.1f", d_threshold),
      style = "text-align:center; font-family:Arial; margin:20px; color:#222;"
    ),
    tags$table(
      style = "width:100%; border-collapse:collapse; margin:auto; table-layout:fixed;",
      table_rows
    )
  )

  # ---- Save ----
  if (!dir.exists("results")) dir.create("results")
  output_path <- sprintf("results/spectral_dashboard_d%.1f.html", d_threshold)
  save_html(page, output_path, background = "white")
  message("📄 Dashboard saved to: ", output_path)
}

# ------------------------------------------------------------------------------
# Run for thresholds
# ------------------------------------------------------------------------------
thresholds <- c(0.8, 1.0, 1.2)
for (d in thresholds) {
  combine_plots_for_threshold(d)
}

