# Final Project 4_model_analysis ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(tidymodels)
library(here)
library(knitr)
# handle common conflicts
tidymodels_prefer()

#load fits
load(here("results/null_fit.rda"))
load(here("results/lm_fit.rda"))

##----eval-rmse----
rmsecomp <- function(mod, name){
  show_best(
    mod,
    metric = "rmse"
  ) %>%
    slice(1) %>%
    mutate(model = name) %>%
    select(model, mean, std_err, n)
}

bind_rows(rmsecomp(null_fit, "null"),
          rmsecomp(lm_fit, "lm")) %>%
  kable()
