/*
===============================================================================
Name        : 7_features_credit_card.sql
Author      : Juan Calles Hansen
Description : Features of the Home Credit credit cards, one row per client
              (SK_ID_CURR). credit_card_balance has one row per card and
              month, so a client with two cards has two rows for the same
              month. Clients with no credit card have no row here.
Reads       : credit_card_balance
Creates     : features_credit_card (table)
Run by      : python build_db.py
===============================================================================
*/

CREATE OR REPLACE TABLE features_credit_card AS

SELECT
    SK_ID_CURR,

    COUNT(*) AS CC_N_MONTHS,

    -- SK_DPD is the number of days past due in that month
    COUNT(*) FILTER (WHERE SK_DPD > 0) AS CC_N_MONTHS_DPD,

    -- MONTHS_BALANCE counts back from the application (-1 is the latest
    -- month), so the last 12 months are -12 to -1. NULLIF leaves out the
    -- months with a limit of 0, where the share has no meaning
    AVG(
        AMT_BALANCE / NULLIF(AMT_CREDIT_LIMIT_ACTUAL, 0)
    ) FILTER (
        WHERE MONTHS_BALANCE >= -12
    ) AS CC_UTILIZATION_1Y

FROM credit_card_balance

GROUP BY SK_ID_CURR
;
