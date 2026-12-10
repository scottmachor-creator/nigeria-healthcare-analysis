-- =====================================================================
-- TASK 1: DATA QUALITY CHECK
-- Unity Crest Health Network (fictional practice data)
-- Database: nigeria_health
-- Highlight one query at a time and press F5 to run it.
-- =====================================================================


-- =====================================================================
-- TABLE 1: PATIENTS
-- =====================================================================

-- Check 1: is the state written in different ways?
-- Result: 28 spellings for 14 real states (Problem 1)
SELECT state_of_residence, COUNT(*)
FROM patients
GROUP BY state_of_residence
ORDER BY state_of_residence;

-- Fix preview for state (gives 14 rows, total 3045)
SELECT CASE
           WHEN UPPER(TRIM(state_of_residence)) IN ('FCT', 'F.C.T', 'ABUJA') THEN 'FCT'
           WHEN UPPER(TRIM(state_of_residence)) = 'RIVERS STATE' THEN 'Rivers'
           ELSE INITCAP(TRIM(state_of_residence))
       END AS state_clean,
       COUNT(*)
FROM patients
GROUP BY state_clean
ORDER BY state_clean;

-- Check 2: is gender written in different ways?
-- Result: F, Female, M, Male and 56 empty (Problem 2)
SELECT gender, COUNT(*)
FROM patients
GROUP BY gender
ORDER BY gender;

-- Fix preview for gender (Female 1586, Male 1403, Unknown 56)
SELECT CASE
           WHEN gender IN ('F', 'Female') THEN 'Female'
           WHEN gender IN ('M', 'Male')   THEN 'Male'
           ELSE 'Unknown'
       END AS gender_clean,
       COUNT(*)
FROM patients
GROUP BY gender_clean
ORDER BY gender_clean;

-- Check 3: missing values in every column
-- Result: gender 56, phone 161 missing (Problem 3: phone, noted only)
SELECT COUNT(*)                                AS total_patients,
       COUNT(*) - COUNT(first_name)            AS missing_first_name,
       COUNT(*) - COUNT(last_name)             AS missing_last_name,
       COUNT(*) - COUNT(gender)                AS missing_gender,
       COUNT(*) - COUNT(date_of_birth)         AS missing_dob,
       COUNT(*) - COUNT(phone)                 AS missing_phone,
       COUNT(*) - COUNT(state_of_residence)    AS missing_state,
       COUNT(*) - COUNT(insurance_type)        AS missing_insurance,
       COUNT(*) - COUNT(registration_date)     AS missing_reg_date
FROM patients;

-- Check 4: possible duplicate patients (same name and birthday)
-- Result: 46 groups
SELECT first_name, last_name, date_of_birth,
       COUNT(*) AS times_registered
FROM patients
GROUP BY first_name, last_name, date_of_birth
HAVING COUNT(*) > 1
ORDER BY times_registered DESC, last_name;

-- Check 4b: which of those have a different phone or hospital?
-- Result: only Abimbola Oladipo, so 45 real duplicates (Problem 4)
SELECT first_name, last_name, date_of_birth,
       COUNT(DISTINCT phone)            AS different_phones,
       COUNT(DISTINCT home_hospital_id) AS different_hospitals
FROM patients
GROUP BY first_name, last_name, date_of_birth
HAVING COUNT(*) > 1
   AND (COUNT(DISTINCT phone) > 1 OR COUNT(DISTINCT home_hospital_id) > 1);

-- Check 4c: do the duplicate records have visits?
-- Result: all 45 have 0 visits, so safe to exclude
SELECT p.patient_id,
       p.first_name, p.last_name,
       COUNT(v.visit_id) AS visits
FROM patients p
LEFT JOIN visits v ON v.patient_id = p.patient_id
WHERE p.patient_id IN (
    SELECT MAX(patient_id)
    FROM patients
    GROUP BY first_name, last_name, date_of_birth, phone
    HAVING COUNT(*) > 1
)
GROUP BY p.patient_id, p.first_name, p.last_name
ORDER BY visits DESC;

-- Clean view for patients (3000 rows)
CREATE OR REPLACE VIEW patients_clean AS
SELECT patient_id,
       first_name,
       last_name,
       CASE
           WHEN gender IN ('F', 'Female') THEN 'Female'
           WHEN gender IN ('M', 'Male')   THEN 'Male'
           ELSE 'Unknown'
       END AS gender,
       date_of_birth,
       phone,
       CASE
           WHEN UPPER(TRIM(state_of_residence)) IN ('FCT', 'F.C.T', 'ABUJA') THEN 'FCT'
           WHEN UPPER(TRIM(state_of_residence)) = 'RIVERS STATE' THEN 'Rivers'
           ELSE INITCAP(TRIM(state_of_residence))
       END AS state_of_residence,
       insurance_type,
       registration_date,
       home_hospital_id
