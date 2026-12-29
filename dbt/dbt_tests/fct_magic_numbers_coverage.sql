select
    s.season_id,
    s.team_id
from {{ ref('int_initial_standings') }} as s
left join {{ ref('fct_magic_numbers') }} as m
    on s.season_id = m.season_id
    and s.team_id = m.team_id
where m.team_id is null