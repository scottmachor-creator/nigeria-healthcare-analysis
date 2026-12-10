SELECT EXTRACT(YEAR FROM v.visit_date) AS visit_year,
       SUM(p.amount_naira) AS billed,
       SUM(p.amount_naira) FILTER (WHERE p.payment_status = 'Paid')        AS collected,
       SUM(p.amount_naira) FILTER (WHERE p.payment_status = 'Pending')     AS pending,
       SUM(p.amount_naira) FILTER (WHERE p.payment_status = 'Written Off') AS written_off
FROM payments_clean p
JOIN visits_clean v ON p.visit_id = v.visit_id
GROUP BY visit_year
ORDER BY visit_year;

SELECT h.hospital_name,
       SUM(p.amount_naira) FILTER (WHERE EXTRACT(YEAR FROM v.visit_date) = 2024) AS billed_2024,
       SUM(p.amount_naira) FILTER (WHERE EXTRACT(YEAR FROM v.visit_date) = 2025) AS billed_2025,
       SUM(p.amount_naira)                                                       AS billed_total,
       ROUND(AVG(p.amount_naira))                                                AS avg_bill
FROM payments_clean p
JOIN visits_clean v ON p.visit_id = v.visit_id
JOIN hospitals h    ON v.hospital_id = h.hospital_id
GROUP BY h.hospital_name
ORDER BY billed_total DESC;

SELECT p.payment_method,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM v.visit_date) = 2024) AS payments_2024,
       ROUND(100.0 * COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM v.visit_date) = 2024)
             / SUM(COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM v.visit_date) = 2024)) OVER (), 1) AS share_2024,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM v.visit_date) = 2025) AS payments_2025,
       ROUND(100.0 * COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM v.visit_date) = 2025)
             / SUM(COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM v.visit_date) = 2025)) OVER (), 1) AS share_2025
FROM payments_clean p
JOIN visits_clean v ON p.visit_id = v.visit_id
GROUP BY p.payment_method
ORDER BY payments_2025 DESC;

SELECT p.payment_method,
       CASE
           WHEN DATE '2025-12-31' - v.visit_date <= 90  THEN '1. 0-90 days'
           WHEN DATE '2025-12-31' - v.visit_date <= 180 THEN '2. 91-180 days'
           WHEN DATE '2025-12-31' - v.visit_date <= 365 THEN '3. 181-365 days'
           ELSE '4. over 1 year'
       END AS age_band,
       COUNT(*)            AS claims,
       SUM(p.amount_naira) AS amount_naira
FROM payments_clean p
JOIN visits_clean v ON p.visit_id = v.visit_id
WHERE p.payment_status = 'Pending'
GROUP BY p.payment_method, age_band
ORDER BY p.payment_method, age_band;