FROM patients
WHERE patient_id NOT IN (
    SELECT MAX(patient_id)
    FROM patients
    GROUP BY first_name, last_name, date_of_birth, phone
    HAVING COUNT(*) > 1
);

SELECT COUNT(*) FROM patients_clean;   -- expected 3000


-- =====================================================================
-- TABLE 2: VISITS
-- =====================================================================

-- Check 1: discharged before admitted?
-- Result: 18 rows (Problem 5)
SELECT visit_id, patient_id, visit_type,
       admission_date, discharge_date,
       discharge_date - admission_date AS days_stayed
FROM visits
WHERE discharge_date < admission_date
ORDER BY visit_id;

-- Check 2: visit type and outcome spelling. Result: clean, total 8608
SELECT visit_type, outcome, COUNT(*) AS visits
FROM visits
GROUP BY visit_type, outcome
ORDER BY visit_type, outcome;

-- Check 3: logic checks against other tables. Result: all 0
SELECT 'visit before hospital opened' AS check_name, COUNT(*) AS problems
FROM visits v JOIN hospitals h ON v.hospital_id = h.hospital_id
WHERE v.visit_date < h.opened_date
UNION ALL
SELECT 'visit before patient registered', COUNT(*)
FROM visits v JOIN patients p ON v.patient_id = p.patient_id
WHERE v.visit_date < p.registration_date
UNION ALL
SELECT 'doctor works at a different hospital', COUNT(*)
FROM visits v JOIN doctors d ON v.doctor_id = d.doctor_id
WHERE d.hospital_id <> v.hospital_id
UNION ALL
SELECT 'inpatient with no admission date', COUNT(*)
FROM visits
WHERE visit_type = 'Inpatient' AND admission_date IS NULL
UNION ALL
SELECT 'visit outside Jan 2024 to Dec 2025', COUNT(*)
FROM visits
WHERE visit_date < '2024-01-01' OR visit_date > '2025-12-31';

-- Clean view for visits (adds length of stay and an error flag)
CREATE OR REPLACE VIEW visits_clean AS
SELECT visit_id, patient_id, hospital_id, doctor_id, department_id,
       visit_date, visit_type, admission_date, discharge_date, outcome,
       CASE
           WHEN admission_date IS NULL           THEN NULL
           WHEN discharge_date < admission_date  THEN NULL
           ELSE discharge_date - admission_date
       END AS length_of_stay_days,
       COALESCE(discharge_date < admission_date, FALSE) AS date_error
FROM visits;

-- expected 8608 | 1829 | 18
SELECT COUNT(*), COUNT(length_of_stay_days), COUNT(*) FILTER (WHERE date_error)
FROM visits_clean;

-- Visit types: total and admitted (Emergency 1058/415, Outpatient 6118/0, Inpatient 1432/1432)
SELECT visit_type,
       COUNT(*) AS total,
       COUNT(admission_date) AS admitted
FROM visits
GROUP BY visit_type;


-- =====================================================================
-- TABLE 3: PAYMENTS
-- =====================================================================

-- Check 1: missing values. Result: 34 missing amounts (Problem 6)
SELECT COUNT(*)                            AS total_payments,
       COUNT(*) - COUNT(visit_id)          AS missing_visit,
       COUNT(*) - COUNT(payment_date)      AS missing_date,
       COUNT(*) - COUNT(amount_naira)      AS missing_amount,
       COUNT(*) - COUNT(payment_method)    AS missing_method,
       COUNT(*) - COUNT(payment_status)    AS missing_status
FROM payments;

-- Check 2: payments recorded twice. Result: 25 (Problem 7)
SELECT visit_id, payment_date, amount_naira, payment_method,
       COUNT(*) AS times_recorded
FROM payments
GROUP BY visit_id, payment_date, amount_naira, payment_method
HAVING COUNT(*) > 1
ORDER BY visit_id;

-- Clean view for payments (removes the 25 second copies)
CREATE OR REPLACE VIEW payments_clean AS
SELECT *
FROM payments
WHERE payment_id NOT IN (
    SELECT MAX(payment_id)
    FROM payments
    GROUP BY visit_id, payment_date, amount_naira, payment_method
    HAVING COUNT(*) > 1
);

-- expected 8608 | 8608 (one payment per visit)
SELECT COUNT(*) AS payments, COUNT(DISTINCT visit_id) AS visits_paid
FROM payments_clean;

-- Check 3: method and status values. Result: clean
SELECT payment_method, payment_status, COUNT(*) AS payments
FROM payments_clean
GROUP BY payment_method, payment_status
ORDER BY payment_method, payment_status;


-- =====================================================================
-- TABLE 4: LAB_TESTS
-- =====================================================================

-- Check 1: test names and results. Result: clean
SELECT test_name, result, COUNT(*) AS tests
FROM lab_tests
GROUP BY test_name, result
ORDER BY test_name, result;

