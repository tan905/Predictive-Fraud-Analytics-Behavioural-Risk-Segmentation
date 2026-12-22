-- Query 2: dense segment x hour grid, 24-hour trailing baseline.
WITH params AS (SELECT 4.0::numeric spike_multiplier,24 baseline_hours,12 min_history_hours,20 min_volume),
grid AS (SELECT s.risk_segment,h.hour_index FROM (SELECT DISTINCT risk_segment FROM fraud_txn) s CROSS JOIN generate_series(0,47) h(hour_index)),
hourly AS (
 SELECT g.risk_segment,g.hour_index,COUNT(t.txn_id) txn_count,COALESCE(SUM(t.is_fraud),0) fraud_count,COALESCE(SUM(t.amount),0) txn_amount
 FROM grid g LEFT JOIN fraud_txn t USING(risk_segment,hour_index) GROUP BY 1,2),
baseline AS (
 SELECT h.*,AVG(txn_count) OVER(PARTITION BY risk_segment ORDER BY hour_index ROWS BETWEEN 24 PRECEDING AND 1 PRECEDING) baseline_avg,
        COUNT(*) OVER(PARTITION BY risk_segment ORDER BY hour_index ROWS BETWEEN 24 PRECEDING AND 1 PRECEDING) history_hours,
        LAG(txn_count,24) OVER(PARTITION BY risk_segment ORDER BY hour_index) same_hour_prev_day
 FROM hourly h),
scored AS (SELECT b.*,ROUND(txn_count/NULLIF(baseline_avg,0),2) spike_ratio,
 ROUND((txn_count-baseline_avg)/NULLIF(baseline_avg,0)*100,1) pct_change FROM baseline b)
SELECT s.risk_segment,s.hour_index,s.hour_index%24 hour_of_day,s.txn_count,ROUND(s.baseline_avg,1) baseline_avg,
 s.spike_ratio,s.pct_change,s.same_hour_prev_day,s.fraud_count,sp.risk_tier,
 CASE WHEN s.same_hour_prev_day IS NOT NULL AND s.txn_count>=p.spike_multiplier*s.same_hour_prev_day
 THEN 'Spike vs baseline AND vs same hour yesterday' ELSE 'Spike vs baseline only' END spike_type
FROM scored s CROSS JOIN params p LEFT JOIN segment_profile sp USING(risk_segment)
WHERE s.history_hours>=p.min_history_hours AND s.txn_count>=p.min_volume AND s.spike_ratio>=p.spike_multiplier
ORDER BY s.spike_ratio DESC;
