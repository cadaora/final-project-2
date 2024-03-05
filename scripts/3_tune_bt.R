# Final Project 3_tune_bt ----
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

bt_spec <- boost_tree(mode = "regression",
                       min_n = tune(),
                       mtry = tune(),
                       learn_rate = tune()) %>%
  set_engine("xgboost")


# define workflows ----
bt_wflow <- workflow() %>%
  add_model(bt_spec) %>%
  add_recipe(song_rec2)

# hyperparameter tuning values ----
# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(bt_spec)

# change hyperparameter ranges
bt_params <- hardhat::extract_parameter_set_dials(bt_spec) %>%
  update(mtry = mtry(c(1,14))) %>%
  update(learn_rate = learn_rate(c(-0.4,0))) #values less than -1 caused errors

# build tuning grid
bt_grid <- grid_regular(bt_params, levels = 5)

library(doMC)
num_cores <- parallel::detectCores(logical = TRUE)
registerDoMC(cores = num_cores)

#set seed
set.seed(1234)
#fit model
bt_tuned <- bt_wflow %>%
  tune_grid(
    song_folds, 
    grid = bt_grid, 
    control = control_grid(save_workflow = TRUE)
  )

# write out results (fitted/trained workflows) ----
save(bt_tuned, file = here("results/bt_tuned.rda"))
