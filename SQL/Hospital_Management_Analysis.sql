CREATE DATABASE hospital_management;
USE hospital_management;

#COUNTING HOW MANY ROWS IN THE DATA
SELECT COUNT(*) AS total_records FROM healthcare_raw;

#TOP 10 ROWS
SELECT * FROM healthcare_raw LIMIT 10;

#CHECKING MISSING VALUES
SELECT
    COUNT(*) AS total_records,
    SUM(Name IS NULL) AS missing_name,
    SUM(Age IS NULL) AS missing_age,
    SUM(Gender IS NULL) AS missing_gender,
    SUM(`Blood Type` IS NULL) AS missing_blood_type,
    SUM(`Medical Condition` IS NULL) AS missing_condition,
    SUM(`Date of Admission` IS NULL) AS missing_admission_date,
    SUM(Doctor IS NULL) AS missing_doctor,
    SUM(Hospital IS NULL) AS missing_hospital,
    SUM(`Insurance Provider` IS NULL) AS missing_insurance,
    SUM(`Billing Amount` IS NULL) AS missing_billing,
    SUM(`Room Number` IS NULL) AS missing_room,
    SUM(`Admission Type` IS NULL) AS missing_admission_type,
    SUM(`Discharge Date` IS NULL) AS missing_discharge_date,
    SUM(Medication IS NULL) AS missing_medication,
    SUM(`Test Results` IS NULL) AS missing_test_results
FROM healthcare_raw;

#IDENTIFY DUPLICATE RECORDS - 534
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT CONCAT_WS('|',
        Name,
        Age,
        Gender,
        `Blood Type`,
        `Medical Condition`,
        `Date of Admission`,
        Doctor,
        Hospital,
        `Insurance Provider`,
        `Billing Amount`,
        `Room Number`,
        `Admission Type`,
        `Discharge Date`,
        Medication,
        `Test Results`
    )) AS unique_records
FROM healthcare_raw;

#IDENTIFYING REPEATED ADMISSION DETAILS
SELECT
    Name,
    Age,
    Hospital,
    `Date of Admission`,
    COUNT(*) AS duplicate_count
FROM healthcare_raw
GROUP BY
    Name, Age, Hospital, `Date of Admission`
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
LIMIT 10;

#IDENTIFYING EXACT DUPLICATES
SELECT
    Name,
    Age,
    Gender,
    `Blood Type`,
    `Medical Condition`,
    `Date of Admission`,
    Doctor,
    Hospital,
    `Insurance Provider`,
    `Billing Amount`,
    `Room Number`,
    `Admission Type`,
    `Discharge Date`,
    Medication,
    `Test Results`,
    COUNT(*) AS occurrenceS
FROM healthcare_raw
GROUP BY
    Name, Age, Gender, `Blood Type`,
    `Medical Condition`, `Date of Admission`,
    Doctor, Hospital, `Insurance Provider`,
    `Billing Amount`, `Room Number`,
    `Admission Type`, `Discharge Date`,
    Medication, `Test Results`
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

SELECT
    COUNT(*) AS duplicate_groups,
    SUM(occurrences) AS records_in_duplicate_groups,
    SUM(occurrences - 1) AS excess_duplicate_rows
FROM (
    SELECT COUNT(*) AS occurrences
    FROM healthcare_raw
    GROUP BY
        Name, Age, Gender, `Blood Type`,
        `Medical Condition`, `Date of Admission`,
        Doctor, Hospital, `Insurance Provider`,
        `Billing Amount`, `Room Number`,
        `Admission Type`, `Discharge Date`,
        Medication, `Test Results`
    HAVING COUNT(*) > 1
) AS duplicates;

#NEGATIVE BILLING
SELECT
    COUNT(*) AS negative_billing_records,
    MIN(`Billing Amount`) AS minimum_billing,
    MAX(`Billing Amount`) AS maximum_billing,
    SUM(`Billing Amount`) AS total_negative_billing
FROM healthcare_raw
WHERE `Billing Amount` < 0;
SELECT *
FROM healthcare_raw
WHERE `Billing Amount` < 0
LIMIT 20;

#CHECK DATA CONSISTENCY
SELECT
    COUNT(*) AS invalid_date_records
FROM healthcare_raw
WHERE `Discharge Date` < `Date of Admission`;
SELECT
    MIN(DATEDIFF(`Discharge Date`, `Date of Admission`)) AS minimum_stay_days,
    MAX(DATEDIFF(`Discharge Date`, `Date of Admission`)) AS maximum_stay_days,
    ROUND(AVG(DATEDIFF(`Discharge Date`, `Date of Admission`)), 2) AS average_stay_days
