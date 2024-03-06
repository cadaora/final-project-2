# Final Project 0a_data_collecting ----
# Stat 301-2

## load packages ----
library(tidyverse)
library(knitr)
library(splines)
#load songs data

songs <- read_rds("data/songs.rds")

song_train <- read_rds("data/song_train.rds")

# target variable analysis
##----target-distribution----
year_dist<- songs %>%
  ggplot(aes(x = album_year)) +
  geom_density() +
  xlim(c(1980,2015)) +
  labs(title = "Tracks by Album Year of Release",
       x = "Album Year",
       y = "Density") +
  theme_light()

ggsave(year_dist, file = here("figures/year_dist.png"), height = 4)

##----target-summary----
songs$album_year %>%
  summary() %>%

##----tbl-skim-fact----

skimr::skim_without_charts(songs) %>%
  filter(skim_type == "factor") %>%
  select(skim_variable, n_missing, factor.n_unique, factor.top_counts) %>%
  kable(col.names = c("Variable", "# Missing", "Unique Levels", "Top Counts"))

##----tbl-skim-num----

skimr::skim_without_charts(songs) %>%
  filter(skim_type == "numeric") %>%
  select(skim_variable, n_missing, numeric.mean, numeric.sd, 
         numeric.p0, numeric.p25, numeric.p50, numeric.p75, numeric.p100) %>%
  mutate(mutate(across(where(is.numeric), ~ round(.x, digits = 2)))) %>%
  kable(col.names = c("Variable", "# Missing", "Mean", "SD", "Min", "P25", "Median", "P75", "Max"))

##----num-pred-analysis----

numerics <- song_train %>%
  select(where(is.numeric))

df1 <- numerics %>%
  gather(-album_year, key="var", value = "value")

num_spline <- ggplot(df1, aes(y = album_year, x = value)) +
  geom_point(alpha = 0.1) +
  geom_smooth(
    method = "lm",
    formula = y ~ ns(x, df = 5),
    se = FALSE,
    color = "red"
  ) +
  geom_smooth(method = "lm",
              se = FALSE) +

  ylim(c(1980,2015)) +
  facet_wrap(~var, scales = "free") +
  theme_bw() +
  labs(title = "Numeric Variables and Album Year Spline vs Linear",
       y = "Album Year",
       x = NULL)

ggsave(num_spline, file = here("figures/num_spline.png"), scale = 2)
##----fact-pred-analysis----
factors <- song_train %>%
  select(!where(is.numeric))

df2 <- factors %>%
  gather(key="var", value = "value")

fact_count <- ggplot(df2, aes(x = value)) +
  geom_bar() +
  facet_wrap(~var, scales = "free", ncol = 1) +
  theme_bw() +
  scale_x_discrete(guide = guide_axis(n.dodge=2)) +
  scale_y_continuous(guide = guide_axis(check.overlap = TRUE)) +
  labs(title = "Factor Variables Count",
       x = NULL,
       y = "Count")
ggsave(fact_count, file = here("figures/fact_count.png"))

##----genre-distributions----
genre_num <- song_train %>%
  select(where(is.numeric), track_genre_top)

df3 <- genre_num %>%
  gather(-track_genre_top, key="var", value = "value")

num_genre <- ggplot(df3, aes(x = value, fill = track_genre_top)) +
  geom_density() +
  facet_wrap(~var, scales = "free") +
  theme_bw()

##----genre-year-nums----
acoustic_year_genre <- song_train %>%
  group_by(album_year, track_genre_top) %>%
  summarize(track_duration = mean(track_duration),
             acousticness = mean(acousticness),
             danceability = mean(danceability),
             energy = mean(energy),
             liveness = mean(liveness),
             speechiness = mean(speechiness),
             tempo = mean(tempo),
             valence = mean(valence),
             track_char = mean(track_char)) %>%
  ggplot(aes(album_year, acousticness)) +
  geom_line() +
  scale_x_continuous(limits = c(1995,2015)) +
  facet_wrap(~track_genre_top) +
  labs(title = "Acousticness Over Time by Genre",
       x = "Album Year",
       y = "Acousticness")

ggsave(acoustic_year_genre, file = "figures/acoustic_year_genre.png", height = 6,width = 10)
