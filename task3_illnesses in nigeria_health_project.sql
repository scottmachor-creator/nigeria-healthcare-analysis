SELECT d.diagnosis_name,
       d.category,
       COUNT(*) AS visits,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_visits
FROM visit_diagnoses vd
JOIN diagnoses d ON vd.diagnosis_id = d.diagnosis_id
WHERE vd.is_primary
GROUP BY d.diagnosis_name, d.category
ORDER BY visits DESC
LIMIT 10;

SELECT EXTRACT(MONTH FROM v.visit_date) AS month_no,
       COUNT(*) FILTER (WHERE d.diagnosis_name = 'Malaria') AS malaria_visits,
       COUNT(*) AS all_visits,
       ROUND(100.0 * COUNT(*) FILTER (WHERE d.diagnosis_name = 'Malaria')
             / COUNT(*), 1) AS malaria_pct
FROM visits_clean v
JOIN visit_diagnoses vd ON v.visit_id = vd.visit_id AND vd.is_primary
JOIN diagnoses d        ON vd.diagnosis_id = d.diagnosis_id
GROUP BY month_no
ORDER BY month_no;

WITH zone_illness AS (
    SELECT h.geopolitical_zone,
           d.diagnosis_name,
           COUNT(*) AS visits,
           ROUND(100.0 * COUNT(*)
                 / SUM(COUNT(*)) OVER (PARTITION BY h.geopolitical_zone), 1) AS pct_of_zone,
           RANK() OVER (PARTITION BY h.geopolitical_zone
                        ORDER BY COUNT(*) DESC) AS rank_in_zone
    FROM visits_clean v
    JOIN hospitals h        ON v.hospital_id = h.hospital_id
    JOIN visit_diagnoses vd ON v.visit_id = vd.visit_id AND vd.is_primary
    JOIN diagnoses d        ON vd.diagnosis_id = d.diagnosis_id
    GROUP BY h.geopolitical_zone, d.diagnosis_name
)
SELECT *
FROM zone_illness
WHERE rank_in_zone <= 3
ORDER BY geopolitical_zone, rank_in_zone;