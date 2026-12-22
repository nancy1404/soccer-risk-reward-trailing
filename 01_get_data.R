# 01_get_data.R
# Download StatsBomb open data for Premier League 2015/16 and save it.
# Run this ONCE. The analysis reads the saved files.

library(StatsBombR)
library(dplyr)
library(purrr)

dir.create("data", showWarnings = FALSE)
dir.create("data/chunks", showWarnings = FALSE)

# 1. Matches -----------------------------------------------------------
comps <- FreeCompetitions()
pl <- comps %>% filter(competition_name == "Premier League", season_name == "2015/2016")
matches <- FreeMatches(pl)
nrow(matches)                        # should be 380
saveRDS(matches, "data/matches.rds")

# 2. Columns we keep ---------------------------------------------------
keep_cols <- c("id", "match_id", "period", "minute", "second", "possession",
               "type.name", "team.name", "player.name", "play_pattern.name",
               "location.x", "location.y", "under_pressure",
               "pass.length", "pass.angle", "pass.end_location.x", "pass.end_location.y",
               "pass.type.name", "pass.outcome.name", "pass.height.name",
               "pass.body_part.name", "pass.cross", "pass.switch", "pass.through_ball",
               "shot.type.name", "shot.outcome.name", "shot.statsbomb_xg",
               "foul_committed.card.name", "bad_behaviour.card.name")

# 3. Download and clean 50 matches at a time ---------------------------
chunks <- split(matches, ceiling(seq_len(nrow(matches)) / 50))
for (i in seq_along(chunks)) {
  f <- sprintf("data/chunks/chunk_%02d.rds", i)
  if (file.exists(f)) next           # skip chunks that are already done
  ev <- free_allevents(MatchesDF = chunks[[i]], Parallel = FALSE)
  ev <- allclean(ev) %>% select(any_of(keep_cols))
  saveRDS(ev, f)
  rm(ev); gc()
  message("Finished chunk ", i, " of ", length(chunks))
}

# 4. Combine into one file ---------------------------------------------
events <- list.files("data/chunks", full.names = TRUE) %>% map_dfr(readRDS)
saveRDS(events, "data/events_pl1516.rds")

n_distinct(events$match_id)          # should be 380
nrow(events)