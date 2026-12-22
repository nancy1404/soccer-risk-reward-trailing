library(StatsBombR)
library(dplyr)

# Premier League 2015/16 matches
comps <- FreeCompetitions()
pl <- comps %>% filter(competition_name == "Premier League", season_name == "2015/2016")
matches <- FreeMatches(pl)

# Load just ONE match
one <- matches[1, ]
ev <- free_allevents(MatchesDF = one, Parallel = FALSE)
ev <- allclean(ev)

dim(ev)
count(ev, type.name, sort = TRUE)

View(ev %>% filter(type.name == "Pass") %>%
       select(minute, second, team.name, player.name,
              location.x, location.y, pass.end_location.x, pass.end_location.y,
              pass.outcome.name))

ev %>% filter(type.name == "Pass") %>% count(pass.outcome.name)

goals <- ev %>%
  filter((type.name == "Shot" & shot.outcome.name == "Goal") |
           type.name == "Own Goal For") %>%
  select(minute, second, team.name, type.name, player.name)
goals

one %>% select(home_team.home_team_name, away_team.away_team_name,
               home_score, away_score)

ev %>% filter(type.name == "Own Goal Against") %>%
  select(minute, second, team.name, player.name)

goals <- goals %>% mutate(gt = minute * 60 + second)

passes <- ev %>%
  filter(type.name == "Pass") %>%
  mutate(t = minute * 60 + second)

# For each pass: goals scored BEFORE it by the passing team (gf) and the opponent (ga)
passes <- passes %>%
  rowwise() %>%
  mutate(gf = sum(goals$gt < t & goals$team.name == team.name),
         ga = sum(goals$gt < t & goals$team.name != team.name)) %>%
  ungroup() %>%
  mutate(gd = gf - ga,
         state = case_when(gd > 0 ~ "Leading", gd < 0 ~ "Trailing", TRUE ~ "Tied"))

count(passes, team.name, state)

ev %>%
  filter(!is.na(foul_committed.card.name) | !is.na(bad_behaviour.card.name)) %>%
  select(minute, team.name, player.name, foul_committed.card.name, bad_behaviour.card.name)




