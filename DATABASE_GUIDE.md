# 🗄️ คู่มือระบบฐานข้อมูลมหาวิทยาลัย (RMUTP Docker PostgreSQL 15 + Express API Guide)

เอกสารฉบับนี้ออกแบบมาสำหรับ **ทีมพัฒนา Database & Backend** และ **ทีม Flutter Frontend** ของโปรเจกต์ **แอปพลิเคชันมหาวิทยาลัยเทคโนโลยีราชมงคลพระนคร (RMUTP Campus App)** โดยใช้สถาปัตยกรรมฐานข้อมูลระบบเดียว (**Single-Database On-Premise Architecture**) ผ่าน **Docker (`PostgreSQL 15` + `Node.js/Express REST API`)** ตามมาตรฐานความปลอดภัย **OWASP Top 10** และ **CWE Top 25**

---

## 📌 1. สถาปัตยกรรมระบบ (Single-Database Docker Architecture)

```mermaid
flowchart TB
    subgraph FlutterApp ["📱 Flutter Application (RMUTP Campus App)"]
        UI["UI Screens (Login, Home, Timetable, Courses, Grades,\nGradeSubmit, Attendance, Requests, News, Notif, Profile)"]
        Provider["AppDatabaseProvider (Session & Live Data State)"]
        Service["DatabaseService (Bearer JWT HTTP Client + Upload Validator)"]
    end

    subgraph DockerStack ["🐳 Docker University Server (docker-compose.university.yml)"]
        ExpressAPI["OWASP-Hardened Node.js + Express API (Port 4000)\n(Helmet + CORS + Rate Limit + JWT + RBAC + Anti-IDOR + Global Error Handler)"]
        UniDB[("PostgreSQL 15 Server (Port 54325)\n25 Tables + 6 Views + Atomic RPC + Audit Triggers + Persistent Volume")]
    end

    UI --> Provider
    Provider --> Service
    Service -->|"HTTP/HTTPS + Bearer JWT\n(localhost / LAN / Cloudflare Tunnel)"| ExpressAPI
    ExpressAPI -->|"pg Pool (Parameterized SQL + BEGIN/COMMIT)"| UniDB
```

---

## 🛡️ 2. มาตรฐานความปลอดภัย OWASP Top 10 & CWE Top 25 (Security Hardening Checklist)

| ด้านความปลอดภัย | มาตรฐานที่รองรับ | กลไกที่พัฒนาในระบบจริง |
| :--- | :--- | :--- |
| **1. ป้องกัน SQL Injection & Transaction** | `CWE-89` | ใช้ Parameterized Queries (`$1, $2`, `::text = ANY($N::text[])`) ร่วมกับ `RESOURCE_CONFIG` Whitelist ใน `server.js` และครอบการส่งเกรด/เช็กชื่อ/ส่งงาน/รีเซ็ตรหัสผ่านด้วย Transaction (`BEGIN ... COMMIT / ROLLBACK` และ `FOR UPDATE`) |
| **2. ป้องกันปลอมสิทธิ์และข้ามบัญชี (Anti-IDOR & RBAC)** | `CWE-285`, `CWE-639` | ออก HMAC-SHA256 JWT + Middleware `requireAuth` & `requireRole` และบังคับใช้ `req.user.student_id` / `req.user.teacher_id` จาก JWT ที่ Verify แล้วเสมอทั้งใน `GET`, `POST`, `PATCH` และ RPC |
| **3. คุ้มครองข้อมูลส่วนบุคคล (PDPA) และรหัสผ่าน** | `CWE-312`, `CWE-200` | รหัสผ่านเข้ารหัสด้วย `bcrypt` **Salt Rounds = 10** (`gen_salt('bf', 10)`), ไม่เปิดเผยคอลัมน์ `password_hash` และ `citizen_id` ดิบผ่าน API, และปกปิดเลขบัตรประชาชนใน `v_student_profiles` ด้วย `fn_mask_citizen_id()` เป็น `1-xxxx-xxxxx-xx-x` |
| **4. ป้องกันการโกงเช็กชื่อและส่งงาน** | Business Logic Security | `sp_check_in_attendance` ใช้เวลา `NOW() AT TIME ZONE 'Asia/Bangkok'` ของ **Database Server เท่านั้น** ตรวจ `is_open = TRUE` และมี `UNIQUE(session_id, student_id)`; `sp_submit_assignment` ตัดสิน `submitted` vs `late` จาก `NOW() > due_date` บน Server |
| **5. API Hardening, Rate Limit & Input Validation** | `CWE-20`, `CWE-307` | ติดตั้ง `helmet`, `cors`, จำกัด Body `1mb`, ติดตั้ง `express-rate-limit` (Login/Reset `10 ครั้ง/15 นาที`, Check-in `15 ครั้ง/5 นาที`, General `200 ครั้ง/15 นาที`), และตรวจสอบขอบเขตคะแนนทั้งใน Express API และ SQL `CHECK` Constraints |
| **6. ความปลอดภัยไฟล์อัปโหลด** | `CWE-434` | อนุญาตเฉพาะ `.pdf`, `.png`, `.jpg`, `.jpeg`, `.docx` ขนาดไม่เกิน **5 MB** (`5242880` bytes) และตั้งชื่อไฟล์ใหม่เป็น `<student_id>_<timestamp>_<uuid>.<ext>` ป้องกัน Path Traversal |
| **7. Audit Trail & ซ่อน Error ภายใน** | `CWE-209`, `CWE-778`, `CWE-798` | บันทึกประวัติแก้เกรด/อนุมัติคำร้อง/ล็อกอิน/เช็กชื่อ/ส่งงานลง `audit_logs` อัตโนมัติ, Global Error Handler ซ่อน SQL Error & Stack Trace จาก Client, และกันไฟล์ `.env`, `node_modules/`, `*.key`, `*.pem` ใน `.gitignore` |

