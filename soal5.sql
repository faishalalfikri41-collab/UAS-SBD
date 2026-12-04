-- Soal 5 (40%): tree-walking: last name karyawan, last name manager, dan posisi
--               (top-level = 1, bawahannya = 2, dst.), mulai dari employee 100
-- Alasan: EMPLOYEES.MANAGER_ID menunjuk EMPLOYEE_ID (hubungan rekursif) -> query hierarkis Oracle.
--         START WITH employee_id = 100               : akar pohon (Steven King, manager_id NULL)
--         CONNECT BY PRIOR employee_id = manager_id  : anak = karyawan yang manager_id-nya = id induk
--         LEVEL                                      : kedalaman = posisi (akar = 1)
--         PRIOR e.last_name                          : nama baris induk = nama atasan
--         ORDER SIBLINGS BY                          : mengurutkan saudara tanpa merusak pohon
--         LPAD hanya untuk indentasi (APEX memangkas spasi di awal; kolom POSITION tetap jelas)
-- Hasil: 20 baris; posisi 1 = 1 orang, posisi 2 = 5, posisi 3 = 11, posisi 4 = 3
SELECT LEVEL AS position,
       LPAD(' ', 3 * (LEVEL - 1)) || e.last_name AS employee,
       PRIOR e.last_name AS manager
FROM   employees e
START WITH e.employee_id = 100
CONNECT BY PRIOR e.employee_id = e.manager_id
ORDER SIBLINGS BY e.last_name

/* Alternatif (opsional, hanya pembanding konsep, TIDAK dijalankan di APEX):
WITH org (employee_id, last_name, manager_last_name, position) AS (
  SELECT employee_id, last_name, CAST(NULL AS VARCHAR2(25)), 1
  FROM   employees WHERE employee_id = 100
  UNION ALL
  SELECT e.employee_id, e.last_name, o.last_name, o.position + 1
  FROM   employees e JOIN org o ON e.manager_id = o.employee_id
)
SELECT last_name, manager_last_name, position FROM org
*/
