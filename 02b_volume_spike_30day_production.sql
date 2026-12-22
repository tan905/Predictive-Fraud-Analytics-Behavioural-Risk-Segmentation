-- Production variant only: cannot be tested on the two-day Kaggle extract.
-- Requires production columns payments.transactions(txn_ts TIMESTAMP, merchant_id).
WITH daily AS (
 SELECT merchant_id,DATE_TRUNC('day',txn_ts)::date txn_date,COUNT(*) txn_count
 FROM payments.transactions WHERE txn_ts>=CURRENT_DATE-INTERVAL '45 days'
 GROUP BY merchant_id,DATE_TRUNC('day',txn_ts)::date),
baseline AS (
 SELECT d.*,AVG(txn_count) OVER(PARTITION BY merchant_id ORDER BY txn_date
   RANGE BETWEEN INTERVAL '30 days' PRECEDING AND INTERVAL '1 day' PRECEDING) avg_30d,
   COUNT(*) OVER(PARTITION BY merchant_id ORDER BY txn_date
   RANGE BETWEEN INTERVAL '30 days' PRECEDING AND INTERVAL '1 day' PRECEDING) active_days_30d
 FROM daily d)
SELECT merchant_id,txn_date,txn_count,ROUND(avg_30d,1) avg_30d,
 ROUND((txn_count-avg_30d)/NULLIF(avg_30d,0)*100,1) pct_over_baseline
FROM baseline WHERE active_days_30d>=14 AND txn_count>=4*avg_30d AND txn_date=CURRENT_DATE-1
ORDER BY pct_over_baseline DESC;
-- This query averages active days only. For a calendar-correct baseline, generate a merchant x date grid,
-- left join daily counts, COALESCE missing counts to zero, then apply the same trailing 30-day RANGE window.
