# Final Project 3_tune_rf ----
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
load(here("results/song_rec2.rda"))

# model specifications ----
# mixture = 1 specifies rf; mixture = 0 for rf
rf_spec <- 
  rand_forest(
    mode = "regression",
    trees = 1000,
    min_n = tune(),
    mtry = tune()
  ) |> 
  set_engine("ranger")

# define workflows ----
rf_wflow <- workflow() %>%
  add_model(rf_spec) %>%
  add_recipe(song_rec2)

# hyperparameter tuning values ----
# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(rf_spec)

# change hyperparameter ranges
rf_params <- hardhat::extract_parameter_set_dials(rf_spec) %>% 
  update(mtry = mtry(c(1, 14))) 

# build tuning grid
rf_grid <- grid_regular(rf_params, levels = 5)

## fit to resample
#parallel processing
library(doMC)
num_cores <- parallel::detectCores(logical = TRUE)
registerDoMC(cores = num_cores)

# fit workflows/models ----
#set seed
set.seed(1234)
#fit tuned
rf_tuned <- rf_wflow %>% 
  tune_grid(
    song_folds, 
    grid = rf_grid, 
    control = control_grid(save_workflow = TRUE)
  )
# write out results (fitted/trained workflows) ----
save(rf_tuned, file = here("results/rf_tuned.rda"))