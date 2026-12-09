/*
===============================================================================
Name        : 03_clean_views.sql
Author      : Juan Calles Hansen
Description : Clean views of the applications and the previous
              applications. Each view keeps every row and column of its
              raw table and replaces the codes that stand for "no data"
              with NULL. The raw tables stay unchanged.
Reads       : application_train, application_test, previous_application
Creates     : application_train_clean, application_test_clean and
              previous_application_clean (views)
Run by      : python src/build_db.py
===============================================================================
*/

-- 1. Current applications (train)
CREATE OR REPLACE VIEW application_train_clean AS
SELECT
    * REPLACE (
        NULLIF(DAYS_EMPLOYED, 365243) AS DAYS_EMPLOYED,
        NULLIF(CODE_GENDER, 'XNA') AS CODE_GENDER,
        NULLIF(NAME_FAMILY_STATUS, 'Unknown') AS NAME_FAMILY_STATUS,
        NULLIF(FONDKAPREMONT_MODE, 'not specified') AS FONDKAPREMONT_MODE
    ),

    CASE
        WHEN DAYS_EMPLOYED = 365243 THEN 1
        ELSE 0
    END AS FLAG_NO_EMPLOYMENT
FROM application_train;


-- 2. Current applications (test), with the same rules
CREATE OR REPLACE VIEW application_test_clean AS
SELECT
    * REPLACE (
        NULLIF(DAYS_EMPLOYED, 365243) AS DAYS_EMPLOYED,
        NULLIF(CODE_GENDER, 'XNA') AS CODE_GENDER,
        NULLIF(NAME_FAMILY_STATUS, 'Unknown') AS NAME_FAMILY_STATUS,
        NULLIF(FONDKAPREMONT_MODE, 'not specified') AS FONDKAPREMONT_MODE
    ),

    CASE
        WHEN DAYS_EMPLOYED = 365243 THEN 1
        ELSE 0
    END AS FLAG_NO_EMPLOYMENT
FROM application_test;


-- 3. Previous applications, where 365243 is a placeholder date
CREATE OR REPLACE VIEW previous_application_clean AS
SELECT
    * REPLACE (
        NULLIF(DAYS_FIRST_DRAWING, 365243) AS DAYS_FIRST_DRAWING,
        NULLIF(DAYS_FIRST_DUE, 365243) AS DAYS_FIRST_DUE,
        NULLIF(DAYS_LAST_DUE_1ST_VERSION, 365243) AS DAYS_LAST_DUE_1ST_VERSION,
        NULLIF(DAYS_LAST_DUE, 365243) AS DAYS_LAST_DUE,
        NULLIF(DAYS_TERMINATION, 365243) AS DAYS_TERMINATION
    )
FROM previous_application;
