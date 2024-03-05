# Final Project 5_fit_final_model ----
# Stat 301-2

# load packages ----
library(tidyverse)
library(tidymodels)
library(here)

# handle common conflicts
tidymodels_prefer()

#load recipe
load(here("results/song_rec1.rda"))

#load training data
load(here("data/song_train.rda"))

#load rf tuned
load(here("results/rf_tuned.rda"))

#finalize workflow ----
final_wflow <- rf_tuned |> 
  extract_workflow(rf_tuned) |>  
  finalize_workflow(select_best(rf_tuned, metric = "rmse"))

# train final model ----
# set seed
set.seed(1337)
rf_fit <- fit(rf_wflow, song_train)

##---- write out results (fitted/trained workflows) ----
save(rf_fit, file = here("results/rf_fit.rda"))
