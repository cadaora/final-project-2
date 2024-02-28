# Final Project 1_initial_setup ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(tidymodels)
library(here)
library(knitr)

# handle common conflicts
tidymodels_prefer()

#load dataset
songs <- read_rds("data/songs.rds")


# splits
#set seed
set.seed(1234)

#make splits
song_split <- songs %>%
  initial_split(prop = 0.75,
                strata = album_year)

song_train <- song_split %>% 
  training()
song_test <- song_split %>% 
  testing()

#folds
#set seed
set.seed(1234)
song_folds <- vfold_cv(song_train, 
                      v = 10, 
                      repeats = 5, 
                      strata = album_year)

## ---- save as files --------
write_rds(song_split, "data/song_split.rds")
write_rds(song_train, "data/song_train.rds")
write_rds(song_test, "data/song_test.rds")
write_rds(song_folds, "data/song_folds.rds")
