with initial_standings as (
select 
    *,
    wins + games_remaining as max_wins
from {{ ref('int_initial_standings') }}
),

opponent_rankings as (
select 
    t.season_id,
    t.conference,
    t.team_id,
    t.team_name,
    t.wins,
    t.max_wins,
    t.games_remaining,
    o.team_id as opponent_team_id,
    o.team_name as opponent_team_name,
    o.max_wins as opponent_max_wins,
    row_number() over (partition by t.season_id, t.team_id order by o.max_wins desc, o.team_id) as max_wins_rank
from initial_standings t
join initial_standings o 
    on t.season_id = o.season_id
    and t.team_id != o.team_id
    and t.conference = o.conference
),

playoff_number as (
select 
    *,
    greatest(0, opponent_max_wins + 1 - wins) as playoff_magic_number
from opponent_rankings
where max_wins_rank = 6
),

playin_number as (
select 
    *,
    greatest(0, opponent_max_wins + 1 - wins) as playin_magic_number
from opponent_rankings
where max_wins_rank = 10
)

select 
    s.season_id,
    s.conference,
    s.team_id,
    s.team_abbreviation,
    s.team_name,
    s.games_remaining,
    s.wins,
    s.losses,
    s.win_pct,
    s.initial_conference_rank,
    po.playoff_magic_number,
    pi.playin_magic_number,
    s.retrieved_at
from initial_standings s
join playoff_number po
    on s.season_id = po.season_id
    and s.team_id = po.team_id
join playin_number pi
    on s.season_id = pi.season_id
    and s.team_id = pi.team_id
order by 
    s.season_id,
    s.conference,
    po.playoff_magic_number asc,
    pi.playin_magic_number asc