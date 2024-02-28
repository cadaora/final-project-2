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
#linear, mode impute of album type
song_rec1 <- recipe(album_year ~ .,
                  data = song_train) %>%
  step_impute_mode(album_type) %>%
  step_center(all_numeric_predictors()) %>%
  step_scale(all_numeric_predictors()) %>%
  step_zv(all_predictors()) %>%
  step_dummy(all_nominal_predictors(), one_hot = TRUE) %>%
  step_dummy(all_logical_predictors(), one_hot = TRUE)

# check recipe
song_rec1 %>%
prep() %>%
bake(new_data = NULL) %>%
View()

##----rec-2----
#knn, knn impute of album type
song_rec2 <- recipe(album_year ~ .,
                    data = song_train) %>%
  step_impute_knn(album_type) %>%
  step_center(all_numeric_predictors()) %>%
  step_scale(all_numeric_predictors()) %>%
  step_zv(all_predictors()) %>%
  step_dummy(all_nominal_predictors(), one_hot = TRUE) %>%
  step_dummy(all_logical_predictors(), one_hot = TRUE)

# check recipe
song_rec2 %>%
  prep() %>%
  bake(new_data = NULL) %>%
  View()

##----save-rec----
save(song_rec1, file = here("results/song_rec1.rda"))
save(song_rec2, file = here("results/song_rec2.rda"))
