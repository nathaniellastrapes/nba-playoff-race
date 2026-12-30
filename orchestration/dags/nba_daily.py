from pathlib import Path
from shlex import quote

from airflow.providers.standard.operators.bash import BashOperator
from airflow.sdk import DAG

repo_root = Path(__file__).resolve().parents[2]
project_bin = repo_root / ".venv" / "bin"

with DAG(dag_id='nba_daily', schedule=None, catchup=False):
    ingest = BashOperator(
        task_id="ingest",
        bash_command=f"{quote(str(project_bin / 'python'))} -m src.run_pipeline",
        cwd=str(repo_root / "ingestion"),
    )

    build = BashOperator(
        task_id="build",
        bash_command=f"{quote(str(project_bin / 'dbt'))} build",
        cwd=str(repo_root / "dbt"),   
    )

ingest >> build