from datetime import datetime, timezone
from pathlib import Path
import json
import logging

from nba_api.stats.endpoints import leaguegamefinder

logger = logging.getLogger(__name__)

def extract_games(season: str):
    gamefinder = leaguegamefinder.LeagueGameFinder(
        season_nullable=season,
        season_type_nullable='Regular Season',
        timeout=30
    )

    game_dict = gamefinder.get_dict()
    record_count = len(game_dict["resultSets"][0]["rowSet"])
    logger.info("Retrieved %d NBA API records for season %s", record_count, season)
    game_dict['retrieved_at'] = datetime.now(timezone.utc).isoformat()

    return game_dict

def save_snapshot(data, path):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w") as file:
        json.dump(data, file, indent=2)

def run_extract(season, path):
    data = extract_games(season)
    save_snapshot(data, path)

from src.config import ACTIVE_SEASON
if __name__ == "__main__":
    snapshot_path = Path("data/raw") / f"league_game_finder_{ACTIVE_SEASON}.json"
    run_extract(ACTIVE_SEASON, snapshot_path)