import logging

from src.config import (
    ACTIVE_SEASON,
    SNAPSHOT_PATH,
    OUTPUT_PATH,
    CURRENT_KEY,
    SNAPSHOT_KEY,
    S3_BUCKET
)
from src.extract import run_extract
from src.transform import run_transform
from src.load import upload_file

logger = logging.getLogger(__name__)

def run_api_pipeline():
    logger.info("Fetching NBA games for season %s", ACTIVE_SEASON)
    run_extract(ACTIVE_SEASON, SNAPSHOT_PATH)
    logger.info("Saved raw JSON to %s", SNAPSHOT_PATH)

    run_transform(SNAPSHOT_PATH, OUTPUT_PATH)
    logger.info("Wrote Parquet to %s", OUTPUT_PATH) 


    upload_file(OUTPUT_PATH, S3_BUCKET, CURRENT_KEY)
    logger.info("Uploaded current file to S3: %s", CURRENT_KEY)

    upload_file(OUTPUT_PATH, S3_BUCKET, SNAPSHOT_KEY)
    logger.info("Uploaded snapshot to S3: %s", SNAPSHOT_KEY)

if __name__ == "__main__":
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s: %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
    )
    run_api_pipeline()