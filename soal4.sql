-- Soal 4 (25%): departemen, manager id, nama (last name) manager, rata-rata gaji (dibulatkan)
-- Alasan: EMPLOYEES dipakai dua kali (self-join) dengan dua peran:
--           m = manager departemen (m.employee_id = d.manager_id)
--           e = seluruh anggota departemen (untuk AVG gaji)
--         ROUND(AVG(...)) tanpa argumen kedua = bilangan bulat.
--         LEFT JOIN agar departemen Contracting (tanpa manager dan karyawan) tetap tampil.
--         Jika departemen kosong ingin disembunyikan, ganti kedua LEFT JOIN menjadi JOIN (7 baris).
-- Hasil: 8 baris
SELECT d.department_name,
       d.manager_id,
       m.last_name AS manager_name,
       ROUND(AVG(e.salary)) AS avg_salary
FROM   departments d
LEFT JOIN employees m ON m.employee_id   = d.manager_id
LEFT JOIN employees e ON e.department_id = d.department_id
GROUP  BY d.department_name, d.manager_id, m.last_name
ORDER  BY d.department_name
