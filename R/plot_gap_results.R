# ------------------------------------------------------------------------------
# Visualization: Gap Statistic vs. Side Length
# ------------------------------------------------------------------------------
# Highlights the region (side length 4 → 1) where the Gap Statistic
# consistently fails to identify the true number of clusters.
# ------------------------------------------------------------------------------

library(ggplot2)

# Load simulation results
results <- read.csv("results/gap_results.csv")

# Build the plot
p <- ggplot(results, aes(x = side_length, y = estimated_k, color = factor(dimension))) +
  # 🟦 translucent shaded box (side length 4 → 1)
  annotate("rect",
           xmin = 1, xmax = 4, ymin = -Inf, ymax = Inf,
           fill = "gray70", alpha = 0.2) +
  # 💬 explanatory text annotation — left aligned at the axis
  annotate("text",
           x = 10,   # far left edge of plot (aligns near the y-axis)
           y = max(results$dimension) - 0.2,
           label = "The shaded region represents the side lengths\nwhere the Gap Statistic somewhat consistently\nfails to identify the 'true' number of clusters",
           hjust = 0, vjust = 1, size = 3.8, color = "gray25") +
  geom_line(size = 1) +
  geom_point(size = 2) +
  geom_hline(aes(yintercept = dimension, color = factor(dimension)),
             linetype = "dashed", size = 0.8) +
  scale_x_reverse(breaks = seq(1, 10, by = 1), limits = c(10, 1)) +
  scale_y_continuous(breaks = seq(0, max(results$dimension), by = 1),
                     expand = c(0.05, 0)) +
  labs(
    title = "Gap Statistic vs. Side Length for Various Dimensions",
    x = "Side Length (L)",
    y = "Estimated # of Clusters (Gap Statistic)",
    color = "Dimension (n)"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid.major.x = element_line(color = "gray85", size = 0.5),
    panel.grid.minor.x = element_line(color = "gray90", size = 0.3),
    panel.grid.major.y = element_line(color = "gray85", size = 0.5),
    legend.position = "right",
    plot.title = element_text(face = "bold", hjust = 0.5)
  )

# Save and display
ggsave("results/gap_plots.png", plot = p, width = 8, height = 6, dpi = 300)
print(p)

