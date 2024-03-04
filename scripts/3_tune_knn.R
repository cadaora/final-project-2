# Final Project 3_tune_knn ----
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
load(here("results/song_rec1.rda"))

# model specifications ----
# mixture = 1 specifies knn; mixture = 0 for knn
knn_spec <- nearest_neighbor(mode = "regression",
                              neighbors = tune()) %>%
  set_engine("kknn")

# define workflows ----
knn_wflow <- workflow() %>%
  add_model(knn_spec) %>%
  add_recipe(song_rec1)
# hyperparameter tuning values ----
# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(knn_spec)

# change hyperparameter ranges
knn_params <- hardhat::extract_parameter_set_dials(knn_spec)

# build tuning grid
knn_grid <- grid_regular(knn_params, levels = 5)

## fit to resample
#parallel processing
library(doMC)
num_cores <- parallel::detectCores(logical = TRUE)
registerDoMC(cores = num_cores)

# fit workflows/models ----
#set seed
set.seed(1234)
#fit tuned
knn_tuned <- knn_wflow %>% 
  tune_grid(
    song_folds, 
    grid = knn_grid, 
    control = control_grid(save_workflow = TRUE)
  )
# write out results (fitted/trained workflows) ----
save(knn_tuned, file = here("results/knn_tuned.rda"))