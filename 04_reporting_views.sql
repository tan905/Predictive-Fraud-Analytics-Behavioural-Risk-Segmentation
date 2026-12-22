-- Run after 01, 02 and 03 definitions are installed/validated.
-- Views below are BI-friendly materialized query interfaces; keep definitions aligned with the standalone scripts.
CREATE OR REPLACE VIEW vw_fraud_txn_bi AS
 SELECT t.*,s.risk_tier,s.fraud_rate AS segment_fraud_rate FROM fraud_txn t JOIN segment_profile s USING(risk_segment);
CREATE OR REPLACE VIEW vw_segment_hour_rolling AS
 WITH h AS (SELECT risk_segment,hour_index,COUNT(*) txn_count,SUM(is_fraud) fraud_count,
  SUM(CASE WHEN is_fraud=1 THEN amount ELSE 0 END) fraud_loss FROM fraud_txn GROUP BY 1,2)
 SELECT *,SUM(txn_count) OVER w txn_3h,SUM(fraud_count) OVER w fraud_3h,
  (SUM(fraud_count) OVER w)::numeric/NULLIF(SUM(txn_count) OVER w,0) rolling_3h_fraud_rate,
  SUM(fraud_loss) OVER w fraud_loss_3h FROM h
 WINDOW w AS(PARTITION BY risk_segment ORDER BY hour_index RANGE BETWEEN 2 PRECEDING AND CURRENT ROW);
CREATE OR REPLACE VIEW vw_volume_spikes AS
 WITH grid AS(SELECT s.risk_segment,h.hour_index FROM(SELECT DISTINCT risk_segment FROM fraud_txn)s CROSS JOIN generate_series(0,47)h(hour_index)),
 hv AS(SELECT g.risk_segment,g.hour_index,COUNT(t.txn_id) txn_count,COALESCE(SUM(t.is_fraud),0) fraud_count
 FROM grid g LEFT JOIN fraud_txn t USING(risk_segment,hour_index) GROUP BY 1,2),
 b AS(SELECT *,AVG(txn_count) OVER(PARTITION BY risk_segment ORDER BY hour_index ROWS BETWEEN 24 PRECEDING AND 1 PRECEDING) baseline_avg,
 COUNT(*) OVER(PARTITION BY risk_segment ORDER BY hour_index ROWS BETWEEN 24 PRECEDING AND 1 PRECEDING) history_hours
 FROM hv)
 SELECT b.*,b.txn_count/NULLIF(b.baseline_avg,0) spike_ratio,s.risk_tier FROM b JOIN segment_profile s USING(risk_segment)
 WHERE history_hours>=12 AND txn_count>=20 AND b.txn_count>=4*b.baseline_avg;
CREATE OR REPLACE VIEW vw_peak_fraud_hours AS
 WITH o AS(SELECT SUM(is_fraud)::numeric/COUNT(*) p0 FROM fraud_txn),h AS(SELECT hour_of_day,COUNT(*) n,SUM(is_fraud) frauds,
 SUM(is_fraud)::numeric/COUNT(*) p_hat,SUM(CASE WHEN is_fraud=1 THEN amount ELSE 0 END) fraud_loss FROM fraud_txn GROUP BY 1)
 SELECT h.*,(p_hat-p0)/SQRT(p0*(1-p0)/n) z_score FROM h CROSS JOIN o;
