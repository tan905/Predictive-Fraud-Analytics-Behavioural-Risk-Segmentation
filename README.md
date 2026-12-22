# Predictive-Fraud-Analytics-Behavioural-Risk-Segmentation
Fraud represents well under 1% of card transactions. The Fraud Operations team needs a calibrated risk score, segment-level risk profiles and an interactive threshold tool so that alert volumes, analyst workload and fraud losses can be balanced with evidence instead of guesswork.
An end-to-end, reproducible fraud analytics pipeline that transforms raw credit card transaction data into behavioural risk segments, calibrated fraud probabilities, relational SQL risk views, statistical validation models, and an interactive executive dashboard.

---

## Project Overview

| Attribute | Details |
| :--- | :--- |
| **Dataset** | [Kaggle Credit Card Fraud Detection](https://www.kaggle.com/datasets/mlg-ulb/creditcardfraud) (`creditcard.csv`) |
| **Raw Dimensions** | 284,807 rows × 31 columns (492 fraud cases; ~0.172% fraud rate) |
| **Tech Stack** | Python (Pandas, NumPy, Scikit-learn, imbalanced-learn, Joblib) · MySQL · Microsoft Excel · Power BI |
| **Models Compared** | Logistic Regression vs. Histogram Gradient Boosting |
| **Validation Strategy** | 5-Fold Stratified Cross-Validation (Out-of-Fold probabilities) |
| **Primary Metrics** | PR-AUC, ROC-AUC, Precision, Recall, False Positive Rate (FPR) |

> **Why Accuracy Is Excluded:** Because legitimate transactions make up >99.8% of the dataset, a naive model predicting "not fraud" achieves 99.8% accuracy while catching zero fraud. Evaluation focuses on **PR-AUC**, **ROC-AUC**, and threshold-level trade-offs between **Recall** and **False Positive Rate**.

---

## Repository Structure

```text
visa-fraud-analytics/
├── data/
│   ├── raw/                             # Place creditcard.csv here (ignored in Git)
│   └── processed/                       # Cleaned CSVs, Parquet files & scored outputs
│       ├── scored_transactions.csv
│       ├── segment_risk_profile.csv
│       └── threshold_curve.csv
├── models/
│   ├── fraud_model.joblib               # Serialized best-performing model
│   ├── robust_scaler.joblib             # Fitted RobustScaler artifact
│   └── kmeans_segments.joblib           # Fitted K-Means (20 clusters) artifact
├── notebooks/
│   ├── 01_data_preparation.ipynb        # Audit, cleaning, feature engineering, K-Means, scaling, SMOTE
│   └── 02_risk_scoring.ipynb            # 5-fold CV, model comparison, OOF scoring & threshold analysis
├── sql/
│   ├── 01_schema_and_load.sql           # Database schema, primary keys, indexes & data ingestion
│   └── 02_fraud_analytics_views.sql     # Analytical views (fraud_txn, segment_profile, hourly risk)
├── excel/
│   └── fraud_statistical_validation.xlsx # Z-test hypothesis testing, dynamic top-50 risk lookup & golden totals
├── powerbi/
│   └── visa_fraud_dashboard.pbix        # Multi-page interactive Power BI report (Star Schema + DAX)
├── reports/
│   └── week1_data_quality_report.md     # Data quality audit, methodology & key findings
├── results/
├── README.md
└── requirements.txt
```

---

## End-to-End 4-Week Pipeline

### Week 1: Data Cleaning, Segmentation & Risk Scoring (Python)
* **Data Audit & Cleaning (`01_data_preparation.ipynb`):** Recorded missing values and exact duplicates, deduplicated the raw dataset, and generated a unique `txn_id` for every transaction.
* **Feature Engineering:** Created cyclical and temporal features: `Hour_Index`, `Hour_of_Day`, `Day_Index`, `Hour_Sin`, and `Hour_Cos`.
* **Behavioural Risk Segmentation:** Applied **K-Means (20 clusters)** strictly on PCA features `V1–V28` (excluding the target `Class`) to group transactions into 20 behavioural risk segments.
* **Leakage-Free Preprocessing:** Performed a stratified train/test split, applied `RobustScaler` to numerical features, and applied **SMOTE** strictly to the training folds only.
* **Model Training & Threshold Analysis (`02_risk_scoring.ipynb`):** Compared **Logistic Regression** and **Histogram Gradient Boosting** using **5-fold stratified cross-validation**, generated out-of-fold (OOF) fraud probabilities for all transactions, and exported the threshold curve (`0.00` to `1.00`).

### Week 2: Relational Database Design & SQL Risk Analytics (MySQL)
* **Schema & Optimization (`01_schema_and_load.sql`):** Created normalized relational tables with `txn_id` primary keys, foreign key constraints linking transactions to behavioural segments, and indexes on `segment_id`, `Class`, and `Hour_of_Day` for fast querying.
* **Analytical Views (`02_fraud_analytics_views.sql`):** Built reusable views including:
  * `fraud_txn`: Filtered high-risk and confirmed fraud transactions with model probability scores.
  * `segment_profile`: Aggregated transaction volume, fraud count, fraud rate, average amount, and mean risk score across all 20 behavioural segments.
  * **Cross-Tool Reconciliation:** Validated row counts, fraud totals, and transaction dollar sums against Python outputs to ensure golden total consistency.

### Week 3: Statistical Validation & Risk Ranking (Microsoft Excel)
* **Hypothesis Testing (`fraud_statistical_validation.xlsx`):** Conducted two-proportion / mean **z-tests** to verify whether fraud rates and transaction amounts in high-risk behavioural segments are statistically significant compared to the overall population baseline.
* **Dynamic Top-50 Risk Ranking:** Built an automated lookup table using `INDEX`, `MATCH`, `LARGE`, `VAR`, and `IF` formulas to dynamically surface the top 50 highest-risk transactions and flag threshold breaches.
* **Executive Checklists:** Cross-checked Excel summary metrics against MySQL views to confirm zero variance across platforms.
-- 
<table>
  <tr>
    <td width="50%" align="center">
     <img width="1366" height="768" alt="Screenshot (134)" src="https://github.com/user-attachments/assets/1c956cb7-4b00-4540-ac9c-c4ad023d8e7c" />
    </td>
    <td width="50%" align="center">
     <img width="1366" height="768" alt="Screenshot (135)" src="https://github.com/user-attachments/assets/b430ac23-1e20-4c87-b9b6-e730365eba94" />
    </td>
  </tr>
</table>
--

### Week 4: Interactive Fraud Monitoring Dashboard (Power BI)
* **Data Modeling (`visa_fraud_dashboard.pbix`):** Connected scored transaction outputs and SQL views into a **Star Schema** using Power Query (M Language), custom DAX measures, and a dedicated calendar/time dimension table.
* **Dashboard Views:**
  * **Executive Overview:** Total Transactions, Total Fraud Cases, Fraud Rate %, Total Financial Exposure, and PR-AUC / ROC-AUC summary cards.
  * **Behavioural Segment Heatmap:** Risk concentration across the 20 K-Means clusters (`segment_profile`).
  * **Threshold Simulator:** Interactive slicer to inspect the real-time trade-off between **Recall (Fraud Caught)**, **Precision**, and **False Positive Rate (Customer Friction)** across thresholds `0.00–1.00`.
  * **Temporal Patterns:** Hourly and daily fraud trends powered by `Hour_of_Day` and `Day_Index`.

<table>
  <tr>
    <td width="50%" align="center">
      <b>Page 1: Filters</b><br />
      <img width="1366" height="768" alt="Screenshot (125)" src="https://github.com/user-attachments/assets/fd9b51ed-1b59-40f2-973c-711097c45756" />
    </td>
    <td width="50%" align="center">
      <b>Page 2: Executive Summary</b><br />
    <img width="1366" height="768" alt="Screenshot (126)" src="https://github.com/user-attachments/assets/7f082e54-63d5-4d45-b4d1-5f86ca1fd028" />
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <b>Page 3: Executive Summary</b><br />
      <img width="1366" height="768" alt="Screenshot (127)" src="https://github.com/user-attachments/assets/636c7a6d-7fcc-470a-abc9-5fdbc3007b53" />
    </td>
    <td width="50%" align="center">
      <b>Page 4: Executive Summary</b><br />
      <img width="1366" height="768" alt="Screenshot (128)" src="https://github.com/user-attachments/assets/d0b53564-f7b6-4982-96f5-9cb887d69a3b" />
    </td>
  </tr>
</table>

---
---

---

## Results

### Model Performance Comparison (5-Fold Stratified Cross-Validation)
> **Note:** Replace the placeholders below with the exact printed outputs from `notebooks/02_risk_scoring.ipynb` once executed on `creditcard.csv`.

| Model | PR-AUC | ROC-AUC | Selected Threshold | Precision | Recall | False Positive Rate (FPR) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Logistic Regression** | `[e.g., 0.XX]` | `[e.g., 0.XX]` | `[e.g., 0.XX]` | `[e.g., 0.XX]` | `[e.g., 0.XX]` | `[e.g., 0.XX]` |
| **Histogram Gradient Boosting** | `[e.g., 0.XX]` | `[e.g., 0.XX]` | `[e.g., 0.XX]` | `[e.g., 0.XX]` | `[e.g., 0.XX]` | `[e.g., 0.XX]` |

### Key Analytical Findings
* **Class Imbalance Handled Without Leakage:** By applying `RobustScaler` and **SMOTE** strictly within training folds and evaluating with out-of-fold (OOF) probabilities, the pipeline avoids inflating scores on the rare fraud class (~0.172% of raw transactions).
* **Behavioural Risk Segmentation:** Unsupervised **K-Means (20 clusters)** trained purely on `V1–V28` (excluding `Class`) successfully isolates distinct transaction profiles, revealing which behavioural segments carry disproportionately high fraud rates and financial exposure.
* **Threshold Trade-Off Visibility:** Exporting the full threshold curve (`0.00–1.00`) allows business stakeholders to tune the decision boundary dynamically—balancing fraud capture (**Recall**) against false alarms (**FPR** / customer friction).
* **Statistical Validation & Cross-Tool Reconciliation:** Excel hypothesis testing (**z-tests**) confirms statistically significant risk differences across high-risk segments, while transaction counts, fraud totals, and dollar amounts reconcile consistently across Python, MySQL, Excel, and Power BI.

---

## Conclusion

This project delivers a reproducible, production-style fraud analytics workflow spanning the full data lifecycle—from raw data auditing and machine learning in **Python**, to relational modeling and view optimization in **MySQL**, statistical hypothesis validation in **Excel**, and interactive executive monitoring in **Power BI**.

By prioritizing **PR-AUC**, **ROC-AUC**, and threshold-level **Recall vs. FPR** trade-offs over misleading accuracy metrics, the solution provides both technical rigor and actionable decision support. Risk analysts can immediately identify high-risk behavioural segments, inspect the top 50 highest-risk transactions, and adjust alert thresholds to align with operational review capacity.

---

## Future Planning

### Short-Term Enhancements (Next Iteration)
* **Model Explainability (SHAP):** Integrate SHAP summary and force plots to explain which PCA features (`V1–V28`) and temporal signals drive individual fraud alerts.
* **Cost-Sensitive Threshold Optimization:** Incorporate actual dollar-value transaction amounts and estimated false-positive review costs to compute an optimal **expected-profit / minimum-loss threshold**.
* **Automated Data Quality Checks:** Add automated schema and drift validation using **Great Expectations** or `pytest` before downstream SQL ingestion.

### Long-Term Production Roadmap
* **Real-Time Scoring API:** Wrap the serialized `fraud_model.joblib`, `robust_scaler.joblib`, and `kmeans_segments.joblib` artifacts inside a **FastAPI** service for real-time transaction scoring.
* **Containerization & CI/CD:** Dockerize the entire Python-to-MySQL pipeline and automate notebook execution and testing with **GitHub Actions**.
* **Continuous Monitoring & Retraining:** Implement drift monitoring (Population Stability Index on `V1–V28` and segment distributions) to trigger scheduled model retraining as fraud patterns evolve.
