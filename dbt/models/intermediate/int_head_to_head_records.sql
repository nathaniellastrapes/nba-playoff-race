select 
    season_id,
    team_id,
    team_name,
    opponent_team_id,
    opponent_team_name,
    count(*) as h2h_games_played,
    sum(case when wl = 'W' then 1 else 0 end) as h2h_wins,
    sum(case when wl = 'L' then 1 else 0 end) as h2h_losses
from {{ ref('int_team_games') }}
group by
    season_id,
    team_id,
    team_name,
    opponent_team_id,
    opponent_team_name
