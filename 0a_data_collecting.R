# Final Project 0a_data_collecting ----
# Stat 301-2

## load packages ----
library(tidyverse)

#extract data
tracks <- read_csv("data/raw/fma_metadata/tracks.csv", 
                   skip = 2, 
                   col_select = track_id:track_title,
                   n_max = 106574) %>%
  mutate(track_id = as.numeric(track_id)) %>%
  filter(!is.na(track_id) & !is.na(album_date_released))
  
write_rds(tracks, "data/raw/tracks.rds")

echonest <- read_csv("data/raw/fma_metadata/echonest.csv", 
                     skip = 2, 
                     col_select = track_id:song_hotttnesss) %>%
                       mutate(track_id = as.numeric(track_id)) %>%
                       filter(!is.na(track_id))
write_rds(echonest, "data/raw/echonest.rds")
