-- Soal 1 (10%): daftar nama departemen dan biaya gaji bulanan (jumlah gaji)
-- Alasan: nama departemen di DEPARTMENTS, gaji di EMPLOYEES -> JOIN lewat department_id.
--         "salaries added up" -> SUM(salary) dikelompokkan per departemen (GROUP BY).
--         INNER JOIN: departemen tanpa karyawan (Contracting) tidak punya biaya gaji.
-- Hasil: 7 baris (Accounting 20300, Administration 4400, Executive 58000, IT 19200,
--        Marketing 19000, Sales 30100, Shipping 17500)
SELECT d.department_name,
       SUM(e.salary) AS monthly_cost
FROM   departments d
JOIN   employees e ON e.department_id = d.department_id
GROUP  BY d.department_name
ORDER  BY d.department_name
