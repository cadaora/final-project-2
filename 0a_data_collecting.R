# Final Project 0a_data_collecting ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(rhdf5)

#combine data
allfiles <- list.files(pattern = ".h5$", recursive = TRUE)

getmeta <- function(path){
  list <-h5read(path,"/metadata") 
  list[[5]]
}

#currently using 500 to save my poor computer

metadata <- allfiles %>%
  map(\(path) getmeta(path)) %>%
  list_rbind() %>%
  mutate(id = row_number())

