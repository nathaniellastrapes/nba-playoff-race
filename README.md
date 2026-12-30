# NBA Playoff Race

An analytics engineering project that turns NBA regular-season game results into conference standings and playoff and play-in magic numbers. The Streamlit dashboard lets viewers switch between East and West and see when the underlying NBA data was retrieved.

## Data and architecture

```mermaid
flowchart LR
    A["NBA game results via nba_api"] --> B["Python ingestion"]
    B --> C["S3 Parquet"]
    C --> D["Athena external table"]
    D --> E["dbt staging and intermediate views"]
    F["dbt teams seed"] --> E
    E --> G["fct_magic_numbers table in Athena"]
    G --> H["Streamlit dashboard"]
```

| Layer | What it does |
| --- | --- |
| [Ingestion](ingestion/src/run_pipeline.py) | Fetches the configured regular season, records the retrieval time in UTC, and uploads both the current Parquet file and a dated snapshot to S3. |
| [Staging](dbt/models/staging/stg_game_results.sql) | Reads the Athena source, standardizes names and types, and keeps one row per team per game. |
| [Intermediate](dbt/models/intermediate) | Pairs teams with their opponents, aggregates season records, and ranks teams by win percentage within each conference and division. The [teams seed](dbt/seeds/teams.csv) supplies conference and division assignments. |
| [Serving mart](dbt/models/marts/fct_magic_numbers.sql) | Materializes one row per team per season with standings, games remaining, both magic numbers, and the source retrieval timestamp. |
| [Dashboard](streamlit/app.py) | Reads the serving mart through Athena and caches the results for one hour. The refresh caption shows the source retrieval time. |

## How to read the magic numbers

The model calculates each opponent's maximum possible wins as **current wins + games remaining**. Within the same season and conference, it excludes the team being evaluated and sorts the remaining opponents by that maximum.

- **Playoffs (top six).** Use the sixth opponent in that ordering as the cutoff.
- **Play-in or better (top ten).** Use the tenth opponent as the cutoff.

The magic number is `max(0, cutoff opponent's maximum wins + 1 − current team wins)`. For example, if the relevant opponent can reach 48 wins and the team has 44, the magic number is 5. The extra win puts the team ahead outright. As opponents lose, their maximum possible wins fall and the number can decrease.

This is a conservative model. It assumes an 82-game season, treats opponents' maximum wins independently, and leaves official NBA tiebreakers out of both standings and clinching calculations. A number of `0` means the team has cleared the modeled cutoff. A number above games remaining means the team needs help from other results to clear that cutoff.

## Getting started

Use Python 3.14 and AWS credentials with access to your S3 bucket, Athena, and Glue Data Catalog. The AWS resources are provisioned separately. For your own environment, point [ingestion configuration](ingestion/src/config.py) and [dashboard configuration](streamlit/src/config.py) at your resources, register the Parquet schema as an Athena external table over the current-data prefix `team_games/current/`, and align the [dbt source definition](dbt/models/staging/_sources.yml) with that table. Configure a local dbt profile named `nba_playoff_race` for your Athena environment.

From the repository root, set up the environment:

```bash
python3.14 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

With AWS credentials available, run each step in order:

```bash
(cd ingestion && python -m src.run_pipeline)
(cd dbt && dbt deps && dbt build)
(cd streamlit && python -m streamlit run app.py)
```

`dbt build` loads the seed, creates the models, and runs the project's data tests. Existing checks cover upstream grain and required fields, plus the rule that the playoff magic number must be at least as large as the play-in magic number. To explore model descriptions and lineage locally, run `dbt docs generate` and `dbt docs serve` from the `dbt/` directory.

## Current status

The dashboard is deployed on Streamlit Community Cloud https://nba-playoff-race.streamlit.app/. Data refreshes run manually through ingestion and dbt. The next delivery change is to publish a validated CSV after a successful dbt build so the dashboard can serve a file without querying Athena. Scheduling the refresh is a follow-up.
