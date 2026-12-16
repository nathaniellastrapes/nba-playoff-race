with team_records as (
select 
    r.season_id,
    r.team_id,
    r.team_abbreviation,
    r.team_name,
    r.games_played,
    r.wins,
    r.losses,
    r.win_pct,
    r.games_remaining,
    t.conference,
    t.division,
    r.retrieved_at
from {{ ref('int_team_records') }}  r
join {{ ref('teams') }} t on r.team_id = t.team_id 
)

select 
    *,
    rank() over (partition by season_id, division order by win_pct desc) as initial_division_rank,
    rank() over (partition by season_id, conference order by win_pct desc) as initial_conference_rank
from team_records