# Final Project 3_fit_baseline ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(tidymodels)
library(here)

# handle common conflicts
tidymodels_prefer()

#load folds
kc_folds <-read_rds(here("data/song_folds.rds"))

# load pre-processing/feature engineering/recipe
load(here("results/song_rec1.rda"))

# model specifications ----

# define workflows ----

# hyperparameter tuning values ----

# write out results (fitted/trained workflows) ----