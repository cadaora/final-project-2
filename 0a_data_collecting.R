# Final Project 0a_data_collecting ----
# Stat 301-2

## load packages ----
library(tidyverse)

#extract data
tracks <- read_csv("data/raw/fma_metadata/tracks.csv")
write_rds(tracks, "data/raw/tracks.rds")

echonest <- read_csv("data/raw/fma_metadata/echonest.csv", skip = 2, col_select = track_id:song_hotttnesss)
write_rds(echonest, "data/raw/echonest.rds")
