# Risk and Reward When Trailing

Do soccer teams that are trailing take riskier passes, and does the risk pay off?
A follow-up to a MAN 372T (Sports Analytics) group project, re-tested on the
2015/16 Premier League with StatsBomb open data.

**Paper:** [Kwak_2026_Risk_Reward_Trailing.pdf](Kwak_2026_Risk_Reward_Trailing.pdf)

## Key findings

- **Outcome leakage in the original risk model.** It used the recorded end location
  of failed passes, which is where the ball was intercepted. A model that uses only
  pre-pass information (cross-fitted XGBoost) did better on held-out matches
  (AUC 0.876 vs 0.866 for the original logistic model).
- **Trailing teams do not gamble more.** At half time they pass with less risk than
  tied teams, and their risk does not rise significantly faster late in matches.
- **They aim higher.** Their passes gain more Expected Threat (xT) late in matches,
  and their riskiest passes lose almost no expected value relative to moderately
  risky ones (0.7% vs 43% when tied; difference 43 points, 95% CI 10 to 74).
- **Leading teams' late rise in risk** is concentrated in long balls played from
  deeper in their own half: game management rather than gambling.

## Methods

- **Data:** StatsBomb open data, Premier League 2015/16 (380 matches, 327,928 open-play passes)
- **Risk:** 1 - P(pass completed); XGBoost on pre-pass features, match-level train/test
  split, 5-fold cross-validation by match, cross-fitted predictions
- **Reward:** Expected Threat on a 16 x 12 grid (Markov chain over pitch zones)
- **Inference:** team fixed effects, standard errors clustered by match,
  cluster-robust Wald tests, match bootstrap

## Repository

| File | Purpose |
|---|---|
| `01_get_data.R` | Downloads and saves the event data (run once) |
| `analysis.Rmd` | Full analysis: game state, risk models, xT, regressions, bootstrap |
| `00_explore_one_match.R` | Exploration of a single match |
| `figures/` | Figures used in the paper |
| `renv.lock` | Package versions |
| `original_project/` | Original group project: slides, abstract, and code (Fall 2026) |

## Reproduce

```r
renv::restore()                     # install the same package versions
source("01_get_data.R")             # download data into data/ (10-30 min)
rmarkdown::render("analysis.Rmd")   # run the analysis
```

## Data

Event data from [StatsBomb open data](https://github.com/statsbomb/open-data).
The data are not included in this repository.

## Acknowledgments

Builds on a MAN 372T group project (Fall 2026) with Kellen Clark, Chloe Fisher,
Angela Stables and Moksh Patel, with feedback from Prof. Benjamin Alamar.