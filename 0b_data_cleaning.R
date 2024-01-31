# Final Project 0b_data_cleaning ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(here)

#import data from csv
tracks <- read_rds(here("data/raw/tracks.rds"))
echonest <- read_rds(here("data/raw/echonest.rds"))

#join datasets and convert to year
all_album_year <- tracks %>%
  right_join(echonest, by = join_by(track_id)) %>%
  mutate(album_date_released = mdy_hm(album_date_released),
         album_year = year(album_date_released)) %>%
  select(track_id, 
         album_year, 
         track_duration, 
         track_genres, 
         track_duration,
         acousticness,
         danceability,
         energy,
         instramentalness,
         liveness,
         speechiness,
         tempo,
         valence,
         
         )