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
#kitchen sink: linear, knn, no one hot encoding
song_rec1 <- recipe(album_year ~ .,
                       data = song_train) %>%
  step_impute_knn(album_type) %>%
  step_dummy(all_nominal_predictors()) %>%
  step_normalize(all_numeric_predictors()) %>%
# avoid estimate is constant  
  step_nzv(all_predictors()) %>%
  step_lincomb(all_numeric_predictors())

# check recipe
# song_rec1 %>%
# prep() %>%
# bake(new_data = NULL) %>%
# View()

##----rec-2----
#kitchen sink: tree-based, one_hot encode
song_rec2 <- recipe(album_year ~ .,
                    data = song_train) %>%
  step_impute_knn(album_type) %>%
  step_dummy(all_nominal_predictors(), one_hot = TRUE) %>%
  step_normalize(all_numeric_predictors()) %>%
  # avoid estimate is constant  
  step_nzv(all_predictors()) %>%
  step_lincomb(all_numeric_predictors())

# check recipe
# song_rec2 %>%
#   prep() %>%
#   bake(new_data = NULL) %>%
#   View()

##----rec-alt-1----
#alternative recipe with genre interact and splines (linear, knn)
song_rec_alt1 <- recipe(album_year ~ .,
                    data = song_train) %>%
  step_impute_knn(album_type) %>%
  step_dummy(all_nominal_predictors(), one_hot = TRUE) %>%
  step_interact(~starts_with("track_genre_top"):acousticness) %>%
  step_ns(album_char, deg_free = 5) %>%
  step_ns(artist_char, deg_free = 5) %>%
  step_ns(instrumentalness, deg_free = 5) %>%
  step_normalize(all_numeric_predictors()) %>%
  step_nzv(all_predictors()) %>%
  step_lincomb(all_numeric_predictors())

# check recipe
# song_rec_alt1 %>%
#   prep() %>%
#   bake(new_data = NULL) %>%
#   View()

##----rec-alt-2----
#alternative recipe with splines (bt, rf)
song_rec_alt2 <- recipe(album_year ~ .,
                       data = song_train) %>%
  step_impute_knn(album_type) %>%
  step_dummy(all_nominal_predictors(), one_hot = TRUE) %>%
  step_ns(album_char, deg_free = 5) %>%
  step_ns(artist_char, deg_free = 5) %>%
  step_ns(instrumentalness, deg_free = 5) %>%
  step_normalize(all_numeric_predictors()) %>%
  step_nzv(all_predictors()) %>%
  step_lincomb(all_numeric_predictors())

# check recipe
# song_rec_alt2 %>%
#   prep() %>%
#   bake(new_data = NULL) %>%
#   View()
##----save-rec----
save(song_rec1, file = here("results/song_rec1.rda"))
save(song_rec1, file = here("results/song_rec2.rda"))
save(song_rec_alt1, file = here("results/song_rec_alt1.rda"))
save(song_rec_alt2, file = here("results/song_rec_alt2.rda"))
