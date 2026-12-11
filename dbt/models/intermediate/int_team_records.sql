with record as (
select 
    season_id,
    team_id,
    team_abbreviation,
    team_name,
    count(*) as games_played,
    sum(case 
        when wl = 'W' then 1 else 0
    end) as wins,
    sum(case
        when wl = 'L' then 1 else 0
    end) as losses
from {{ ref('stg_game_results') }}
group by 
    season_id,
    team_id,
    team_abbreviation,
    team_name
)

select 
    season_id,
    team_id,
    team_abbreviation,
    team_name,
    games_played,
    wins,
    losses,
    cast(wins as double) / games_played as win_pct,
    82 - games_played as games_remaining
from record
