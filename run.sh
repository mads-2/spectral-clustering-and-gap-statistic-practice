#!/bin/bash
docker run --rm -e PASSWORD=mysecret -p 8999:8787 \
  -v "$(pwd)":/home/rstudio/project \
  bios611-clustering
