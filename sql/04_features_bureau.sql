/*
===============================================================================
Name        : 04_features_bureau.sql
Author      : Juan Calles Hansen
Description : Credit bureau features, one row per client (SK_ID_CURR).
              bureau has one row per loan with another lender, so it is
              summarized by client before it is joined to the applications.
              Clients with no loan in the bureau have no row here.
Reads       : bureau
Creates     : features_bureau (table)
Run by      : python src/build_db.py
===============================================================================
*/

CREATE OR REPLACE TABLE features_bureau AS

WITH bureau_agg AS (

    SELECT
        SK_ID_CURR,

        COUNT(*) AS BUR_N_CREDITS,

        COUNT(*) FILTER (
            WHERE CREDIT_ACTIVE = 'Active'
        ) AS BUR_N_ACTIVE,

        -- DAYS_CREDIT counts back from the application, so the most recent
        -- loan has the largest value
        -MAX(DAYS_CREDIT) AS BUR_DAYS_SINCE_LAST,

        -- Days overdue on the day of the application
        COUNT(*) FILTER (
            WHERE CREDIT_DAY_OVERDUE > 0
        ) AS BUR_N_OVERDUE,

        MAX(CREDIT_DAY_OVERDUE) AS BUR_MAX_DAYS_OVERDUE,

        -- The two sums use the same loans, so the ratio compares like with
        -- like. Amounts in different currencies cannot be added, and a loan
        -- with an unknown debt would enter the credit but not the debt
        SUM(AMT_CREDIT_SUM_DEBT) FILTER (
            WHERE CREDIT_ACTIVE = 'Active'
              AND CREDIT_CURRENCY = 'currency 1'
              AND AMT_CREDIT_SUM_DEBT IS NOT NULL
        ) AS BUR_ACTIVE_DEBT,

        SUM(AMT_CREDIT_SUM) FILTER (
            WHERE CREDIT_ACTIVE = 'Active'
              AND CREDIT_CURRENCY = 'currency 1'
              AND AMT_CREDIT_SUM_DEBT IS NOT NULL
        ) AS BUR_ACTIVE_CREDIT

    FROM bureau

    GROUP BY SK_ID_CURR

)

-- The ratio divides two columns of the CTE, so it is computed outside it.
-- NULLIF returns NULL instead of dividing by zero
SELECT
    *,
    BUR_ACTIVE_DEBT
        / NULLIF(BUR_ACTIVE_CREDIT, 0)
        AS BUR_DEBT_RATIO
FROM bureau_agg
;