FROM healthcare_raw;


#CLEANED TABLE....
CREATE TABLE healthcare_cleaned AS SELECT DISTINCT * FROM healthcare_raw;
SELECT COUNT(*) AS cleaned_records FROM healthcare_cleaned;

#BILLING VALIDATION
ALTER TABLE healthcare_cleaned
ADD COLUMN Billing_Status VARCHAR(30);
SET SQL_SAFE_UPDATES = 0;

UPDATE healthcare_cleaned
SET Billing_Status = CASE
    WHEN `Billing Amount` < 0 THEN 'Review Required'
    ELSE 'Valid'
END;

SET SQL_SAFE_UPDATES = 1;

SELECT
    Billing_Status,
    COUNT(*) AS record_count
FROM healthcare_cleaned
GROUP BY Billing_Status;


#CLEANED TABLE
SELECT
    COUNT(*) AS total_records,
    SUM(`Billing Amount` < 0) AS negative_billing,
    SUM(`Billing Amount` >= 0) AS non_negative_billing,
    COUNT(DISTINCT Hospital) AS total_hospitals,
    COUNT(DISTINCT Doctor) AS total_doctors,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing
FROM healthcare_cleaned;


#ANALYZING 
#ADMISSION OVERVIEW
SELECT
    COUNT(*) AS total_admissions,
    COUNT(DISTINCT Hospital) AS unique_hospitals,
    COUNT(DISTINCT Doctor) AS unique_doctors,
    ROUND(AVG(Age), 2) AS average_patient_age,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing
FROM healthcare_cleaned;

#GENDER WISE ADMISSION
SELECT
    Gender,
    COUNT(*) AS total_admissions,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM healthcare_cleaned),2) AS admission_percentage,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing
FROM healthcare_cleaned
GROUP BY Gender
ORDER BY total_admissions DESC;

#MEDICAL CONDITON
SELECT
    `Medical Condition`,
    COUNT(*) AS total_admissions,
    ROUND(AVG(Age), 2) AS average_age,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing
FROM healthcare_cleaned
GROUP BY `Medical Condition`
ORDER BY total_admissions DESC;

#ADMISSION TYPE
SELECT
    `Admission Type`,
    COUNT(*) AS total_admissions,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM healthcare_cleaned),2) AS admission_percentage,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(AVG(DATEDIFF(`Discharge Date`, `Date of Admission`)), 2) AS average_stay_days
FROM healthcare_cleaned
GROUP BY `Admission Type`
ORDER BY total_admissions DESC;

#MONTHLY ADMISSION
SELECT
    DATE_FORMAT(`Date of Admission`, '%Y-%m') AS admission_month,
    COUNT(*) AS total_admissions,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing
FROM healthcare_cleaned
GROUP BY DATE_FORMAT(`Date of Admission`, '%Y-%m')
ORDER BY admission_month;

#INSURANCE PROVIDER
SELECT
    `Insurance Provider`,
    COUNT(*) AS total_admissions,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(MIN(`Billing Amount`), 2) AS minimum_billing,
    ROUND(MAX(`Billing Amount`), 2) AS maximum_billing
FROM healthcare_cleaned
GROUP BY `Insurance Provider`
ORDER BY total_billing DESC;

#HOSPITAL WISE BILLING
SELECT
    Hospital,
    COUNT(*) AS total_admissions,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing
FROM healthcare_cleaned
GROUP BY Hospital
ORDER BY total_billing DESC
LIMIT 10;

#MEDICATION ANALYSIS
SELECT
    Medication,
    COUNT(*) AS total_admissions,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing
FROM healthcare_cleaned
GROUP BY Medication
ORDER BY total_admissions DESC;

#TEST RESULT 
SELECT
    `Test Results`,
    COUNT(*) AS total_admissions,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM healthcare_cleaned), 2
    ) AS admission_percentage,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing
FROM healthcare_cleaned
GROUP BY `Test Results`
ORDER BY total_admissions DESC;

#AGE GROUP
SELECT
    CASE
        WHEN Age < 18 THEN 'Below 18'
        WHEN Age BETWEEN 18 AND 30 THEN '18-30'
        WHEN Age BETWEEN 31 AND 45 THEN '31-45'
        WHEN Age BETWEEN 46 AND 60 THEN '46-60'
        ELSE 'Above 60'
    END AS age_group,
    COUNT(*) AS total_admissions,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(AVG(Age), 2) AS average_age
FROM healthcare_cleaned
GROUP BY age_group
ORDER BY MIN(Age);

