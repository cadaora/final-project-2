# Final Project 3_tune_alt_alt_knn ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(tidymodels)
library(here)

# handle common conflicts
tidymodels_prefer()

#load folds
song_folds <-read_rds(here("data/song_folds.rds"))

# load pre-processing/feature engineering/recipe
load(here("results/song_rec_alt1.rda"))

# model specifications ----
alt_knn_spec <- nearest_neighbor(mode = "regression",
                              neighbors = tune()) %>%
  set_engine("kknn")

# define workflows ----
alt_knn_wflow <- workflow() %>%
  add_model(alt_knn_spec) %>%
  add_recipe(song_rec_alt1)
# hyperparameter tuning values ----
# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(alt_knn_spec)

# change hyperparameter ranges
alt_knn_params <- hardhat::extract_parameter_set_dials(alt_knn_spec)

# build tuning grid
alt_knn_grid <- grid_regular(alt_knn_params, levels = 5)

## fit to resample
#parallel processing
library(doMC)
num_cores <- parallel::detectCores(logical = TRUE)
registerDoMC(cores = num_cores)

# fit workflows/models ----
#set seed
set.seed(1234)
#fit tuned
alt_knn_tuned <- alt_knn_wflow %>% 
  tune_grid(
    song_folds, 
    grid = alt_knn_grid, 
    control = control_grid(save_workflow = TRUE)
  )
# write out results (fitted/trained workflows) ----
save(alt_knn_tuned, file = here("results/alt_knn_tuned.rda"))