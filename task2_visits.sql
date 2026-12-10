SELECT DATE_TRUNC('month', visit_date)::date AS visit_month,
       COUNT(*) AS visits
FROM visits_clean
GROUP BY visit_month
ORDER BY visit_month;


SELECT EXTRACT(MONTH FROM visit_date) AS month_no,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM visit_date) = 2024) AS visits_2024,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM visit_date) = 2025) AS visits_2025,
       ROUND(
         100.0 * (COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM visit_date) = 2025)
                - COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM visit_date) = 2024))
               / COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM visit_date) = 2024)
       , 1) AS growth_pct
FROM visits_clean
GROUP BY month_no
ORDER BY month_no;


SELECT EXTRACT(YEAR FROM v.visit_date) AS visit_year,
       COUNT(*)                                            AS all_hospitals,
       COUNT(*) FILTER (WHERE h.hospital_name NOT LIKE '%Kaduna%') AS without_kaduna,
       COUNT(*) FILTER (WHERE h.hospital_name LIKE '%Kaduna%')     AS kaduna_only
FROM visits_clean v
JOIN hospitals h ON v.hospital_id = h.hospital_id
GROUP BY visit_year
ORDER BY visit_year;


SELECT h.hospital_name,
       COUNT(*) AS total_visits,
       COUNT(DISTINCT DATE_TRUNC('month', v.visit_date)) AS months_open,
       ROUND(COUNT(*)::numeric
             / COUNT(DISTINCT DATE_TRUNC('month', v.visit_date)), 1) AS visits_per_month
FROM visits_clean v
JOIN hospitals h ON v.hospital_id = h.hospital_id
GROUP BY h.hospital_name
ORDER BY visits_per_month DESC;