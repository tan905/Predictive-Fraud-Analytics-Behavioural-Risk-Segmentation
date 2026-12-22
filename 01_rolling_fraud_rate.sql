-- Query 1: weighted 3-hour rolling fraud rate by segment.
-- RANGE BETWEEN 2 PRECEDING includes this hour and the prior two hour_index values.
WITH segment_hour AS (
 SELECT risk_segment,hour_index,COUNT(*) txn_count,SUM(is_fraud) fraud_count,
        SUM(CASE WHEN is_fraud=1 THEN amount ELSE 0 END) fraud_amount
 FROM fraud_txn GROUP BY risk_segment,hour_index
), rolled AS (
 SELECT risk_segment,hour_index,hour_index%24 hour_of_day,txn_count,fraud_count,
        ROUND(fraud_count::numeric/NULLIF(txn_count,0),6) hourly_fraud_rate,
        SUM(txn_count) OVER w3 txn_3h, SUM(fraud_count) OVER w3 fraud_3h,
        ROUND((SUM(fraud_count) OVER w3)::numeric / NULLIF(SUM(txn_count) OVER w3,0),6) rolling_3h_fraud_rate,
        ROUND(AVG(fraud_count::numeric/NULLIF(txn_count,0)) OVER w3,6) rolling_3h_avg_of_rates,
        SUM(fraud_amount) OVER w3 fraud_loss_3h
 FROM segment_hour WINDOW w3 AS (PARTITION BY risk_segment ORDER BY hour_index RANGE BETWEEN 2 PRECEDING AND CURRENT ROW)
)
SELECT * FROM rolled ORDER BY risk_segment,hour_index;
-- Follow-up: top eligible hour for each segment, suppressing windows under 100 transactions.
WITH q AS ( /* paste the rolled CTE above here, ending with SELECT * FROM rolled */
 SELECT * FROM (SELECT risk_segment,hour_index,hour_of_day,txn_3h,rolling_3h_fraud_rate FROM (
  SELECT risk_segment,hour_index,hour_index%24 hour_of_day, SUM(txn_count) OVER w txn_3h,
         (SUM(fraud_count) OVER w)::numeric/NULLIF(SUM(txn_count) OVER w,0) rolling_3h_fraud_rate
  FROM (SELECT risk_segment,hour_index,COUNT(*) txn_count,SUM(is_fraud) fraud_count FROM fraud_txn GROUP BY 1,2) a
  WINDOW w AS (PARTITION BY risk_segment ORDER BY hour_index RANGE BETWEEN 2 PRECEDING AND CURRENT ROW)
 ) x WHERE txn_3h>=100) z
), ranked AS (SELECT *,ROW_NUMBER() OVER(PARTITION BY risk_segment ORDER BY rolling_3h_fraud_rate DESC) rn FROM q)
SELECT * FROM ranked WHERE rn=1 ORDER BY rolling_3h_fraud_rate DESC;
