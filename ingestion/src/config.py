from pathlib import Path
from datetime import date

ACTIVE_SEASON = '2026-27'

S3_BUCKET = "nba-playoff-race-nlastrapes"

SNAPSHOT_PATH = Path("data/raw") / f"league_game_finder_{ACTIVE_SEASON}.json"
OUTPUT_PATH = Path("data/processed") / f"league_game_finder_{ACTIVE_SEASON}.parquet"

CURRENT_KEY = "team_games/current/team_games.parquet"

CURRENT_DATE = date.today().isoformat()

SNAPSHOT_KEY = f"team_games/snapshots/{CURRENT_DATE}/team_games.parquet"