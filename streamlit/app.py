import streamlit as st
import pandas as pd
from src.load import load_standings

st.set_page_config(layout="wide")

st.title("NBA Magic Numbers")

@st.cache_data(ttl=3600)
def get_standings():
    return load_standings()

df = get_standings()

conference = st.radio(
    "Select Conference",
    ["East", "West"],
    horizontal=True
)

filtered_df = df[df["conference"] == conference]
filtered_df = filtered_df.sort_values("initial_conference_rank")
display_df = filtered_df.drop(columns=["conference", "retrieved_at"])

conference_name = "Eastern" if conference == "East" else "Western"

st.subheader(f"{conference_name} Conference Standings")

st.dataframe(
    display_df,
    width="stretch",
    hide_index=True,
    column_config={
        "team_name": "Team",
        "conference": "Conference",
        "initial_conference_rank": "Conference Rank",
        "wins": "W",
        "losses": "L",
        "win_pct": "Win %",
        "games_remaining": "Games Remaining",
        "playoff_magic_number": "Playoff Magic #",
        "playin_magic_number": "Play-in Magic #",
        "retrieved_at": "Retrieved At"
    }
    )

retrieved_at = pd.to_datetime(df["retrieved_at"], utc=True).max()

st.caption(f"Last refreshed: {retrieved_at:%B %d, %Y at %I:%M %p} UTC")