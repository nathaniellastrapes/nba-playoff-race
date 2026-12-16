from pyathena import connect
from pyathena.pandas.cursor import PandasCursor
from src.config import S3_STAGING_DIR, REGION_NAME, WORK_GROUP

def load_standings():
    with connect(
        s3_staging_dir=S3_STAGING_DIR,
        region_name=REGION_NAME,
        work_group=WORK_GROUP,
        cursor_class=PandasCursor
    ) as conn:
        with conn.cursor() as cursor:
            cursor.execute("select * from nba_playoff_race.fct_magic_numbers")

            df = cursor.as_pandas()

            df = df[[
                "conference",
                "initial_conference_rank",
                "team_name",
                "wins",
                "losses",
                "win_pct",
                "games_remaining",
                "playoff_magic_number",
                "playin_magic_number",
                "retrieved_at"
            ]]

            return df

