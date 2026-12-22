-- Query 3: one-sample proportion Z-test by hour; Bonferroni correction for 24 tests.
WITH overall AS (SELECT SUM(is_fraud)::numeric/COUNT(*) p0 FROM fraud_txn),
by_hour AS (SELECT hour_of_day,COUNT(*) n,SUM(is_fraud) frauds,SUM(is_fraud)::numeric/COUNT(*) p_hat,
 SUM(CASE WHEN is_fraud=1 THEN amount ELSE 0 END) fraud_loss,AVG(fraud_probability) avg_model_probability
 FROM fraud_txn GROUP BY hour_of_day),
tested AS (SELECT h.*,o.p0,(h.p_hat-o.p0)/SQRT(o.p0*(1-o.p0)/h.n) z_score FROM by_hour h CROSS JOIN overall o)
SELECT hour_of_day,n transactions,frauds,ROUND(p_hat*100,4) fraud_rate_pct,ROUND(p_hat/p0,2) lift_vs_overall,
 ROUND(z_score,2) z_score,CASE WHEN z_score>3.08 THEN 'Elevated (Bonferroni)'
 WHEN z_score>1.96 THEN 'Elevated (95%)' WHEN z_score< -1.96 THEN 'Below normal' ELSE 'Within normal range' END significance,
 ROUND(COALESCE(fraud_loss,0),2) fraud_loss,ROUND(avg_model_probability,6) avg_model_probability,
 RANK() OVER(ORDER BY p_hat DESC) rate_rank,RANK() OVER(ORDER BY fraud_loss DESC NULLS LAST) loss_rank
FROM tested ORDER BY hour_of_day;
