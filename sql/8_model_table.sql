/*
===============================================================================
Name        : 8_model_table.sql
Author      : Juan Calles Hansen
Description : The table the model reads, one row per application of train
              and test (SK_ID_CURR). It stacks the two clean application
              views and joins the four feature tables with a LEFT JOIN, so
              a client with no history in a source keeps its row. SAMPLE
              says whether a row comes from train or test.
Reads       : application_train_clean, application_test_clean,
              features_bureau, features_previous, features_installments,
              features_credit_card
Creates     : model_table (table)
Run by      : python build_db.py
===============================================================================
*/

CREATE OR REPLACE TABLE model_table AS

-- Test has no TARGET, so the two views have different columns. UNION ALL
-- BY NAME matches the columns by name and leaves TARGET as NULL in test
WITH applications AS (
    SELECT 'train' AS SAMPLE, *
    FROM application_train_clean

    UNION ALL BY NAME

    SELECT 'test' AS SAMPLE, *
    FROM application_test_clean
)

-- After the LEFT JOIN, a client with no history in a source has NULL in all
-- its features. The counts and sums become 0, because having no loans is a
-- fact. The shares, maximums and days since stay NULL, because without a
-- history they have no answer
SELECT *
    REPLACE (

        COALESCE(BUR_N_CREDITS, 0) AS BUR_N_CREDITS,
        COALESCE(BUR_N_ACTIVE, 0) AS BUR_N_ACTIVE,
        COALESCE(BUR_N_OVERDUE, 0) AS BUR_N_OVERDUE,
        COALESCE(BUR_ACTIVE_DEBT, 0) AS BUR_ACTIVE_DEBT,
        COALESCE(BUR_ACTIVE_CREDIT, 0) AS BUR_ACTIVE_CREDIT,

        COALESCE(PREV_N_APPS, 0) AS PREV_N_APPS,
        COALESCE(PREV_N_APPROVED, 0) AS PREV_N_APPROVED,
        COALESCE(PREV_N_REFUSED, 0) AS PREV_N_REFUSED,

        COALESCE(INST_N, 0) AS INST_N,
        COALESCE(INST_N_DPD30, 0) AS INST_N_DPD30,

        COALESCE(CC_N_MONTHS, 0) AS CC_N_MONTHS,
        COALESCE(CC_N_MONTHS_DPD, 0) AS CC_N_MONTHS_DPD

    ),
    -- Application-derived features

    -DAYS_BIRTH / 365.25 AS AGE_YEARS,

    -- NULL for the clients with no employer, the same ones marked by
    -- FLAG_NO_EMPLOYMENT in the clean view
    -DAYS_EMPLOYED / 365.25 AS YEARS_EMPLOYED,

    AMT_CREDIT / NULLIF(AMT_INCOME_TOTAL, 0)
        AS CREDIT_TO_INCOME,

    AMT_ANNUITY / NULLIF(AMT_INCOME_TOTAL, 0)
        AS ANNUITY_TO_INCOME,

    AMT_CREDIT / NULLIF(AMT_GOODS_PRICE, 0)
        AS CREDIT_TO_GOODS,

    -- The credit over the annuity is roughly the number of installments
    AMT_CREDIT / NULLIF(AMT_ANNUITY, 0)
        AS CREDIT_TERM

FROM applications

LEFT JOIN features_bureau USING (SK_ID_CURR)
LEFT JOIN features_previous USING (SK_ID_CURR)
LEFT JOIN features_installments USING (SK_ID_CURR)
LEFT JOIN features_credit_card USING (SK_ID_CURR)
;
