# UAS Basis Data (Kelas C): SQL Review Challenge, Employees / Departments

Repository ini berisi hasil pengerjaan **UAS Actual Basis Data, Kelas C (4 Desember 2026)**: lima soal *SQL Review Challenge* yang dikerjakan di **Oracle APEX (SQL Workshop)**, lengkap dengan script DDL, query, screenshot per soal, dan laporan.

| | |
|---|---|
| **Nama** | Faishal Alfikri Syafdani |
| **NIM** | `................` *(isi sebelum dikumpulkan)* |
| **Program Studi** | Teknik Informatika, UIN Syarif Hidayatullah Jakarta |
| **Dosen** | p. Broer |
| **Workspace / Schema APEX** | `ID_B633_SQL_S04` |
| **Platform** | Oracle APEX 26.1.6 (Oracle Academy) |

> Repository ini **private**. p. Broer (rizalbroer@uinjkt.ac.id) ditambahkan sebagai member.

---

## Struktur Repository

```
uas-sql-review-challenge/
|-- README.md
|-- script/
|   |-- SQL_Schema.sql                  # script DDL + data dari dosen (tidak diubah)
|-- query/
|   |-- 00_verifikasi_data.sql          # cek jumlah data (20 / 8 / 12)
|   |-- soal1.sql ... soal5.sql         # query tiap soal + alasan (komentar)
|-- screenshot/
|   |-- 01-upload-dan-run-skrip/        # upload dan run SQL_Schema.sql
|   |-- 02-verifikasi-data/             # kendala ORA-03405 dan hasil cek data
|   |-- 03-soal1/ ... 07-soal5/         # kode dan hasil tiap soal
|-- laporan/
|   |-- Laporan_UAS_SQL_Review_Challenge.docx   # laporan lengkap (DDL, langkah, alasan, AI)
|-- docs/
    |-- SOAL_UAS_ACTUAL_4DEC2026_Class_C.docx   # soal asli
    |-- diagram-ERD-physical-materi-standart.pdf # diagram dari dosen
```

## Cara Menjalankan Ulang (Oracle APEX)

1. Masuk ke workspace APEX, buka **SQL Workshop, SQL Scripts**.
2. Klik **Upload**, pilih `script/SQL_Schema.sql`, lalu jalankan dengan ikon **Run, Run Now**. Jalankan **satu salinan saja** supaya data tidak dobel.
3. Buka **SQL Workshop, SQL Commands**, jalankan `query/00_verifikasi_data.sql`. Hasil yang benar: `EMP = 20`, `DEPT = 8`, `JOBS = 12`.
4. Jalankan `query/soal1.sql` sampai `soal5.sql` **satu per satu**. SQL Commands hanya menjalankan satu perintah per Run, dan tempel tanpa titik koma di akhir. Atur kolom **Rows** ke 50 agar semua baris tampil.

### Tentang hasil run skrip

Skrip memproses **1547 statement: 1509 berhasil, 38 error**. Seluruh 38 error adalah `ORA-00942: table or view does not exist` pada perintah `DROP` di awal skrip (35 `DROP TABLE` / `DROP CONSTRAINT` dan 3 `DROP SEQUENCE`), karena schema masih kosong. Ini wajar dan tidak memengaruhi `CREATE` maupun `INSERT`.

![Hasil run skrip](screenshot/01-upload-dan-run-skrip/03-hasil-run-1547-statement.png)

---

## Penjelasan Singkat Script DDL

`SQL_Schema.sql` memuat beberapa kelompok tabel dari diagram berbeda. Yang dipakai soal adalah kelompok **employees/departments** (`REGIONS`, `COUNTRIES`, `LOCATIONS`, `DEPARTMENTS`, `JOBS`, `EMPLOYEES`, `JOB_GRADES`, `JOB_HISTORY`); kelompok `WF_*`, `F_*`, dan `D_*` ikut terbuat tetapi tidak dipakai.

Poin penting:

- **Self-reference:** `EMPLOYEES.MANAGER_ID` adalah foreign key ke `EMPLOYEES.EMPLOYEE_ID`. Ini dasar tree-walking pada Soal 5. King (employee 100) punya `MANAGER_ID` NULL sehingga menjadi akar pohon.
- **Hubungan melingkar:** `DEPARTMENTS.MANAGER_ID` merujuk ke `EMPLOYEES`, sedangkan `EMPLOYEES.DEPARTMENT_ID` merujuk ke `DEPARTMENTS`. Karena itu constraint `DEPT_MGR_FK` dibuat `DISABLE`, data dimasukkan dulu, lalu di-`ENABLE` di akhir.
- **`JHIST_EMP_FK` di-DISABLE** karena `JOB_HISTORY` memuat karyawan yang sudah tidak ada di `EMPLOYEES` (employee 122 dan 114).
- **Constraint lain:** `CHECK (salary > 0)`, `UNIQUE (email)`, `CHECK (end_date > start_date)` pada `JOB_HISTORY`, serta beberapa `NOT NULL`.
- **Data yang memengaruhi query:** karyawan 178 (Grant) tidak punya departemen, dan departemen 190 (Contracting) tidak punya manager maupun karyawan.

Penjelasan lengkap ada di `laporan/Laporan_UAS_SQL_Review_Challenge.docx` (Bab 3).

---

## Ringkasan Jawaban

### Soal 1 (10%): biaya gaji bulanan per departemen

```sql
SELECT d.department_name,
       SUM(e.salary) AS monthly_cost
FROM   departments d
JOIN   employees e ON e.department_id = d.department_id
GROUP  BY d.department_name
ORDER  BY d.department_name
```

