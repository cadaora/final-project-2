# Final Project 3_fit_baseline ----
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
null_spec <- null_model() %>%
  set_engine("parsnip") %>%
  set_mode("regression")

# define workflows ----
null_wflow <- workflow() %>%
  add_model(null_spec) %>%
  add_recipe(song_rec1)

# fit model ----
null_fit <- null_wflow %>%
  fit_resamples(
    resamples = song_folds,
    control = control_resamples(save_workflow = TRUE)
  )
# write out results (fitted/trained workflows) ----
save(null_fit, file = here("exercise_1/results/null_fit.rda"))
save(baseline_fit, file = here("exercise_1/results/baseline_fit.rda"))
