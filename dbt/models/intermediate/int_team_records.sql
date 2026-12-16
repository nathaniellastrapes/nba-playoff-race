with wins_and_losses as (
select 
    season_id,
    team_id,
    team_abbreviation,
    team_name,
    count(*) as games_played,
    sum(case when wl = 'W' then 1 else 0 end) as wins,
    sum(case when wl = 'L' then 1 else 0 end) as losses,
    sum(case when conference = opponent_conference and wl = 'W' then 1 else 0 end) as conference_wins,
    sum(case when conference = opponent_conference and wl = 'L' then 1 else 0 end) as conference_losses,
    sum(case when division = opponent_division and wl = 'W' then 1 else 0 end) as division_wins,
    sum(case when division = opponent_division and wl = 'L' then 1 else 0 end) as division_losses,
    sum(point_differential) as point_differential,
    max(retrieved_at) as retrieved_at
from {{ ref('int_team_games') }}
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
    82 - games_played as games_remaining,
    wins,
    losses,
    cast(wins as double) / games_played as win_pct,
    conference_wins,
    conference_losses,
    cast(conference_wins as double) / nullif(conference_wins + conference_losses, 0) as conference_win_pct,
    division_wins,
    division_losses,
    cast(division_wins as double) / nullif(division_wins + division_losses, 0) as division_win_pct,
    point_differential,
    retrieved_at
from wins_and_losses