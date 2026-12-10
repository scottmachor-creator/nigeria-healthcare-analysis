SELECT d.department_name,
       COUNT(v.length_of_stay_days)          AS admitted_patients,
       ROUND(AVG(v.length_of_stay_days), 1)  AS avg_days,
       MIN(v.length_of_stay_days)            AS shortest,
       MAX(v.length_of_stay_days)            AS longest
FROM visits_clean v
JOIN departments d ON v.department_id = d.department_id
WHERE v.length_of_stay_days IS NOT NULL
GROUP BY d.department_name
ORDER BY avg_days DESC;

SELECT h.hospital_name,
       COUNT(*)                                     AS admitted,
       COUNT(*) FILTER (WHERE v.outcome = 'Died')   AS died,
       ROUND(100.0 * COUNT(*) FILTER (WHERE v.outcome = 'Died')
             / COUNT(*), 1)                         AS death_rate_pct
FROM visits_clean v
JOIN hospitals h ON v.hospital_id = h.hospital_id
WHERE v.admission_date IS NOT NULL
GROUP BY h.hospital_name
ORDER BY death_rate_pct DESC;