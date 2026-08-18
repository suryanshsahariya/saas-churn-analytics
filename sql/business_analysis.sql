/*
============================================================
RavenStack SaaS Customer Churn & Retention Analytics
============================================================

Purpose:
Analyze customer churn, subscription revenue, product usage,
support experience, and retention patterns using SQLite.

Tables:
    accounts
    subscriptions
    feature_usage
    churn_events
    support_tickets

Core Business Questions:
1. What is the overall customer churn rate?
2. Which customer segments experience the highest churn?
3. How much subscription revenue is associated with churned accounts?
4. Which plans and industries show elevated churn?
5. How does product engagement differ between churned and retained accounts?
6. Is support experience associated with customer churn?
7. What are the most common reported reasons for churn?
8. Which behavioral signals can later be used for churn prediction?
============================================================
*/


-- =========================================================
-- 1. EXECUTIVE CHURN KPIs
-- =========================================================

SELECT
    COUNT(*) AS total_accounts,

    SUM(CASE
        WHEN churn_flag = 1 THEN 1
        ELSE 0
    END) AS churned_accounts,

    SUM(CASE
        WHEN churn_flag = 0 THEN 1
        ELSE 0
    END) AS retained_accounts,

    ROUND(
        100.0 * SUM(CASE
            WHEN churn_flag = 1 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(*), 0),
        2
    ) AS churn_rate_pct

FROM accounts;


-- =========================================================
-- 2. CHURN BY PLAN TIER
-- =========================================================

SELECT
    plan_tier,
    COUNT(*) AS total_accounts,

    SUM(CASE
        WHEN churn_flag = 1 THEN 1
        ELSE 0
    END) AS churned_accounts,

    SUM(CASE
        WHEN churn_flag = 0 THEN 1
        ELSE 0
    END) AS retained_accounts,

    ROUND(
        100.0 * SUM(CASE
            WHEN churn_flag = 1 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(*), 0),
        2
    ) AS churn_rate_pct

FROM accounts

GROUP BY plan_tier

ORDER BY churn_rate_pct DESC;


-- =========================================================
-- 3. CHURN BY INDUSTRY
-- =========================================================

SELECT
    industry,
    COUNT(*) AS total_accounts,

    SUM(CASE
        WHEN churn_flag = 1 THEN 1
        ELSE 0
    END) AS churned_accounts,

    SUM(CASE
        WHEN churn_flag = 0 THEN 1
        ELSE 0
    END) AS retained_accounts,

    ROUND(
        100.0 * SUM(CASE
            WHEN churn_flag = 1 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(*), 0),
        2
    ) AS churn_rate_pct

FROM accounts

GROUP BY industry

ORDER BY churn_rate_pct DESC;


-- =========================================================
-- 4. CHURN BY REFERRAL SOURCE
-- =========================================================

SELECT
    referral_source,
    COUNT(*) AS total_accounts,

    SUM(CASE
        WHEN churn_flag = 1 THEN 1
        ELSE 0
    END) AS churned_accounts,

    SUM(CASE
        WHEN churn_flag = 0 THEN 1
        ELSE 0
    END) AS retained_accounts,

    ROUND(
        100.0 * SUM(CASE
            WHEN churn_flag = 1 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(*), 0),
        2
    ) AS churn_rate_pct

FROM accounts

GROUP BY referral_source

ORDER BY churn_rate_pct DESC;


-- =========================================================
-- 5. ACTIVE REVENUE KPIs
-- =========================================================

SELECT
    COUNT(*) AS active_subscriptions,

    ROUND(SUM(mrr_amount), 2) AS active_mrr,

    ROUND(SUM(arr_amount), 2) AS active_arr,

    ROUND(AVG(mrr_amount), 2) AS avg_mrr_per_subscription

FROM subscriptions

WHERE subscription_status = 'Active';


-- =========================================================
-- 6. REVENUE BY ACCOUNT CHURN STATUS
-- =========================================================

SELECT
    CASE
        WHEN a.churn_flag = 1 THEN 'Churned'
        ELSE 'Retained'
    END AS account_status,

    COUNT(DISTINCT a.account_id) AS accounts,

    COUNT(s.subscription_id) AS active_subscriptions,

    ROUND(SUM(s.mrr_amount), 2) AS active_mrr,

    ROUND(AVG(s.mrr_amount), 2) AS avg_subscription_mrr

FROM accounts AS a

LEFT JOIN subscriptions AS s
    ON a.account_id = s.account_id
    AND s.subscription_status = 'Active'

GROUP BY a.churn_flag

ORDER BY active_mrr DESC;


-- =========================================================
-- 7. UPGRADE / DOWNGRADE BEHAVIOR
-- =========================================================

SELECT
    CASE
        WHEN a.churn_flag = 1 THEN 'Churned'
        ELSE 'Retained'
    END AS account_status,

    COUNT(s.subscription_id) AS subscriptions,

    SUM(CASE
        WHEN s.upgrade_flag = 1 THEN 1
        ELSE 0
    END) AS upgrades,

    SUM(CASE
        WHEN s.downgrade_flag = 1 THEN 1
        ELSE 0
    END) AS downgrades,

    ROUND(
        100.0 * SUM(CASE
            WHEN s.upgrade_flag = 1 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(s.subscription_id), 0),
        2
    ) AS upgrade_rate_pct,

    ROUND(
        100.0 * SUM(CASE
            WHEN s.downgrade_flag = 1 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(s.subscription_id), 0),
        2
    ) AS downgrade_rate_pct

