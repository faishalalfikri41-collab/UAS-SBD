-- Soal 2 (10%): seperti soal 1, hanya biaya antara 15000 dan 31000, diurutkan menurut biaya
-- Alasan: filter pada hasil agregasi memakai HAVING (WHERE berjalan sebelum GROUP BY).
--         BETWEEN bersifat inklusif. ORDER BY memakai alias monthly_cost.
-- Hasil: 5 baris (Shipping 17500, Marketing 19000, IT 19200, Accounting 20300, Sales 30100)
SELECT d.department_name,
       SUM(e.salary) AS monthly_cost
FROM   departments d
JOIN   employees e ON e.department_id = d.department_id
GROUP  BY d.department_name
HAVING SUM(e.salary) BETWEEN 15000 AND 31000
ORDER  BY monthly_cost
