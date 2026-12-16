with postseason_eligible_teams as (
select 
    season_id,
    team_id,
    team_abbreviation,
    conference
from {{ ref('int_initial_standings') }}
where initial_conference_rank <= 10
),

pse_wins_and_losses as (
select 
    t.season_id,
    t.team_id,
    t.team_abbreviation,
    t.team_name,
    sum(case when p.team_id is not null and t.conference = t.opponent_conference and wl = 'W' then 1 else 0 end) as own_conference_pse_wins,
    sum(case when p.team_id is not null and t.conference = t.opponent_conference and wl = 'L' then 1 else 0 end) as own_conference_pse_losses,
    sum(case when p.team_id is not null and t.conference != t.opponent_conference and wl = 'W' then 1 else 0 end) as opposite_conference_pse_wins,
    sum(case when p.team_id is not null and t.conference != t.opponent_conference and wl = 'L' then 1 else 0 end) as opposite_conference_pse_losses
from {{ ref('int_team_games') }} t
left join postseason_eligible_teams p
    on p.season_id = t.season_id
    and t.opponent_team_id = p.team_id
group by     
    t.season_id,
    t.team_id,
    t.team_abbreviation,
    t.team_name
),

final as (
select 
    season_id,
    team_id,
    team_abbreviation,
    team_name,
    own_conference_pse_wins,
    own_conference_pse_losses,
    opposite_conference_pse_wins,
    opposite_conference_pse_losses,
    cast(own_conference_pse_wins as double) / nullif(own_conference_pse_wins + own_conference_pse_losses, 0) as own_conference_pse_win_pct,
    cast(opposite_conference_pse_wins as double) / nullif(opposite_conference_pse_wins + opposite_conference_pse_losses, 0) as opposite_conference_pse_win_pct
from pse_wins_and_losses
)

select 
    *
from final