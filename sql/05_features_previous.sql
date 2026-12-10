/*
===============================================================================
Name        : 05_features_previous.sql
Author      : Juan Calles Hansen
Description : Features of the previous applications to Home Credit, one row
              per client (SK_ID_CURR). previous_application_clean has one
              row per earlier application, approved or not, so it is
              summarized by client before it is joined to the applications.
              Clients with no previous application have no row here.
Reads       : previous_application_clean
Creates     : features_previous (table)
Run by      : python src/build_db.py
===============================================================================
*/

CREATE OR REPLACE TABLE features_previous AS

-- Numbers the applications of each client from the most recent one (RN = 1).
-- A client can have several applications decided on the same day. SK_ID_PREV
-- is a hashed ID, so it does not say which one came first, but it breaks the
-- tie the same way in every run
WITH last_application AS (

    SELECT
        SK_ID_CURR,
        NAME_CONTRACT_STATUS AS PREV_LAST_STATUS,
        ROW_NUMBER() OVER (
            PARTITION BY SK_ID_CURR
            ORDER BY DAYS_DECISION DESC, SK_ID_PREV DESC
        ) AS RN
    FROM previous_application_clean

),

previous_agg AS (

    SELECT
        SK_ID_CURR,

        COUNT(*) AS PREV_N_APPS,

        COUNT(*) FILTER (
            WHERE NAME_CONTRACT_STATUS = 'Approved'
        ) AS PREV_N_APPROVED,

        COUNT(*) FILTER (
            WHERE NAME_CONTRACT_STATUS = 'Refused'
        ) AS PREV_N_REFUSED,

        -- A share is the mean of a flag that is 1 for a refusal and 0 for
        -- any other status
        AVG(
            CASE
                WHEN NAME_CONTRACT_STATUS = 'Refused' THEN 1.0
                ELSE 0.0
            END
        ) AS PREV_REFUSED_SHARE,

        -- DAYS_DECISION counts back from the application, so the most recent
        -- decision has the largest value
        -MAX(DAYS_DECISION) AS PREV_DAYS_SINCE_LAST

    FROM previous_application_clean

    GROUP BY SK_ID_CURR

)

-- Every client has exactly one row with RN = 1, so the join keeps one row
-- per client
SELECT
    a.*,
    l.PREV_LAST_STATUS

FROM previous_agg AS a

JOIN last_application AS l
    ON a.SK_ID_CURR = l.SK_ID_CURR

WHERE l.RN = 1
;
