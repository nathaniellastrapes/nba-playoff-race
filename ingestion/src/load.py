import boto3
from pathlib import Path
from src.config import ACTIVE_SEASON, S3_BUCKET

def upload_file(local_path, bucket, key):
    s3 = boto3.client("s3")
    s3.upload_file(local_path, bucket, key)

if __name__ == "__main__":
    current_key = "team_games/current/team_games.parquet"
    upload_file(Path("data/processed") / f"league_game_finder_{ACTIVE_SEASON}.parquet", S3_BUCKET, current_key)