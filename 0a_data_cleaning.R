# Final Project 0b_data_cleaning ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(here)
library(knitr)
library(naniar)

# numbers
numbers <- as.character(0:9)

#get top genres
genres <- read_csv("data/raw/genres.csv") %>%
  mutate(top_level = as.character(top_level),
         genre_id = as.character(genre_id))
  
genre_key <- setNames(genres$top_level, genres$genre_id)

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



#raw data missingness
tracks %>%
  select(track_id,album_date_released, artist_name, track_genre_top, track_genres,track_title) %>%
  miss_var_summary() %>%
  kable()

echonest %>%
  select(track_id:valence) %>%
  miss_var_summary() %>%
  kable()

#tracks ensure that all NA track_genre_top are multigenre

tracks <- tracks %>%
  mutate(multi = grepl(",", track_genres)) %>%
  filter((is.na(track_genre_top) & multi == TRUE)| !is.na(track_genre_top))

#join datasets, convert to year, add new variables


songs <- tracks %>%
  right_join(echonest, by = join_by(track_id),
             suffix = c("", ".y"),) %>%
  mutate(album_date_released = mdy_hm(album_date_released),
         album_year = year(album_date_released)) %>%
  select(track_genre_top,
         track_title,
         album_title,
         album_type,
         artist_name,
         album_year, 
         track_duration, 
         track_duration,
         acousticness,
         danceability,
         energy,
         instrumentalness,
         liveness,
         speechiness,
         tempo,
         valence) %>%
  filter(!is.na(album_year)) %>%
  mutate(track_genre_top = str_replace_all(str_remove_all(track_genre_top, "[\\[\\]]"), genre_key),
         track_genre_top = factor(ifelse(is.na(track_genre_top), "Multi", track_genre_top)),
         track_genre_top = factor(track_genre_top),
         track_duration = as.numeric(track_duration),
         album_type = factor(album_type),
         track_char = str_length(track_title),
         album_char = str_length(album_title),
         artist_char = str_length(artist_name),
         track_title_number = grepl(paste(numbers, collapse = "|"), track_title)) %>%
  select(-track_title, -album_title, -artist_name)

write_rds(songs, "data/songs.rds")
