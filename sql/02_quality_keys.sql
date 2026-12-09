/*
===============================================================================
Name        : 02_quality_keys.sql
Author      : Juan Calles Hansen
Description : Key integrity, counted as rows and orphan rows (child rows
              whose key is missing from the parent table) for each
              parent-child relation.
Reads       : The 8 data tables
Creates     : qc_key_summary (table)
Run by      : python src/build_db.py
===============================================================================
*/

CREATE OR REPLACE TABLE qc_key_summary AS

WITH applications AS (
    SELECT SK_ID_CURR FROM application_train
    UNION ALL
    SELECT SK_ID_CURR FROM application_test
),

counts AS (
    -- Children of application (train + test), by SK_ID_CURR
    SELECT 'bureau'      AS child_table,
           'application' AS parent_table,
           'SK_ID_CURR'  AS join_key,
           COUNT(*)                                     AS child_rows,
           COUNT(*) FILTER (WHERE a.SK_ID_CURR IS NULL) AS orphan_rows
    FROM bureau c
    LEFT JOIN applications a ON c.SK_ID_CURR = a.SK_ID_CURR

    UNION ALL

    SELECT 'previous_application', 'application', 'SK_ID_CURR',
           COUNT(*), COUNT(*) FILTER (WHERE a.SK_ID_CURR IS NULL)
    FROM previous_application c
    LEFT JOIN applications a ON c.SK_ID_CURR = a.SK_ID_CURR

    UNION ALL

    -- Child of bureau, by SK_ID_BUREAU
    SELECT 'bureau_balance', 'bureau', 'SK_ID_BUREAU',
           COUNT(*), COUNT(*) FILTER (WHERE b.SK_ID_BUREAU IS NULL)
    FROM bureau_balance c
    LEFT JOIN bureau b ON c.SK_ID_BUREAU = b.SK_ID_BUREAU

    UNION ALL

    -- Children of previous_application, by SK_ID_PREV
    SELECT 'POS_CASH_balance', 'previous_application', 'SK_ID_PREV',
           COUNT(*), COUNT(*) FILTER (WHERE p.SK_ID_PREV IS NULL)
    FROM POS_CASH_balance c
    LEFT JOIN previous_application p ON c.SK_ID_PREV = p.SK_ID_PREV

    UNION ALL

    SELECT 'installments_payments', 'previous_application', 'SK_ID_PREV',
           COUNT(*), COUNT(*) FILTER (WHERE p.SK_ID_PREV IS NULL)
    FROM installments_payments c
    LEFT JOIN previous_application p ON c.SK_ID_PREV = p.SK_ID_PREV

    UNION ALL

    SELECT 'credit_card_balance', 'previous_application', 'SK_ID_PREV',
           COUNT(*), COUNT(*) FILTER (WHERE p.SK_ID_PREV IS NULL)
    FROM credit_card_balance c
    LEFT JOIN previous_application p ON c.SK_ID_PREV = p.SK_ID_PREV

    UNION ALL

    -- The same 3 monthly tables, linked to the client directly by SK_ID_CURR
    SELECT 'POS_CASH_balance', 'application', 'SK_ID_CURR',
           COUNT(*), COUNT(*) FILTER (WHERE a.SK_ID_CURR IS NULL)
    FROM POS_CASH_balance c
    LEFT JOIN applications a ON c.SK_ID_CURR = a.SK_ID_CURR

    UNION ALL

    SELECT 'installments_payments', 'application', 'SK_ID_CURR',
           COUNT(*), COUNT(*) FILTER (WHERE a.SK_ID_CURR IS NULL)
    FROM installments_payments c
    LEFT JOIN applications a ON c.SK_ID_CURR = a.SK_ID_CURR

    UNION ALL

    SELECT 'credit_card_balance', 'application', 'SK_ID_CURR',
           COUNT(*), COUNT(*) FILTER (WHERE a.SK_ID_CURR IS NULL)
    FROM credit_card_balance c
    LEFT JOIN applications a ON c.SK_ID_CURR = a.SK_ID_CURR
)

SELECT *,
       ROUND(100.0 * orphan_rows / child_rows, 1) AS orphan_pct
FROM counts