# Final Project 6_assess_final_model ----
# Stat 301-2

# load packages ----
library(tidyverse)
library(tidymodels)
library(here)

# handle common conflicts
tidymodels_prefer()

##----tbl-final-metrics----
#load rf fit
load(here("results/rf_fit.rda"))
#test data
song_test <- read_rds(here("data/song_test.rds"))


song_metrics <- metric_set(rmse, mae, mape, rsq)

song_test %>%
  bind_cols(predict(rf_fit, 
                    song_test)) %>%
  select(album_year,
         .pred) %>%
  song_metrics(truth = album_year, estimate = .pred) %>%
  kable(col.names = c("Metric", "Estimator", "Estimate"), digits = 4)
##----fig=final-pred---

final_pred <- song_test %>%
  bind_cols(predict(rf_fit, 
                    song_test)) %>%
  ggplot( aes(x = album_year, y = .pred)) + 
  geom_abline(lty = 2) + 
  geom_point(alpha = 0.5) + 
  labs(title = "Album Year: Predicted vs Truth", y = "Predicted Release Year", x = "Release Year") +
  coord_obs_pred() +
  theme_minimal()
ggsave(final_pred, file = "figures/final_pred.png", scale = 1.75)

##----fig-final-pred-zoom---
final_pred_zoom <- song_test %>%
  bind_cols(predict(rf_fit, 
                    song_test)) %>%
  ggplot(aes(x = album_year, y = .pred)) + 
  geom_abline(lty = 2) + 
  geom_point(alpha = 0.5) + 
  scale_x_continuous(limits = c(1990,2015)) +
  scale_y_continuous(limits = c(1990,2015)) +
  labs(title = "Album Year: Predicted vs Truth (1990-2015)", y = "Predicted Release Year", x = "Release Year") +
  coord_obs_pred() +
  theme_minimal()

ggsave(final_pred_zoom, file = "figures/final_pred_zoom.png", scale = 1.75)
