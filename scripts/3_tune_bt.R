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

lm_spec <- linear_reg() %>%
  set_mode("regression") %>%
  set_engine("lm")

# define workflows ----
lm_wflow <- workflow() %>%
  add_model(lm_spec) %>%
  add_recipe(song_rec1)

#fit model
lm_fit <- lm_wflow %>%
  fit_resamples(
    resamples = song_folds,
    control = control_resamples(save_workflow = TRUE)
  )

# write out results (fitted/trained workflows) ----
save(lm_fit, file = here("results/lm_fit.rda"))
