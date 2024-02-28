# Final Project 0a_data_collecting ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(naniar)
library(knitr)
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

## predictor variables analysis


numerics <- songs %>%
  select(where(is.numeric))

factors <- songs %>%
  select(!where(is.numeric))

df1 <- numerics %>%
  gather(key="var", value = "value")

df2 <- factors %>%
  gather(key="var", value = "value")

ggplot(df1, aes(x = value)) +
  geom_density() +
  facet_wrap(~var, scales = "free") +
  theme_bw()

ggplot(df2, aes(x = value)) +
  geom_bar() +
  facet_wrap(~var, scales = "free", ncol = 1) +
  theme_bw() +
  scale_x_discrete(guide = guide_axis(n.dodge=2))
