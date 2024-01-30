# Final Project 0a_data_collecting ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(rhdf5)

#extract and save metadata from h5 files
allfiles <- list.files(pattern = ".h5$", recursive = TRUE)

getmeta <- function(path){
  list <- h5read(path,"/metadata") 
  list[[5]]
}

getanalysis <- function(path){
  list <- h5read(path,"/analysis") 
  list[[14]]
}

getmusic <- function(path){
  list <- h5read(path,"/musicbrainz") 
  list
}

metadata <- allfiles %>%
  map(\(path) getmeta(path)) %>%
  list_rbind() %>%
  mutate(id = row_number())

write_rds(metadata, "data/raw/metadata.rds")

analysis <- allfiles %>%
  map(\(path) getanalysis(path)) %>%
  list_rbind() %>%
  mutate(id = row_number())

write_rds(metadata, "data/raw/metadata.rds")

musicbrainz <- allfiles  %>%
  map(\(path) getmusic(path)) %>%
  list_rbind() %>%
  mutate(id = row_number())

getmusic(allfiles[1])