---

## 📂 3. โครงสร้างไฟล์ฐานข้อมูลและ Backend ในโปรเจกต์

| ส่วนประกอบ | ที่อยู่ไฟล์ | หน้าที่หลัก |
| :--- | :--- | :--- |
| **Database Schema & Seed** | [01_standard_sql_setup.sql](file:///e:/Project-APP_RMUTP/database/university_sql_server/01_standard_sql_setup.sql) | สคริปต์ **Pure PostgreSQL 15** (25 ตาราง + 6 Views + 6 Stored Functions/RPC + Audit Triggers + ข้อมูลจำลอง 16 บัญชี) |
| **Express REST Middleware** | [server.js](file:///e:/Project-APP_RMUTP/database/university_sql_server/api_server/server.js) | **Node.js + Express REST API** (`helmet`, `cors`, `express-rate-limit`, JWT Auth, RBAC, Anti-IDOR, Transactions, Parameterized Query Builder) |
| **Docker Image & Lockfile** | [Dockerfile](file:///e:/Project-APP_RMUTP/database/university_sql_server/api_server/Dockerfile) / [package.json](file:///e:/Project-APP_RMUTP/database/university_sql_server/api_server/package.json) / [package-lock.json](file:///e:/Project-APP_RMUTP/database/university_sql_server/api_server/package-lock.json) | สร้าง container API แบบ non-root (`USER node`) และติดตั้ง dependency ด้วย `npm ci --omit=dev --ignore-scripts` |
| **Docker Compose** | [docker-compose.university.yml](file:///e:/Project-APP_RMUTP/database/university_sql_server/docker-compose.university.yml) | สั่งรัน **PostgreSQL 15** (`54325`) + **Express API** (`4000`) พร้อม Volume เก็บข้อมูลถาวร |
| **Flutter DB Config & Service** | [database_config.dart](file:///e:/Project-APP_RMUTP/lib/services/database_config.dart) / [database_service.dart](file:///e:/Project-APP_RMUTP/lib/services/database_service.dart) / [app_database_provider.dart](file:///e:/Project-APP_RMUTP/lib/providers/app_database_provider.dart) | เชื่อมต่อ Express REST API ด้วย `UNIVERSITY_API_URL` และแนบ `Authorization: Bearer <JWT>` |

---

## 📐 4. พจนานุกรมข้อมูล (25 Tables, 6 Views, Triggers & RPCs)

1. **โครงสร้างมหาวิทยาลัย:** `faculties`, `departments`, `curriculums`, `buildings_rooms`
2. **ปฏิทินการศึกษา:** `academic_terms`, `academic_calendar_events`
3. **ผู้ใช้และทะเบียนประวัติ:** `users`, `teachers`, `students`, `user_sessions`, `password_reset_tokens`
4. **รายวิชาและผลการเรียน:** `subjects`, `course_sections`, `enrollments`
5. **สื่อการสอนและการบ้าน:** `course_materials`, `assignments`, `assignment_submissions`
6. **ระบบเช็กชื่อเข้าเรียน:** `attendance_sessions`, `attendance_records`
7. **การเงินและใบเสร็จ:** `tuition_invoices`, `payment_receipts`
8. **คำร้อง ข่าวสาร แจ้งเตือน & Audit:** `service_requests`, `news_announcements`, `notifications`, `audit_logs`

- **6 Views (`WITH (security_invoker = true)`):** `v_student_profiles` (Masked `citizen_id`), `v_student_timetable`, `v_teacher_timetable`, `v_teacher_grade_sheet`, `v_student_grades`, `v_student_financial_records`
- **6 Stored Functions / RPCs (`SECURITY DEFINER`):**
  - `sp_authenticate_user(p_email, p_password)`
  - `sp_check_in_attendance(p_session_id, p_student_id, p_method)`
  - `sp_submit_assignment(p_assignment_id, p_student_id, p_original_filename, p_file_size_bytes, p_mime_type)`
  - `sp_submit_section_grades(p_teacher_id, p_subject_code, p_grades, p_submit_final)`
  - `sp_request_password_reset(p_email)`
  - `sp_reset_password(p_token, p_new_password)`

---

## 🛠️ 5. วิธีรันฐานข้อมูล Docker และแชร์ให้เพื่อนในทีมเชื่อมต่อ

### ก. เปิดฐานข้อมูล + API Server ด้วย Docker (บนเครื่องโฮสต์ / Notebook)
```powershell
docker compose -f database/university_sql_server/docker-compose.university.yml up -d --build
```
ตรวจสอบว่า API พร้อมใช้งานได้ที่ `http://localhost:4000/api/health`

*(หากต้องการล้างข้อมูลและรีเซ็ตฐานข้อมูลจำลองใหม่ทั้งหมด ให้รัน `docker compose -f database/university_sql_server/docker-compose.university.yml down -v` แล้วรันคำสั่ง `up -d --build` ใหม่)*

### ข. ตั้งค่าฝั่ง Flutter และวิธีรันแอป
1. คัดลอก [.env.example](file:///e:/Project-APP_RMUTP/.env.example) เป็น `.env` แล้วกำหนด `UNIVERSITY_API_URL`:
   - **รันบนเครื่องเดียวกัน:** `UNIVERSITY_API_URL=http://localhost:4000/api`
   - **เพื่อนต่อผ่าน Wi-Fi/LAN เดียวกัน:** `UNIVERSITY_API_URL=http://<IP_Notebook>:4000/api`
   - **เพื่อนต่อข้ามเน็ต (ผ่าน Cloudflare Tunnel):** รัน `cloudflared tunnel --url http://localhost:4000` แล้วนำลิงก์ `https://...` มาใส่ต่อท้าย `/api`
2. รันแอป Flutter ด้วย `F5` ใน VS Code (ผ่าน [.vscode/launch.json](file:///e:/Project-APP_RMUTP/.vscode/launch.json)) หรือคำสั่ง:
   ```powershell
   flutter run -d chrome --dart-define-from-file=.env
   ```

---

## 🔑 6. รายชื่อบัญชีผู้ใช้งานจริงในฐานข้อมูล (16 บัญชี)

ทุกบัญชีใช้รหัสผ่านเดียวกันคือ **`password123`** (เข้ารหัสด้วย `bcrypt` Salt Rounds = 10):

| บทบาท | อีเมลมหาวิทยาลัย | รหัสประจำตัว | ชื่อ - นามสกุล | ข้อมูลหลักในระบบ |
| :--- | :--- | :--- | :--- | :--- |
| **นักศึกษา** | `s650602001@rmutp.ac.th` – `s650602012@rmutp.ac.th` | `650602001` – `650602012` | น.ส.มินตรา ใจดี และเพื่อนร่วมห้อง Sec.1 (12 คน) | วศ.บ. วิศวกรรมคอมพิวเตอร์ ปี 2 |
| **อาจารย์** | `surachai.w@rmutp.ac.th` | `T-1024` | อ.สุรชัย วงศ์ใหญ่ | สอน `ENGCE302`, `ENGCE306` • ที่ปรึกษาปี 2 |
| **อาจารย์** | `naphat.c@rmutp.ac.th` | `T-1025` | ผศ.นภัส เจริญผล | สอน `ENGCE305`, `ENGCE303` |
| **อาจารย์** | `kittipong.t@rmutp.ac.th` | `T-1026` | รศ.ดร.กิตติพงศ์ ธีรเมธ | สอน `ENGCE307`, `ENGCE308` |
| **อาจารย์** | `praewpan.s@rmutp.ac.th` | `T-1027` | อ.ดร.แพรวพรรณ ศิริกุล | สอน `GEN101`, `MATH201` |
