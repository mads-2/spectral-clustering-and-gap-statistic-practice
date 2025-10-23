# Clustering Analysis: K-means and Spectral Clustering

<p align="left">
  <img src="spherical_clustering_on_sample_data.png" alt="Spectral Clustering Shells" width="85%">
</p>
<p align="center">
  <img src="cocentric_cluster.png" alt="Concentric Clusters" width="45%">
</p>

This project explores how **K-means** and **Spectral Clustering** behave when cluster separation decreases and geometry becomes non-spherical.  
All analysis was completed in **R** and automated through a **Makefile** for full reproducibility.

---

## Task 1 — Gap Statistic on Hypercube Clusters
Generated n-dimensional datasets using `generate_hypercube_clusters()`.  
For each dimension (2–6) and side length (10→1), the **Gap Statistic** estimated the number of clusters using K-means (`nstart = 20`, `iter.max = 50`).  
The method performs well at large separations but begins to underestimate clusters once side length ≈ 4.

---

## Task 2 — Spectral Clustering on Concentric Shells
Used `generate_shell_clusters()` to form 3D concentric shells (4 total) with Gaussian noise.  
Built adjacency matrices with fixed `d_threshold = 1`, computed normalized Laplacians, and clustered eigenvectors via K-means.  
Spectral clustering correctly identifies shells at large radii but merges them as radii fall below ≈ 5.

---

## Discussion
K-means fails when Euclidean distance between cluster centers approaches the scale of noise.  
Spectral clustering performs better for non-convex shapes but breaks down once shells overlap.  
Both methods depend strongly on geometric separability.

---

Run the entire workflow with:
```bash
make all