7 baris: Accounting 20300, Administration 4400, Executive 58000, IT 19200, Marketing 19000, Sales 30100, Shipping 17500.

![Soal 1](screenshot/03-soal1/soal1-query-dan-hasil.png)

### Soal 2 (10%): biaya 15000 sampai 31000, diurutkan

```sql
SELECT d.department_name,
       SUM(e.salary) AS monthly_cost
FROM   departments d
JOIN   employees e ON e.department_id = d.department_id
GROUP  BY d.department_name
HAVING SUM(e.salary) BETWEEN 15000 AND 31000
ORDER  BY monthly_cost
```

5 baris: Shipping 17500, Marketing 19000, IT 19200, Accounting 20300, Sales 30100. Filter nilai agregat memakai `HAVING`, bukan `WHERE`.

![Soal 2](screenshot/04-soal2/soal2-query-dan-hasil.png)

### Soal 3 (15%): job, range gaji, dan gaji karyawan

```sql
SELECT e.employee_id,
       e.last_name,
       j.job_title,
       j.min_salary || ' - ' || j.max_salary AS salary_range,
       e.salary
FROM   employees e
JOIN   jobs j ON j.job_id = e.job_id
ORDER  BY e.employee_id
```

20 baris (seluruh karyawan). Contoh: `100 | King | President | 20000 - 40000 | 24000`.

![Soal 3](screenshot/05-soal3/soal3-query-dan-hasil.png)

### Soal 4 (25%): departemen, manager, rata-rata gaji

```sql
SELECT d.department_name,
       d.manager_id,
       m.last_name AS manager_name,
       ROUND(AVG(e.salary)) AS avg_salary
FROM   departments d
LEFT JOIN employees m ON m.employee_id   = d.manager_id
LEFT JOIN employees e ON e.department_id = d.department_id
GROUP  BY d.department_name, d.manager_id, m.last_name
ORDER  BY d.department_name
```

8 baris, termasuk Contracting dengan nilai kosong. `EMPLOYEES` di-join dua kali: alias `m` untuk manager dan `e` untuk anggota departemen. Jika departemen kosong ingin disembunyikan, ganti kedua `LEFT JOIN` menjadi `JOIN` (hasilnya 7 baris).

![Soal 4](screenshot/06-soal4/soal4-query-dan-hasil.png)

### Soal 5 (40%): tree-walking dari employee 100

```sql
SELECT LEVEL AS position,
       LPAD(' ', 3 * (LEVEL - 1)) || e.last_name AS employee,
       PRIOR e.last_name AS manager
FROM   employees e
START WITH e.employee_id = 100
CONNECT BY PRIOR e.employee_id = e.manager_id
ORDER SIBLINGS BY e.last_name
```

20 baris. Sebaran posisi: 1 orang di posisi 1 (King), 5 di posisi 2, 11 di posisi 3, dan 3 di posisi 4 (Ernst, Lorentz, Gietz). `START WITH` menetapkan akar, `CONNECT BY PRIOR` membentuk relasi atasan-bawahan, `LEVEL` menjadi posisi, dan `PRIOR last_name` menjadi nama atasan. Indentasi dari `LPAD` tidak terlihat di APEX karena spasi di awal teks dipangkas; kolom `POSITION` sudah menunjukkan tingkatan.

![Soal 5](screenshot/07-soal5/soal5-query-dan-hasil.png)

---

## Penggunaan AI dan Alat Bantu

Sesuai ketentuan soal, AI/LLM (Claude, Anthropic) dipakai sebagai alat bantu dan seluruh langkahnya didokumentasikan.

- **AI** membantu membaca soal, skrip, dan diagram; menjelaskan struktur skrip; menyusun query beserta alasannya; memverifikasi hasil di luar Oracle; dan membantu menyusun laporan serta README ini.
- **Mahasiswa** mengunggah dan menjalankan skrip di Oracle APEX, menjalankan setiap query, mengambil screenshot, membandingkan hasil APEX dengan hasil perhitungan, dan memperbaiki kendala.
- **Verifikasi:** data skrip dimuat ulang di basis data uji non-Oracle untuk memperoleh hasil acuan Soal 1 sampai 4 dan versi rekursif Soal 5, lalu dibandingkan dengan hasil di APEX. Query `CONNECT BY` Soal 5 dibuktikan lewat eksekusi langsung di Oracle APEX. Nilai penting juga dihitung manual dari data.

### Kendala dan penyelesaian

| Kendala | Penyelesaian |
|---|---|
| 38 error `ORA-00942` saat run skrip | Berasal dari `DROP` di awal skrip, schema masih kosong; wajar dan diabaikan |
| Skrip terunggah tiga kali | Ketiganya identik (309.994 byte); hanya satu yang dijalankan |
| `ORA-03405` saat cek data | SQL Commands hanya menjalankan satu perintah per Run; tiga `COUNT(*)` digabung jadi satu query |
| Hasil Soal 3 dan 5 terpotong 10 baris | Kolom **Rows** diubah ke 50 lalu query dijalankan ulang |

Screenshot kendala ada di `screenshot/02-verifikasi-data/`.

---

## Laporan

Laporan lengkap (penjelasan diagram dan script DDL, dokumentasi langkah, jawaban tiap soal dengan alasan berpikir, penggunaan AI) ada di:
[`laporan/Laporan_UAS_SQL_Review_Challenge.docx`](laporan/Laporan_UAS_SQL_Review_Challenge.docx)