#LENGTH OF STAY
SELECT
    CASE
        WHEN DATEDIFF(`Discharge Date`, `Date of Admission`) <= 7
            THEN '1-7 Days'
        WHEN DATEDIFF(`Discharge Date`, `Date of Admission`) <= 14
            THEN '8-14 Days'
        WHEN DATEDIFF(`Discharge Date`, `Date of Admission`) <= 21
            THEN '15-21 Days'
        ELSE '22-30 Days'
    END AS stay_category,
    COUNT(*) AS total_admissions,
    ROUND(AVG(DATEDIFF(`Discharge Date`, `Date of Admission`)), 2)
        AS average_stay_days,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing
FROM healthcare_cleaned
GROUP BY stay_category
ORDER BY MIN(DATEDIFF(`Discharge Date`, `Date of Admission`));

#ABOVE AVERAGE BILLING
SELECT
    COUNT(*) AS above_average_records,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing_of_group,
    ROUND(MAX(`Billing Amount`), 2) AS highest_billing,
    ROUND(MIN(`Billing Amount`), 2) AS lowest_billing
FROM healthcare_cleaned
WHERE `Billing Amount` > (
    SELECT AVG(`Billing Amount`)
    FROM healthcare_cleaned);
    
#TOP 10 HIGHEST BILLING
SELECT
    Name,
    Age,
    Hospital,
    `Medical Condition`,
    `Date of Admission`,
    `Billing Amount`
FROM healthcare_cleaned
ORDER BY `Billing Amount` DESC
LIMIT 10;

#YEAR WISE ADMISSION AND BILLING
SELECT
    YEAR(`Date of Admission`) AS admission_year,
    COUNT(*) AS total_admissions,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(AVG(DATEDIFF(`Discharge Date`, `Date of Admission`)), 2) AS average_stay_days
FROM healthcare_cleaned
GROUP BY YEAR(`Date of Admission`)
ORDER BY admission_year;

#BLOOD GROUP 
SELECT
    `Blood Type`,
    COUNT(*) AS total_admissions,
    ROUND(
        COUNT(*) * 100.0 /(SELECT COUNT(*) FROM healthcare_cleaned),2) AS admission_percentage,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing
FROM healthcare_cleaned
GROUP BY `Blood Type`
ORDER BY total_admissions DESC;

#JOINS
SELECT
    a.medical_condition,
    a.total_admissions,
    b.average_billing
FROM
(
    SELECT
        `Medical Condition` AS medical_condition,
        COUNT(*) AS total_admissions
    FROM healthcare_cleaned
    GROUP BY `Medical Condition`) AS a INNER JOIN
(
    SELECT
        `Medical Condition` AS medical_condition,
        ROUND(AVG(`Billing Amount`), 2) AS average_billing
    FROM healthcare_cleaned
    GROUP BY `Medical Condition`) AS b
ON a.medical_condition = b.medical_condition
ORDER BY a.total_admissions DESC;

#-----------------------------------------------------------------------------------------------------------------------------------#
#MEDICAL CONDITION SUMMARY
CREATE OR REPLACE VIEW vw_medical_condition_summary AS
SELECT
    `Medical Condition` AS medical_condition,
    COUNT(*) AS total_admissions,
    ROUND(AVG(Age), 2) AS average_age,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing
FROM healthcare_cleaned
GROUP BY `Medical Condition`;

SELECT * FROM vw_medical_condition_summary
ORDER BY total_admissions DESC;


#HOSPITAL ADMISSION SUMMARY
CREATE OR REPLACE VIEW vw_hospital_admission_summary AS
SELECT
    Hospital,
    COUNT(*) AS total_admissions,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing
FROM healthcare_cleaned
GROUP BY Hospital;

SELECT * FROM vw_hospital_admission_summary
ORDER BY total_admissions DESC
LIMIT 10;

#YEARLY BILLING SUMMARY
CREATE OR REPLACE VIEW vw_yearly_billing_summary AS
SELECT
    YEAR(`Date of Admission`) AS admission_year,
    COUNT(*) AS total_admissions,
    ROUND(SUM(`Billing Amount`), 2) AS total_billing,
    ROUND(AVG(`Billing Amount`), 2) AS average_billing
FROM healthcare_cleaned
GROUP BY YEAR(`Date of Admission`);

SELECT *
FROM vw_yearly_billing_summary
ORDER BY admission_year;

#FINAL VALIDATION
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT Name) AS distinct_names,
    SUM(CASE
        WHEN Billing_Status = 'Valid' THEN 1
        ELSE 0
    END) AS valid_records,
    SUM(CASE
        WHEN Billing_Status = 'Review Required' THEN 1
        ELSE 0
    END) AS review_required_records
FROM healthcare_cleaned;