FROM accounts AS a

JOIN subscriptions AS s
    ON a.account_id = s.account_id

GROUP BY a.churn_flag

ORDER BY account_status;


-- =========================================================
-- 8. AUTO-RENEW BEHAVIOR
-- =========================================================

SELECT
    CASE
        WHEN a.churn_flag = 1 THEN 'Churned'
        ELSE 'Retained'
    END AS account_status,

    COUNT(s.subscription_id) AS subscriptions,

    SUM(CASE
        WHEN s.auto_renew_flag = 0 THEN 1
        ELSE 0
    END) AS auto_renew_disabled,

    SUM(CASE
        WHEN s.auto_renew_flag = 1 THEN 1
        ELSE 0
    END) AS auto_renew_enabled,

    ROUND(
        100.0 * SUM(CASE
            WHEN s.auto_renew_flag = 0 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(s.subscription_id), 0),
        2
    ) AS auto_renew_disabled_pct

FROM accounts AS a

JOIN subscriptions AS s
    ON a.account_id = s.account_id

GROUP BY a.churn_flag

ORDER BY account_status;


-- =========================================================
-- 9. PRODUCT ENGAGEMENT BY CHURN STATUS
-- =========================================================

SELECT
    CASE
        WHEN a.churn_flag = 1 THEN 'Churned'
        ELSE 'Retained'
    END AS account_status,

    COUNT(fu.usage_id) AS usage_events,

    ROUND(AVG(fu.usage_count), 2) AS avg_usage_count,

    ROUND(AVG(fu.usage_duration_secs), 2)
        AS avg_usage_duration_secs,

    ROUND(AVG(fu.error_count), 2) AS avg_error_count,

    ROUND(
        100.0 * SUM(CASE
            WHEN fu.error_count > 0 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(fu.usage_id), 0),
        2
    ) AS usage_events_with_errors_pct

FROM accounts AS a

JOIN subscriptions AS s
    ON a.account_id = s.account_id

JOIN feature_usage AS fu
    ON s.subscription_id = fu.subscription_id

GROUP BY a.churn_flag;


-- =========================================================
-- 10. ACCOUNT-LEVEL PRODUCT ENGAGEMENT
-- =========================================================

WITH account_usage AS (

    SELECT
        a.account_id,
        a.churn_flag,

        COUNT(fu.usage_id) AS usage_events,

        COALESCE(SUM(fu.usage_count), 0)
            AS total_feature_usage,

        COALESCE(SUM(fu.usage_duration_secs), 0)
            AS total_usage_duration_secs,

        COALESCE(SUM(fu.error_count), 0)
            AS total_errors,

        COUNT(DISTINCT fu.feature_name)
            AS unique_features_used

    FROM accounts AS a

    LEFT JOIN subscriptions AS s
        ON a.account_id = s.account_id

    LEFT JOIN feature_usage AS fu
        ON s.subscription_id = fu.subscription_id

    GROUP BY
        a.account_id,
        a.churn_flag
)

SELECT
    CASE
        WHEN churn_flag = 1 THEN 'Churned'
        ELSE 'Retained'
    END AS account_status,

    COUNT(*) AS accounts,

    ROUND(AVG(usage_events), 2)
        AS avg_usage_events_per_account,

    ROUND(AVG(total_feature_usage), 2)
        AS avg_feature_usage_per_account,

    ROUND(AVG(total_usage_duration_secs), 2)
        AS avg_usage_duration_per_account,

    ROUND(AVG(total_errors), 2)
        AS avg_errors_per_account,

    ROUND(AVG(unique_features_used), 2)
        AS avg_unique_features_used

FROM account_usage

GROUP BY churn_flag;


-- =========================================================
-- 11. SUPPORT EXPERIENCE BY CHURN STATUS
-- =========================================================

SELECT
    CASE
        WHEN a.churn_flag = 1 THEN 'Churned'
        ELSE 'Retained'
    END AS account_status,

    COUNT(st.ticket_id) AS support_tickets,

    ROUND(AVG(st.resolution_time_hours), 2)
        AS avg_resolution_time_hours,

    ROUND(AVG(st.first_response_time_minutes), 2)
        AS avg_first_response_minutes,

    ROUND(AVG(st.satisfaction_score), 2)
        AS avg_satisfaction_score,

    ROUND(
        100.0 * SUM(CASE
            WHEN st.escalation_flag = 1 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(st.ticket_id), 0),
        2
    ) AS escalation_rate_pct,

    ROUND(
        100.0 * SUM(CASE
            WHEN st.survey_responded = 1 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(st.ticket_id), 0),
        2
    ) AS survey_response_rate_pct

FROM accounts AS a

LEFT JOIN support_tickets AS st
    ON a.account_id = st.account_id

GROUP BY a.churn_flag;


-- =========================================================
-- 12. REPORTED CHURN REASONS
-- =========================================================

SELECT
    ce.reason_code,

    COUNT(*) AS churn_events,

    COUNT(DISTINCT ce.account_id) AS affected_accounts,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(
            (SELECT COUNT(*) FROM churn_events),
            0
        ),
        2
    ) AS pct_of_churn_events,

    ROUND(
        SUM(COALESCE(ce.refund_amount_usd, 0)),
        2
    ) AS total_refund_amount_usd

FROM churn_events AS ce

GROUP BY ce.reason_code

ORDER BY churn_events DESC;