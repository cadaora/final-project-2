# Final Project 0a_data_collecting ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(rhdf5)

#extract metadata from h5 files
allfiles <- list.files(pattern = ".h5$", recursive = TRUE)

getmeta <- function(path){
  list <- h5read(path,"/metadata") 
  list[[5]]
}


metadata <- allfiles %>%
  map(\(path) getmeta(path)) %>%
  list_rbind() %>%
  mutate(id = row_number())

write_rds(metadata, "data/raw/metadata.rds")

h5read(allfiles[1],"/analysis")
