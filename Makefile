# ============================================================
# BIOS611 Clustering Project — Makefile
# Tasks:
#   1. Gap Statistic on Hypercube Clusters
#   2. Spectral Clustering on Concentric Shells
# ============================================================

# Default target builds everything
all: gap spectral_all

# ------------------------------------------------------------
# Utility: ensure results directory exists
# ------------------------------------------------------------
results:
	mkdir -p results results/plots

# ------------------------------------------------------------
# === Task 1: Gap Statistic on Hypercube Clusters ===
# ------------------------------------------------------------

# Simulation output (Gap Statistic results)
results/gap_results.csv: R/run_gap_simulation.R R/generate_hypercube_clusters.R | results
	Rscript R/run_gap_simulation.R

# Plotting output (Gap Statistic figure)
results/gap_plots.png: results/gap_results.csv R/plot_gap_results.R | results
	Rscript R/plot_gap_results.R

# Shortcut target for Task 1
gap: results/gap_plots.png


# ------------------------------------------------------------
# === Task 2: Spectral Clustering on Concentric Shells ===
# ------------------------------------------------------------

# 0. Visualization: generate concentric shell structure preview
results/shell_structure.html results/shell_structure.png: R/generate_shell_clusters.R | results
	Rscript R/generate_shell_clusters.R

# --- Spectral clustering simulations for each distance threshold ---
results/spectral_gap_results_d0.8.csv: R/run_spectral_gap_simulation.R R/generate_shell_clusters.R R/spectral_clustering_gap.R | results
	D=0.8 Rscript R/run_spectral_gap_simulation.R

results/spectral_gap_results_d1.0.csv: R/run_spectral_gap_simulation.R R/generate_shell_clusters.R R/spectral_clustering_gap.R | results
	D=1.0 Rscript R/run_spectral_gap_simulation.R

results/spectral_gap_results_d1.2.csv: R/run_spectral_gap_simulation.R R/generate_shell_clusters.R R/spectral_clustering_gap.R | results
	D=1.2 Rscript R/run_spectral_gap_simulation.R

# --- Plotting spectral results (requires all thresholds) ---
results/spectral_gap_plot.png: \
	results/spectral_gap_results_d0.8.csv \
	results/spectral_gap_results_d1.0.csv \
	results/spectral_gap_results_d1.2.csv \
	R/plot_spectral_results.R | results
	Rscript R/plot_spectral_results.R

# --- Combine HTML dashboards (after all plots are made) ---
results/.dashboards_stamp: \
	results/spectral_gap_results_d0.8.csv \
	results/spectral_gap_results_d1.0.csv \
	results/spectral_gap_results_d1.2.csv \
	R/combine_spectral_dashboards.R
	Rscript R/combine_spectral_dashboards.R
	touch results/.dashboards_stamp

# --- Grouped targets ---
spectral_run: \
	results/spectral_gap_results_d0.8.csv \
	results/spectral_gap_results_d1.0.csv \
	results/spectral_gap_results_d1.2.csv

spectral_all: spectral_run results/spectral_gap_plot.png results/.dashboards_stamp

# ------------------------------------------------------------
# === Utility Targets ===
# ------------------------------------------------------------

# Clean generated outputs
clean:
	rm -f results/*.csv results/*.png results/*.html results/.dashboards_stamp
	rm -rf results/plots results/shell_structure_files

# Rebuild everything from scratch
rebuild: clean all

# ------------------------------------------------------------
# Declare phony (non-file) targets
# ------------------------------------------------------------
.PHONY: all gap spectral_run spectral_all clean rebuild

