# Final Project 0b_data_cleaning ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(here)
library(knitr)
library(naniar)

#extract data
tracks <- read_csv("data/raw/tracks.csv", 
                   skip = 2, 
                   col_select = track_id:track_title,
                   n_max = 106574) %>%
  mutate(track_id = as.numeric(track_id)) %>%
  filter(!is.na(track_id) & !is.na(album_date_released))


echonest <- read_csv("data/raw/echonest.csv", 
                     skip = 2, 
                     col_select = track_id:song_hotttnesss) %>%
  mutate(track_id = as.numeric(track_id)) %>%
  filter(!is.na(track_id))

genres <- read_csv("data/raw/genres.csv")

#raw data missingness
tracks %>%
  select(track_id,album_date_released, artist_name, track_genre_top, track_genres,track_title) %>%
  miss_var_summary() %>%
  kable()

echonest %>%
  select(track_id:valence) %>%
  miss_var_summary() %>%
  kable()

#join datasets, convert to year, add new variables
songs <- tracks %>%
  right_join(echonest, by = join_by(track_id),
             suffix = c("", ".y"),) %>%
  mutate(album_date_released = mdy_hm(album_date_released),
         album_year = year(album_date_released)) %>%
  select(track_id,
         track_title,
         artist_name,
         album_year, 
         track_duration, 
         track_genres, 
         track_duration,
         acousticness,
         danceability,
         energy,
         instrumentalness,
         liveness,
         speechiness,
         tempo,
         valence) %>%
  filter(!is.na(album_year))

write_rds(songs, "data/songs.rds")
