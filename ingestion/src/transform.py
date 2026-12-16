import json
from pathlib import Path
import pandas as pd


from src.config import ACTIVE_SEASON

def load_snapshot(path):
    with open(path, 'r') as file:
        json_dict = json.load(file)

    return json_dict

def transform_records(data):
    headers = data["resultSets"][0]["headers"]
    rows = data["resultSets"][0]["rowSet"]

    records = []

    for row in rows:
        row_dict = dict(zip(headers, row))
        # append that dictionary to records
        records.append(row_dict)

    df = pd.DataFrame(records)
    df['retrieved_at'] = data['retrieved_at']
    return df

def save_df_to_parquet(df, output_path):
    output_path.parent.mkdir(parents=True, exist_ok=True)
    df.to_parquet(output_path, index=False)

def run_transform(snapshot_path, output_path):
    data = load_snapshot(snapshot_path)
    df = transform_records(data)
    save_df_to_parquet(df, output_path)

if __name__ == "__main__":
    snapshot_path = Path("data/raw") / f"league_game_finder_{ACTIVE_SEASON}.json"
    output_path = Path("data/processed") / f"league_game_finder_{ACTIVE_SEASON}.parquet"

    data = load_snapshot(snapshot_path)
    df = transform_records(data)
    save_df_to_parquet(df, output_path)