# ============================================================
# BIOS611 Clustering — Minimal RStudio Environment with Spectral + Plotly
# ============================================================

FROM rocker/rstudio:latest

# ------------------------------------------------------------
# System dependencies for igraph, RSpectra, tidyverse, plotly
# ------------------------------------------------------------
RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libblas-dev \
    liblapack-dev \
    libgmp-dev \
    libglpk-dev \
    && rm -rf /var/lib/apt/lists/*

# ------------------------------------------------------------
# R packages (core + visualization)
# ------------------------------------------------------------
RUN R -e "install.packages(c( \
  'tidyverse', 'igraph', 'RSpectra', 'plotly', 'htmlwidgets', \
  'cluster', 'factoextra', 'GGally', 'ggcorrplot', 'kernlab' \
), repos='https://cloud.r-project.org/')"

# ------------------------------------------------------------
# Default working directory and RStudio startup path
# ------------------------------------------------------------
ENV HOME=/home/rstudio
WORKDIR /home/rstudio/project

RUN echo '\nif (interactive()) { p <- "/home/rstudio/project"; if (dir.exists(p)) setwd(p) }\n' >> /home/rstudio/.Rprofile \
 && chown rstudio:rstudio /home/rstudio/.Rprofile

RUN echo 'cd /home/rstudio/project' >> /home/rstudio/.bashrc \
 && chown rstudio:rstudio /home/rstudio/.bashrc

# ------------------------------------------------------------
# Usage
# ------------------------------------------------------------
# docker build -t bios611-clustering .
# docker run --rm -e PASSWORD=mysecret -p 8999:8787 \
#   -v "$(pwd)":/home/rstudio/project bios611-clustering
# Then open: http://localhost:8999  (user: rstudio / pass: mysecret)
