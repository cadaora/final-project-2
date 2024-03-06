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
##----knn-n----
best_n_lm <- function(mod,name) { 
  show_best(
    mod,
    metric = "rmse"
  ) %>%
    slice(1) %>%
    mutate(model = name) %>%
    select(model, neighbors)
}

bind_rows(best_n_lm(knn_tuned, "knn"),
          best_n_lm(alt_knn_tuned, "alt_knn"))

##----fig-knn-tune----

plot1 <- autoplot(knn_tuned, metric = "rmse") +
  labs(title = "KNN",
       y = "RMSE") +
  scale_y_continuous(limits = c(4.1, 5.4)) +
  theme_minimal()

plot2 <- autoplot(alt_knn_tuned, metric = "rmse") +
  labs(title = "Alternative KNN",
       y = NULL) +
  scale_y_continuous(limits = c(4.1, 5.4)) +
  theme_minimal() +
  theme(axis.text.y = element_blank())


ggsave(plot1 + plot2, file = "figures/knn_tune.png", scale = 2)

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
  theme_minimal() +
  theme(legend.position = "bottom")

ggsave(bt_tune, file = "figures/bt_tune.png", scale = 2.25)
