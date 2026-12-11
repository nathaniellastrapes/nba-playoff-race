select 
    season_id,
    team_id,
    team_abbreviation,
    team_name,
    game_id,
    cast(game_date as date) as game_date,
    pts as points,
    upper(wl) as wl
from {{ source('nba_playoff_race', 'raw_game_results') }}