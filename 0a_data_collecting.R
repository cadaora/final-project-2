# Final Project 0a_data_collecting ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(rhdf5)

#combine data
allfiles <- list.files(pattern = ".h5$", recursive = TRUE)
mydata <- allfiles %>%
  map(\(path)  h5read(path,"/metadata"))
