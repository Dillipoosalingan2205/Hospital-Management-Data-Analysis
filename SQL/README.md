# 🏥 Hospital Management Data Analysis – SQL

## 📌 Project Overview

This project focuses on analysing healthcare admission data using **MySQL 8.0.44**. The objective is to clean, validate and analyse raw healthcare data to generate meaningful insights into admissions, patient demographics, medical conditions and billing patterns.

## 🛠️ Tools & Technologies

- 🗄️ MySQL 8.0.44
- 💻 MySQL Workbench
- 📊 SQL – Data Analysis
- 📁 CSV – Source Dataset

## 🔄 SQL Workflow

1. 🏗️ **Database Creation** – Created the `hospital_management` database.
2. 📥 **Data Import** – Imported the source CSV dataset into `healthcare_raw`.
3. 🔍 **Data Validation** – Checked record counts, NULL values and data consistency.
4. 🧹 **Data Cleaning** – Identified and removed exact duplicate records using `SELECT DISTINCT`.
5. 💰 **Billing Classification** – Identified negative billing amounts and classified records using `CASE WHEN`.
6. 📋 **Cleaned Dataset** – Created the `healthcare_cleaned` table for further analysis.
7. 📊 **SQL Analysis** – Developed and executed 16 analytical queries.
8. 📈 **Views Creation** – Created three reusable SQL views.
9. ✅ **Final Validation** – Verified cleaned records and billing classifications.

## 🧹 Data Cleaning Summary

| Metric | Result |
|---|---:|
| 📥 Original Records | 55,500 |
| 🔁 Duplicate Records Removed | 534 |
| ✅ Cleaned Records | 54,966 |
| ✔️ Valid Billing Records | 54,860 |
| ⚠️ Review Required Records | 106 |
| ❌ Missing Values | 0 |

## 📊 SQL Analysis Performed

- 👥 Gender-wise Analysis
- 🩺 Medical Condition Analysis
- 🏥 Hospital-wise Billing Analysis
- 🚑 Admission Type Analysis
- 📅 Monthly & Yearly Admission Trends
- 💳 Insurance Provider Analysis
- 💊 Medication Analysis
- 🧪 Test Results Analysis
- 🎂 Age-group Analysis
- ⏱️ Length-of-stay Analysis
- 💰 Above-average Billing Analysis
- 🏆 Top 10 Highest Billing Records
- 🩸 Blood Type Distribution
- 🔗 JOIN-based Medical Condition Analysis
- 📈 Overall Admission & Billing Summary

## 🗂️ SQL Views Created

1. `vw_medical_condition_summary`
2. `vw_hospital_admission_summary`
3. `vw_yearly_billing_summary`

## 💡 Key Findings

- 📌 Total cleaned records: **54,966**
- 👤 Average recorded age: **51.54 years**
- 💰 Average billing amount: **₹25,544.31**
- 🩺 Arthritis recorded the highest admission count among medical conditions.
- 💵 Obesity recorded the highest average billing among medical conditions.
- 👴 The above-60 age group had the highest number of records.

## 🎯 Conclusion

This project demonstrates practical SQL skills in database creation, data cleaning, data validation and exploratory data analysis. The workflow transforms raw healthcare data into a structured dataset and generates meaningful analytical insights.

---

⚠️ **Disclaimer:** The dataset is synthetic and intended for educational and analytical purposes only.

**Developed using MySQL | Healthcare Data Analytics** 🏥📊
