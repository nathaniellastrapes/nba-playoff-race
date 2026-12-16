with team_games as (
select 
    t.season_id,
    t.game_date,
    t.game_id,
    t.team_id,
    t.team_abbreviation,
    t.team_name,
    t.points,
    o.team_id as opponent_team_id,
    o.team_abbreviation as opponent_team_abbreviation,
    o.team_name as opponent_team_name,
    o.points as opponent_points,
    t.points - o.points as point_differential,
    t.wl,
    t.retrieved_at
from {{ ref('stg_game_results') }} t
join {{ ref('stg_game_results') }} o
    on t.season_id = o.season_id
    and t.game_id = o.game_id
    and t.team_id != o.team_id
)

select 
    tg.season_id,
    tg.game_date,
    tg.game_id,
    tg.team_id,
    tg.team_abbreviation,
    tg.team_name,
    t.conference,
    t.division,
    tg.points,
    tg.opponent_team_id,
    tg.opponent_team_abbreviation,
    tg.opponent_team_name,
    o.conference as opponent_conference,
    o.division as opponent_division,
    tg.opponent_points,
    tg.point_differential,
    tg.wl,
    tg.retrieved_at
from team_games tg
join {{ ref('teams') }} t on tg.team_id = t.team_id
join {{ ref('teams') }} o on tg.opponent_team_id = o.team_id