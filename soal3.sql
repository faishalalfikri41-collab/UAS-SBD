-- Soal 3 (15%): job tiap karyawan, range gaji job (format "min - max"), dan gaji karyawan
-- Alasan: judul job dan range gaji di JOBS, gaji karyawan di EMPLOYEES -> JOIN lewat job_id.
--         Operator || menyambung angka dan teks (Oracle mengonversi angka otomatis).
--         INNER JOIN aman: job_id di EMPLOYEES NOT NULL dan berforeign key ke JOBS.
-- Hasil: 20 baris (semua karyawan)
SELECT e.employee_id,
       e.last_name,
       j.job_title,
       j.min_salary || ' - ' || j.max_salary AS salary_range,
       e.salary
FROM   employees e
JOIN   jobs j ON j.job_id = e.job_id
ORDER  BY e.employee_id
