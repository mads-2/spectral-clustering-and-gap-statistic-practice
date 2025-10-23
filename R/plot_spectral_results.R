# ------------------------------------------------------------------------------
# Spectral Clustering Results Plot (with wrapped white textbox explanation, lowered text)
# BIOS 611 - Clustering Assignment
# ------------------------------------------------------------------------------

library(ggplot2)
library(dplyr)
library(grid)
library(gridExtra)

# ------------------------------------------------------------------------------
# Load and combine results
# ------------------------------------------------------------------------------
thresholds <- c(0.8, 1.0, 1.2)

read_results <- function(d) {
  file <- sprintf("results/spectral_gap_results_d%.1f.csv", d)
  if (file.exists(file)) {
    df <- read.csv(file)
    df$d_threshold <- d
    return(df)
  } else {
    warning(sprintf("⚠️ File not found: %s", file))
    return(NULL)
  }
}

results_list <- lapply(thresholds, read_results)
results <- do.call(rbind, results_list)

if (is.null(results) || nrow(results) == 0) {
  stop("❌ No results found for any d_threshold (0.8, 1.0, 1.2)")
}

# ------------------------------------------------------------------------------
# Prepare data
# ------------------------------------------------------------------------------
true_k <- 4
results$d_threshold <- factor(as.character(results$d_threshold),
                              levels = c("0.8", "1.0", "1.2"))

# ------------------------------------------------------------------------------
# Plot setup
# ------------------------------------------------------------------------------
palette <- c(
  "0.8" = "#1B9E77",
  "1.0" = "gray40",
  "1.2" = "#7570B3"
)

p <- ggplot(results, aes(x = max_radius, y = estimated_k,
                         color = d_threshold, group = d_threshold)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  geom_hline(yintercept = true_k, linetype = "dashed",
             color = "darkgreen", linewidth = 1, show.legend = FALSE) +
  scale_color_manual(
    name = "Line Type",
    values = palette,
    labels = c("d = 0.8", "d = 1.0", "d = 1.2")
  ) +
  labs(
    title = "Spectral Clustering on Concentric Shells",
    subtitle = "Estimated cluster count across radii and distance thresholds",
    x = "Maximum Radius (shell spacing)",
    y = "Estimated # of Clusters (Gap Statistic)"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5, color = "gray40"),
    legend.title = element_text(face = "bold"),
    legend.position = "top",
    panel.grid.major = element_line(color = "gray90")
  )

# ------------------------------------------------------------------------------
# Explanation Text Box (wrapped neatly and moved down)
# ------------------------------------------------------------------------------
explanation_text <- paste(
  "As the maximum radius decreases, the shells move closer together, and the connectivity between points begins",
  "to overlap across shells. At large radii, the shells are well separated, and the algorithm detects several clusters,",
  "though sometimes it overestimates because the outer shells contain denser, more fragmented regions. Around a",
  "radius of 4, the shells begin to merge within the distance threshold, and the algorithm abruptly collapses to one",
  "cluster because it no longer sees distinct connected components in the graph. With a smaller distance threshold",
  "like 0.8, the algorithm holds structure longer since connections are limited to nearby points, but it can also under-cluster",
  "when shells thin out and become disconnected. With a larger threshold like 1.2, points between shells connect too early,",
  "so distinct shells merge into fewer clusters at higher radii."
)

wrapped_text <- paste(strwrap(explanation_text, width = 90), collapse = "\n")

textbox <- grobTree(
  rectGrob(gp = gpar(fill = "white", col = NA)),
  textGrob(
    wrapped_text,
    x = 0.01, y = 0.5, just = "left",  # lowered from 0.95 → 0.85
    gp = gpar(fontsize = 11, col = "black", lineheight = 1.3)
  )
)

# Combine plot + text box
final_plot <- grid.arrange(
  p,
  textbox,
  heights = c(3.6, 1.6)  # slightly more space for text box
)

# ------------------------------------------------------------------------------
# Save
# ------------------------------------------------------------------------------
ggsave("results/spectral_gap_plot.png",
       plot = final_plot,
       width = 10,
       height = 8.8,  # increased slightly for more breathing room
       dpi = 300)

print(final_plot)
message("✅ Plot with lowered explanation text saved to results/spectral_gap_plot_with_textbox_fixed.png")

