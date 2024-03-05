# Final Project 2_recipes ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(tidymodels)
library(here)

# handle common conflicts
tidymodels_prefer()

## load training data 
song_train <- read_rds(here("data/song_train.rds"))

##----rec-1----
#linear and tree based, mode impute of album type
song_rec1 <- recipe(album_year ~ .,
                       data = song_train) %>%
  step_impute_mode(album_type) %>%
  step_dummy(all_nominal_predictors(), one_hot = TRUE) %>%
  step_normalize(all_numeric_predictors()) %>%
# avoid estimate is constant  
  step_nzv(all_predictors()) %>%
  step_lincomb(all_numeric_predictors())

# check recipe
song_rec1 %>%
prep() %>%
bake(new_data = NULL) %>%
View()

##----rec-2----
#knn, knn impute of album type
song_rec2 <- recipe(album_year ~ .,
                    data = song_train) %>%
  step_impute_mode(album_type) %>%
  step_dummy(all_nominal_predictors(), one_hot = TRUE) %>%
  step_normalize(all_numeric_predictors()) %>%
  step_nzv(all_predictors()) %>%
  step_lincomb(all_numeric_predictors())

# check recipe
song_rec2 %>%
  prep() %>%
  bake(new_data = NULL) %>%
  View()

##----rec-alt----
#alternative recipe with genre interact (lassoalt, ridgealt)
song_rec_alt <- recipe(album_year ~ .,
                    data = song_train) %>%
  step_impute_mode(album_type) %>%
  step_dummy(all_nominal_predictors(), one_hot = TRUE) %>%
  step_interact(~starts_with("track_genre_top"):c(track_duration, valence, energy)) %>%
  step_interact(~starts_with("track_genre_top"):c(acousticness, danceability)) %>%
  step_interact(~starts_with("track_genre_top"):c(instrumentalness, liveness)) %>%
  step_interact(~starts_with("track_genre_top"):c(speechiness, tempo)) %>%
  step_normalize(all_numeric_predictors()) %>%
  step_nzv(all_predictors()) %>%
  step_lincomb(all_numeric_predictors())

# check recipe
song_rec_alt %>%
  prep() %>%
  bake(new_data = NULL) %>%
  View()
##----save-rec----
save(song_rec1, file = here("results/song_rec1.rda"))
save(song_rec2, file = here("results/song_rec2.rda"))
save(song_rec_alt, file = here("results/song_rec_alt.rda"))
