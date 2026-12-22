-- 1. Create and select the database (Fixes Error 1046)
CREATE DATABASE IF NOT EXISTS fraud_project;
USE fraud_project;

-- 2. Drop existing views and tables (MySQL syntax without CASCADE)
DROP VIEW IF EXISTS vw_fraud_txn_bi, vw_peak_fraud_hours, vw_volume_spikes, vw_segment_hour_rolling;
DROP TABLE IF EXISTS fraud_txn, segment_profile;

-- 3. Create tables
CREATE TABLE fraud_txn (
 txn_id BIGINT PRIMARY KEY, time_seconds INTEGER NOT NULL, day_index SMALLINT NOT NULL,
 hour_index SMALLINT NOT NULL CHECK(hour_index BETWEEN 0 AND 47),
 hour_of_day SMALLINT NOT NULL CHECK(hour_of_day BETWEEN 0 AND 23),
 amount NUMERIC(12,2) NOT NULL CHECK(amount>=0), risk_segment VARCHAR(10) NOT NULL,
 is_fraud SMALLINT NOT NULL CHECK(is_fraud IN (0,1)),
 fraud_probability NUMERIC(8,6) NOT NULL CHECK(fraud_probability BETWEEN 0 AND 1),
 risk_score NUMERIC(6,2) NOT NULL);

CREATE TABLE segment_profile (
    risk_segment VARCHAR(10) PRIMARY KEY, 
    txn_count INTEGER, 
    fraud_count INTEGER,
    total_amount NUMERIC(14,2), 
    avg_amount NUMERIC(12,4), 
    fraud_loss NUMERIC(14,2),
    avg_fraud_probability NUMERIC(10,6), 
    fraud_rate NUMERIC(10,6),
    risk_lift NUMERIC(10,4), 
    risk_tier VARCHAR(10)
);

-- 4. Create indexes
CREATE INDEX idx_txn_segment_hour ON fraud_txn(risk_segment, hour_index);
CREATE INDEX idx_txn_hour_of_day ON fraud_txn(hour_of_day);
CREATE INDEX idx_txn_probability ON fraud_txn(fraud_probability);

ANALYZE TABLE fraud_txn;
SELECT COUNT(*) AS transactions, SUM(is_fraud) AS fraud_count,
       SUM(CASE WHEN is_fraud=1 THEN amount ELSE 0 END) AS total_fraud_loss
FROM fraud_txn;

-- 
SELECT 
    COUNT(*) AS transactions, 
    SUM(is_fraud) AS fraud_count,
    SUM(CASE WHEN is_fraud = 1 THEN amount ELSE 0 END) AS total_fraud_loss
FROM fraud_txn;