-- Check 2: logic checks. Result: all 0
SELECT 'missing values' AS check_name, COUNT(*) AS problems
FROM lab_tests
WHERE visit_id IS NULL OR test_name IS NULL OR test_date IS NULL
   OR result IS NULL OR cost_naira IS NULL
UNION ALL
SELECT 'test date not on visit date', COUNT(*)
FROM lab_tests l JOIN visits v ON l.visit_id = v.visit_id
WHERE l.test_date <> v.visit_date
UNION ALL
SELECT 'cost zero or negative', COUNT(*)
FROM lab_tests
WHERE cost_naira <= 0
UNION ALL
SELECT 'same test twice on one visit', COUNT(*)
FROM (SELECT visit_id, test_name
      FROM lab_tests
      GROUP BY visit_id, test_name
      HAVING COUNT(*) > 1) x;


-- =====================================================================
-- TABLE 5: VISIT_DIAGNOSES
-- =====================================================================

-- Result: all 0
SELECT 'visits with no diagnosis' AS check_name, COUNT(*) AS problems
FROM visits v
WHERE NOT EXISTS (SELECT 1 FROM visit_diagnoses vd WHERE vd.visit_id = v.visit_id)
UNION ALL
SELECT 'visits with no primary diagnosis', COUNT(*)
FROM visits v
WHERE NOT EXISTS (SELECT 1 FROM visit_diagnoses vd
                  WHERE vd.visit_id = v.visit_id AND vd.is_primary)
UNION ALL
SELECT 'visits with more than one primary', COUNT(*)
FROM (SELECT visit_id FROM visit_diagnoses
      WHERE is_primary
      GROUP BY visit_id
      HAVING COUNT(*) > 1) x
UNION ALL
SELECT 'male patients with pregnancy diagnosis', COUNT(*)
FROM visit_diagnoses vd
JOIN visits v          ON vd.visit_id = v.visit_id
JOIN patients_clean p  ON v.patient_id = p.patient_id
WHERE vd.diagnosis_id IN (15, 16) AND p.gender = 'Male';


-- =====================================================================
-- TABLES 6 to 8: HOSPITALS, DEPARTMENTS, DIAGNOSES
-- Checked by eye (right-click > View/Edit Data > All Rows). All clean.
-- Note: Kaduna opened 2024-07-01.
-- =====================================================================


-- =====================================================================
-- TABLE 9: DOCTORS
-- =====================================================================

-- Result: 132 visits before the doctor's hire date (Problem 8)
SELECT 'missing values' AS check_name, COUNT(*) AS problems
FROM doctors
WHERE first_name IS NULL OR last_name IS NULL OR gender IS NULL
   OR grade IS NULL OR department_id IS NULL OR hospital_id IS NULL
   OR hire_date IS NULL
UNION ALL
SELECT 'hired before hospital opened', COUNT(*)
FROM doctors d JOIN hospitals h ON d.hospital_id = h.hospital_id
WHERE d.hire_date < h.opened_date
UNION ALL
SELECT 'doctor with no visits', COUNT(*)
FROM doctors d
WHERE NOT EXISTS (SELECT 1 FROM visits v WHERE v.doctor_id = d.doctor_id)
UNION ALL
SELECT 'visit before doctor was hired', COUNT(*)
FROM visits v JOIN doctors d ON v.doctor_id = d.doctor_id
WHERE v.visit_date < d.hire_date;

-- Which doctors? Result: all 8 Kaduna doctors, 5 share hire date 2025-06-30.
-- Conclusion: hire dates are wrong, visits are right. Noted for HR.
SELECT h.hospital_name,
       d.doctor_id,
       d.hire_date,
       COUNT(*)          AS visits_before_hire,
       MIN(v.visit_date) AS first_visit
FROM visits v
JOIN doctors d   ON v.doctor_id = d.doctor_id
JOIN hospitals h ON d.hospital_id = h.hospital_id
WHERE v.visit_date < d.hire_date
GROUP BY h.hospital_name, d.doctor_id, d.hire_date
ORDER BY h.hospital_name, d.doctor_id;


-- =====================================================================
-- SUMMARY OF FINDINGS
-- 1 patients        State written 28 ways (14 real)     Fixed in patients_clean
-- 2 patients        Gender 2 ways + 56 empty            Fixed (empty = Unknown)
-- 3 patients        161 phones missing                  Noted only
-- 4 patients        45 people registered twice          Removed in patients_clean
-- 5 visits          18 discharge-before-admission       Flagged in visits_clean
-- 6 payments        34 missing amounts                  Noted (revenue understated)
-- 7 payments        25 payments recorded twice          Removed in payments_clean
-- 8 doctors         Kaduna hire dates wrong             Noted for HR
-- Clean: lab_tests, visit_diagnoses, hospitals, departments, diagnoses
-- =====================================================================
