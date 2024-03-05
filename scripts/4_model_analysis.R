# Final Project 4_model_analysis ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(tidymodels)
library(here)
library(knitr)
# handle common conflicts
tidymodels_prefer()

##----load-fits----
load(here("results/null_fit.rda"))
load(here("results/lasso_tuned.rda"))
load(here("results/ridge_tuned.rda"))
load(here("results/rf_tuned.rda"))
load(here("results/bt_tuned.rda"))
load(here("results/knn_tuned.rda"))
load(here("results/alt_lasso_tuned.rda"))
load(here("results/alt_ridge_tuned.rda"))
load(here("results/alt_knn_tuned.rda"))
##----tbl-eval-rmse----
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
          rmsecomp(lasso_tuned, "lasso"),
          rmsecomp(alt_lasso_tuned, "alt_lasso"),
          rmsecomp(ridge_tuned, "ridge"),
          rmsecomp(alt_ridge_tuned, "alt_ridge"),
          rmsecomp(knn_tuned, "knn"),
          rmsecomp(alt_ridge_tuned, "alt_knn"),
          rmsecomp(rf_tuned, "rf"),
          rmsecomp(bt_tuned, "bt")) %>%
  mutate(mutate(across(where(is.numeric), ~ round(.x, digits = 3)))) %>%
  kable(col.names = c("Model", "Mean", "Standard Error", "n"))

##----fig-rf-tune----
rf_tune <- autoplot(rf_tuned, metric = "rmse") +
  labs(title = "Random Forest Tuning",
       y = "RMSE") +
  theme_minimal() +
  theme(legend.position = "bottom")
ggsave(rf_tune, file = "figures/rf_tune.png", scale = 1.2, width = 5)

##----fig-bt-tune----

bt_tune <- autoplot(bt_tuned, metric = "rmse")  +
  labs(title = "Random Forest Tuning",
       y = "RMSE") +
  theme(legend.position = "bottom")
ggsave(bt_tune, file = "figures/bt_tune.png", scale = 2.5)
