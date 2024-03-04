# Final Project 3_tune_ridge ----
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
# mixture = 1 specifies ridge; mixture = 0 for ridge
ridge_spec <- 
  linear_reg(penalty = tune(), mixture = 0) %>% 
  set_engine("glmnet") %>% 
  set_mode("regression")
# define workflows ----
ridge_wflow <- workflow() %>%
  add_model(ridge_spec) %>%
  add_recipe(song_rec1)
# hyperparameter tuning values ----
# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(ridge_spec)

# change hyperparameter ranges
ridge_params <- hardhat::extract_parameter_set_dials(ridge_spec)

# build tuning grid
ridge_grid <- grid_regular(ridge_params, levels = 5)

## fit to resample
#parallel processing
library(doMC)
num_cores <- parallel::detectCores(logical = TRUE)
registerDoMC(cores = num_cores)

# fit workflows/models ----
#set seed
set.seed(1234)
#fit tuned
ridge_tuned <- ridge_wflow %>% 
  tune_grid(
    song_folds, 
    grid = ridge_grid, 
    control = control_grid(save_workflow = TRUE)
  )
# write out results (fitted/trained workflows) ----
save(ridge_tuned, file = here("results/ridge_tuned.rda"))