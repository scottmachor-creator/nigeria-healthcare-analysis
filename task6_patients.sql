WITH visit_patients AS (
    SELECT v.visit_id,
           p.patient_id,
           p.gender,
           EXTRACT(YEAR FROM AGE(DATE '2025-12-31', p.date_of_birth)) AS age
    FROM visits_clean v
    JOIN patients_clean p ON v.patient_id = p.patient_id
)
SELECT CASE
           WHEN age < 13 THEN '1. Child (0-12)'
           WHEN age < 20 THEN '2. Teen (13-19)'
           WHEN age < 40 THEN '3. Young adult (20-39)'
           WHEN age < 60 THEN '4. Middle age (40-59)'
           ELSE '5. Older (60+)'
       END AS age_group,
       COUNT(DISTINCT patient_id)                  AS patients,
       COUNT(*)                                    AS visits,
       COUNT(*) FILTER (WHERE gender = 'Female')   AS female_visits,
       COUNT(*) FILTER (WHERE gender = 'Male')     AS male_visits,
       COUNT(*) FILTER (WHERE gender = 'Unknown')  AS unknown_visits
FROM visit_patients
GROUP BY age_group
ORDER BY age_group;

SELECT insurance_type,
       COUNT(*) AS patients,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_patients
FROM patients_clean
GROUP BY insurance_type
ORDER BY patients DESC;

SELECT h.hospital_name,
       COUNT(*) AS patients,
       COUNT(*) FILTER (WHERE p.insurance_type IN ('NHIA', 'HMO')) AS insured,
       ROUND(100.0 * COUNT(*) FILTER (WHERE p.insurance_type IN ('NHIA', 'HMO'))
             / COUNT(*), 1) AS insured_pct
FROM patients_clean p
JOIN hospitals h ON p.home_hospital_id = h.hospital_id
GROUP BY h.hospital_name
ORDER BY insured_pct DESC;