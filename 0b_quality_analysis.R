# Final Project 0a_data_collecting ----
# Stat 301-2

## load packages ----
library(tidyverse)

#load songs data

songs <- read_rds("data/songs.rds")

# target variable analysis

songs %>%
  ggplot(aes(x = album_year)) +
  geom_density +
  xlim(c(1980,2020)) +
  labs(title = "Tracks by album year",
       x = "Album Year") +
  theme_minimal()

songs$album_year %>%
  summary()

##----after-missing----
songs %>%
  miss_var_summary() %>%
  kable()

## target variables distribution
histogram <- function(df, var) {
  ggplot(df, aes(x = var)) + geom_histogram()  
}

songs %>%
  select(where(is.numeric)) %>%

  
