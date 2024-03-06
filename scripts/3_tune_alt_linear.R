# Final Project 3_tune_alt_linear ----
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
# mixture = 1 specifies lasso; mixture = 0 for alt_ridge
alt_lasso_spec <- 
  linear_reg(penalty = tune(), mixture = 1) %>% 
  set_engine("glmnet") %>% 
  set_mode("regression")

alt_ridge_spec <- 
  linear_reg(penalty = tune(), mixture = 0) %>% 
  set_engine("glmnet") %>% 
  set_mode("regression")
# define workflows ----
alt_lasso_wflow <- workflow() %>%
  add_model(alt_lasso_spec) %>%
  add_recipe(song_rec_alt1)

alt_ridge_wflow <- workflow() %>%
  add_model(alt_ridge_spec) %>%
  add_recipe(song_rec_alt1)
# hyperparameter tuning values ----
# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(alt_lasso_spec)
hardhat::extract_parameter_set_dials(alt_ridge_spec)
# change hyperparameter ranges
alt_lasso_params <- hardhat::extract_parameter_set_dials(alt_lasso_spec)  %>% 
  update(penalty = penalty(range = c(-10,-0.25)))

alt_ridge_params <- hardhat::extract_parameter_set_dials(alt_ridge_spec)
# build tuning grid
alt_lasso_grid <- grid_regular(alt_lasso_params, levels = 5)
  
alt_ridge_grid <- grid_regular(alt_ridge_params, levels = 5)
## fit to resample
#parallel processing
library(doMC)
num_cores <- parallel::detectCores(logical = TRUE)
registerDoMC(cores = num_cores)

# fit workflows/models ----
#set seed
set.seed(1234)
#fit tuned
alt_lasso_tuned <- alt_lasso_wflow %>% 
  tune_grid(
    song_folds, 
    grid = alt_lasso_grid, 
    control = control_grid(save_workflow = TRUE)
  )

alt_ridge_tuned <- alt_ridge_wflow %>% 
  tune_grid(
    song_folds, 
    grid = alt_ridge_grid, 
    control = control_grid(save_workflow = TRUE)
  )
# write out results (fitted/trained workflows) ----
save(alt_lasso_tuned, file = here("results/alt_lasso_tuned.rda"))
save(alt_ridge_tuned, file = here("results/alt_ridge_tuned.rda"))