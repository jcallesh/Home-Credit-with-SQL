/*
===============================================================================
Name        : 01_load_raw.sql
Author      : Juan Calles Hansen
Description : Loads the raw CSV files into DuckDB, without changing them.
              Paths are relative to the project root.
Reads       : The CSV files in data/
Creates     : The 8 data tables and column_description
Run by      : python src/build_db.py
===============================================================================
*/

-- 1. Current applications with the target (train)
CREATE OR REPLACE TABLE application_train AS
SELECT *
FROM read_csv('data/application_train.csv');

-- 2. Current applications without the target (test)
CREATE OR REPLACE TABLE application_test AS
SELECT *
FROM read_csv('data/application_test.csv');

-- 3. Loans from other institutions, reported to the credit bureau
CREATE OR REPLACE TABLE bureau AS
SELECT *
FROM read_csv('data/bureau.csv');

-- 4. Monthly status of the bureau loans
CREATE OR REPLACE TABLE bureau_balance AS
SELECT *
FROM read_csv('data/bureau_balance.csv');

-- 5. Previous applications at Home Credit
CREATE OR REPLACE TABLE previous_application AS
SELECT *
FROM read_csv('data/previous_application.csv');

-- 6. Monthly balance of previous POS and cash loans
CREATE OR REPLACE TABLE POS_CASH_balance AS
SELECT *
FROM read_csv('data/POS_CASH_balance.csv');

-- 7. Installments of previous loans, due and paid
CREATE OR REPLACE TABLE installments_payments AS
SELECT *
FROM read_csv('data/installments_payments.csv');

-- 8. Monthly balance of previous credit cards
CREATE OR REPLACE TABLE credit_card_balance AS
SELECT *
FROM read_csv('data/credit_card_balance.csv');

-- 9. Column dictionary. The file is Windows-encoded, and Table and Row
--    are SQL keywords, so the columns get new names (column0 is an unnamed index)
CREATE OR REPLACE TABLE column_description AS
SELECT
    "Table"     AS table_name,
    "Row"       AS column_name,
    Description AS description,
    Special     AS special
FROM read_csv('data/HomeCredit_columns_description.csv',
              header = true, encoding = 'windows-1252');
