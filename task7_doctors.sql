SELECT h.hospital_name,
       COUNT(DISTINCT v.doctor_id)                       AS doctors,
       COUNT(*)                                          AS visits,
       COUNT(DISTINCT DATE_TRUNC('month', v.visit_date)) AS months_open,
       ROUND(COUNT(*)::numeric
             / COUNT(DISTINCT v.doctor_id)
             / COUNT(DISTINCT DATE_TRUNC('month', v.visit_date)), 1) AS visits_per_doctor_per_month
FROM visits_clean v
JOIN hospitals h ON v.hospital_id = h.hospital_id
GROUP BY h.hospital_name
ORDER BY visits_per_doctor_per_month DESC;