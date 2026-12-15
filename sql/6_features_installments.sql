/*
===============================================================================
Name        : 6_features_installments.sql
Author      : Juan Calles Hansen
Description : Features of the installments of previous Home Credit loans,
              one row per client (SK_ID_CURR). installments_payments has
              one row per payment, and an installment paid in parts has
              several rows. The payments are summarized by client directly,
              without grouping them by installment first. Clients with no
              installment history have no row here.
Reads       : installments_payments
Creates     : features_installments (table)
Run by      : python build_db.py
===============================================================================
*/

CREATE OR REPLACE TABLE features_installments AS

SELECT
    SK_ID_CURR,

    COUNT(*) AS INST_N,

    -- The 2,905 payments with no date are not counted as late, because a
    -- comparison with NULL is never true
    AVG(
        CASE
            WHEN DAYS_ENTRY_PAYMENT > DAYS_INSTALMENT THEN 1.0
            ELSE 0.0
        END
    ) AS INST_LATE_SHARE,

    -- Days late is the payment day minus the due day. GREATEST turns a payment
    -- made before its due date into 0 days late
    MAX(
        GREATEST(
            DAYS_ENTRY_PAYMENT - DAYS_INSTALMENT,
            0
        )
    ) AS INST_MAX_DAYS_LATE,

    COUNT(*) FILTER (
        WHERE DAYS_ENTRY_PAYMENT - DAYS_INSTALMENT > 30
    ) AS INST_N_DPD30

FROM installments_payments

GROUP BY SK_ID_CURR
;
