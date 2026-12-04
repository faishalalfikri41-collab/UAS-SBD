-- Verifikasi data setelah SQL_Schema.sql dijalankan
-- Hasil yang benar: EMP = 20, DEPT = 8, JOBS = 12
-- Catatan: SQL Commands hanya menjalankan satu perintah per Run, jadi tiga COUNT digabung.
SELECT (SELECT COUNT(*) FROM employees)   AS emp,
       (SELECT COUNT(*) FROM departments) AS dept,
       (SELECT COUNT(*) FROM jobs)        AS jobs
FROM dual
