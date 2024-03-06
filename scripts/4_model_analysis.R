# Final Project 4_model_analysis ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(tidymodels)
library(here)
library(knitr)
library(patchwork)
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
load(here("results/alt_bt_tuned.rda"))
load(here("results/alt_rf_tuned.rda"))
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
          rmsecomp(alt_knn_tuned, "alt_knn"),
          rmsecomp(rf_tuned, "rf"),
          rmsecomp(alt_rf_tuned, "alt_rf"),
          rmsecomp(bt_tuned, "bt"),
          rmsecomp(alt_bt_tuned, "alt_bt")) %>%
  mutate(mutate(across(where(is.numeric), ~ round(.x, digits = 3)))) %>%
  kable(col.names = c("Model", "Mean", "Standard Error", "n"))

##----tbl-linear-penalty----
best_pen_lm <- function(mod,name) { 
  show_best(
  mod,
  metric = "rmse"
) %>%
    slice(1) %>%
    mutate(model = name) %>%
    select(model, penalty)
}

bind_rows(best_pen_lm(lasso_tuned, "lasso"),
          best_pen_lm(alt_lasso_tuned, "alt_lasso"),
          best_pen_lm(ridge_tuned, "ridge"),
          best_pen_lm(alt_ridge_tuned, "alt_ridge")) %>%
  mutate(penalty = case_when(
    penalty == 0.0000000001 ~ "1e-10",
    penalty == 1 ~ "1",
    .default = "0.00205"
  )) %>%
  kable(col.names = c("Model", "Penalty"))
##----fig-ridge-penalty----
ridge_tune <- autoplot(ridge_tuned, metric = "rmse") +
  labs(title = "Ridge Tuning",
       y = "RMSE") +
  theme_minimal() 

alt_ridge_tune <- autoplot(alt_ridge_tuned, metric = "rmse") +
  labs(title = "Alternative Ridge Tuning",
       y = "RMSE") +
  theme_minimal() 

ggsave(ridge_tune, file = "figures/ridge_tune.png", scale = 2)
ggsave(alt_ridge_tune, file = "figures/alt_ridge_tune.png", scale = 2)
##----fig-lasso-penalty----
lasso_tune <- autoplot(lasso_tuned, metric = "rmse") +
  labs(title = "Lasso Tuning",
       y = "RMSE") +
  theme_minimal() 

alt_lasso_tune <- autoplot(alt_lasso_tuned, metric = "rmse") +
  labs(title = "Alternative Lasso Tuning",
       y = "RMSE") +
  theme_minimal() 

ggsave(lasso_tune, file = "figures/lasso_tune.png", scale = 2)
ggsave(alt_lasso_tune, file = "figures/alt_lasso_tune.png", scale = 2)
##----knn-n----
best_n_k   <- function(mod,name) { 
  show_best(
    mod,
    metric = "rmse"
  ) %>%
    slice(1) %>%
    mutate(model = name) %>%
    select(model, neighbors)
}

bind_rows(best_n_knn(knn_tuned, "knn"),
          best_n_knn(alt_knn_tuned, "alt_knn"))

##----fig-knn-tune----

knn_tune <- autoplot(knn_tuned, metric = "rmse") +
  labs(title = "KNN Tuning",
       y = "RMSE") +
  theme_minimal()

alt_knn_tune <- autoplot(alt_knn_tuned, metric = "rmse") +
  labs(title = "Alternative KNN Tuning",
       y = "RMSE") +
  theme_minimal()


ggsave(knn_tune, file = "figures/knn_tune.png", scale = 2)
ggsave(alt_knn_tune, file = "figures/alt_knn_tune.png", scale = 2)

##----tbl-tree----
best_tree <- function(mod,name) { 
  show_best(
    mod,
    metric = "rmse"
  ) %>%
    slice(1) %>%
    mutate(model = name, .before = mtry) %>%
    select(-.metric, -.estimator, -mean, -n, -std_err, -.config)
}

bind_rows(best_tree(rf_tuned, "rf"),
          best_tree(alt_rf_tuned, "alt_rf"),
          best_tree(bt_tuned, "bt"),
          best_tree(alt_bt_tuned, "alt_bt")) %>%
  kable(col.names = c("Model", "Random Predictors", "Minimal Node", "Learn Rate"))

##----fig-rf-tune----
rf_tune <- autoplot(rf_tuned, metric = "rmse") +
  labs(title = "Random Forest Tuning",
       y = "RMSE") +
  theme_minimal() +
  theme(legend.position = "bottom")
ggsave(rf_tune, file = "figures/rf_tune.png", scale = 1.2, width = 5)

##----fig-bt-tune----

bt_tune <- autoplot(bt_tuned, metric = "rmse")  +
  labs(title = "Boosted Tree Tuning",
       y = "RMSE") +
  theme_minimal() +
  theme(legend.position = "bottom")

ggsave(bt_tune, file = "figures/bt_tune.png", scale = 2.25)

##----fig-akt-rf-tune----
alt_rf_tune <- autoplot(alt_rf_tuned, metric = "rmse") +
  labs(title = "Alternative Random Forest Tuning",
       y = "RMSE") +
  theme_minimal() +
  theme(legend.position = "bottom")
ggsave(alt_rf_tune, file = "figures/alt_rf_tune.png", scale = 1.2, width = 5)

##----fig-alt_bt-tune----

alt_bt_tune <- autoplot(alt_bt_tuned, metric = "rmse")  +
  labs(title = "Alternative Boosted Tree Tuning",
       y = "RMSE") +
  theme_minimal() +
  theme(legend.position = "bottom")

ggsave(alt_bt_tune, file = "figures/alt_bt_tune.png", scale = 2.25)
