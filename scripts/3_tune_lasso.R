# Final Project 3_tune_lasso ----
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
# mixture = 1 specifies lasso; mixture = 0 for ridge
lasso_spec <- 
  linear_reg(penalty = tune(), mixture = 1) %>% 
  set_engine("glmnet") %>% 
  set_mode("regression")

# define workflows ----
lasso_wflow <- workflow() %>%
  add_model(lasso_spec) %>%
  add_recipe(song_rec1)
# hyperparameter tuning values ----
# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(lasso_spec)

# change hyperparameter ranges
lasso_params <- hardhat::extract_parameter_set_dials(lasso_spec)  %>% 
  update(penalty = penalty(range = c(-10,-0.25)))

# build tuning grid
lasso_grid <- grid_regular(lasso_params, levels = 5)
  

## fit to resample
#parallel processing
library(doMC)
num_cores <- parallel::detectCores(logical = TRUE)
registerDoMC(cores = num_cores)

# fit workflows/models ----
#set seed
set.seed(1234)
#fit tuned
lasso_tuned <- lasso_wflow %>% 
  tune_grid(
    song_folds, 
    grid = lasso_grid, 
    control = control_grid(save_workflow = TRUE)
  )
# write out results (fitted/trained workflows) ----
save(lasso_tuned, file = here("results/lasso_tuned.rda"))