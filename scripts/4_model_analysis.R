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
load(here("results/lasso_tuned.rda"))
load(here("results/ridge_tuned.rda"))
load(here("results/rf_tuned.rda"))
load(here("results/bt_tuned.rda"))
load(here("results/knn_tuned.rda"))
load(here("results/alt_lasso_tuned.rda"))
load(here("results/alt_ridge_tuned.rda"))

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

rmse_eval <- bind_rows(rmsecomp(null_fit, "null"),
          rmsecomp(lasso_tuned, "lasso"),
          rmsecomp(ridge_tuned, "ridge"),
          rmsecomp(alt_lasso_tuned, "alt_lasso"),
          rmsecomp(alt_ridge_tuned, "alt_ridge"),
          rmsecomp(rf_tuned, "rf"),
          rmsecomp(bt_tuned, "bt"),
          rmsecomp(knn_tuned, "knn")) 

##----tbl-eval-rmse----
rmse_eval %>%
  mutate(mutate(across(where(is.numeric), ~ round(.x, digits = 3)))) %>%
  kable(col.names = c("Model", "Mean", "Standard Error", "n"))

##----fig-eval-rmse----
rmse_eval %>%
  ggplot(model, )
