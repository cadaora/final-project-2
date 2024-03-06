# Final Project 3_tune_alt_rf ----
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
load(here("results/song_rec_alt2.rda"))

# model specifications ----
alt_rf_spec <- 
  rand_forest(
    mode = "regression",
    trees = 1000,
    min_n = tune(),
    mtry = tune()
  ) |> 
  set_engine("ranger")

# define workflows ----
alt_rf_wflow <- workflow() %>%
  add_model(alt_rf_spec) %>%
  add_recipe(song_rec_alt2)

# hyperparameter tuning values ----
# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(alt_rf_spec)

# change hyperparameter ranges
alt_rf_params <- hardhat::extract_parameter_set_dials(alt_rf_spec) %>% 
  update(mtry = mtry(c(1, 14)))

# build tuning grid
alt_rf_grid <- grid_regular(alt_rf_params, levels = 5)

## fit to resample
#parallel processing
library(doMC)
num_cores <- parallel::detectCores(logical = TRUE)
registerDoMC(cores = num_cores)

# fit workflows/models ----
#set seed
set.seed(1234)
#fit tuned
alt_rf_tuned <- alt_rf_wflow %>% 
  tune_grid(
    song_folds, 
    grid = alt_rf_grid, 
    control = control_grid(save_workflow = TRUE)
  )
# write out results (fitted/trained workflows) ----
save(alt_rf_tuned, file = here("results/alt_rf_tuned.rda"))