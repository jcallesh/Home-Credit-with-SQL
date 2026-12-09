'''
===============================================================================
Name        : build_db.py
Author      : Juan Calles Hansen
Description : Builds data/home_credit.duckdb by running every script in
              sql/ in order. It deletes the old file first, so every run
              starts from the CSV files and gives the same database. It
              can be run from any folder.

example:
    python src/build_db.py

Resources:
    * Home Credit Default Risk data: https://www.kaggle.com/competitions/home-credit-default-risk/data
===============================================================================
'''
import os
import time
from pathlib import Path

import duckdb

# The SQL scripts use paths relative to the project root, so run from there
ROOT = Path(__file__).resolve().parents[1]
os.chdir(ROOT)

# Full rebuild from an empty file. Everything comes from the CSVs, and
# replacing tables in an existing file leaves it twice as large
DB = Path('data/home_credit.duckdb')
for f in (DB, Path(f'{DB}.wal')):
    f.unlink(missing_ok=True)

start = time.perf_counter()
with duckdb.connect(str(DB)) as con:
    for sql_file in sorted(Path('sql').glob('*.sql')):
        t0 = time.perf_counter()
        con.execute(sql_file.read_text(encoding='utf-8'))
        print(f'{sql_file.name}: {time.perf_counter() - t0:.1f} s')

print(f'Database built in {time.perf_counter() - start:.1f} s')
