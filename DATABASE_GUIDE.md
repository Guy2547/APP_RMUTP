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
        UniDB[("PostgreSQL 15 Server (127.0.0.1:54325)\n25 Tables + 6 Views + 6 Atomic RPC + Append-Only Audit + Persistent Volume")]
        PgAdmin["pgAdmin 4 — IT Admin Profile Only (127.0.0.1:5050)\n(--profile it-admin, No Saved DB Password)"]
    end

    UI --> Provider
    Provider --> Service
    Service -->|"HTTP/HTTPS + Bearer JWT\n(localhost / 10.0.2.2 / LAN / Tunnel)"| ExpressAPI
    ExpressAPI -->|"pg Pool as Least-Privilege rmutp_app_user\n(No Superuser / No DDL / No DELETE audit_logs)"| UniDB
    PgAdmin -.->|"IT Department Only\n(postgres superuser)"| UniDB
```

---

## 🛡️ 2. มาตรฐานความปลอดภัย OWASP Top 10 & CWE Top 25 (Security Hardening Checklist)

| ด้านความปลอดภัย | มาตรฐานที่รองรับ | กลไกที่พัฒนาในระบบจริง |
| :--- | :--- | :--- |
| **1. ป้องกัน SQL Injection & Transaction** | `CWE-89` | ใช้ Parameterized Queries (`$1, $2`, `::text = ANY($N::text[])` จำกัด `in.()` สูงสุด 50 รายการ) ร่วมกับ `RESOURCE_CONFIG` Whitelist ใน `server.js` และครอบการส่งเกรด/เช็กชื่อ/ส่งงาน/รีเซ็ตรหัสผ่าน/Logout ด้วย Transaction (`BEGIN ... COMMIT / ROLLBACK` และ `FOR UPDATE`) |
| **2. ป้องกันปลอมสิทธิ์และแยกสิทธิ์แผนก IT (Anti-IDOR, RBAC & Least Privilege)** | `CWE-285`, `CWE-639`, `CWE-250` | ออก HMAC-SHA256 JWT ผูก `sid` กับ `user_sessions`, `requireAuth` ตรวจ `alg=HS256`, `is_active = TRUE`, session revocation และ `iat >= updated_at`, บังคับ `requireRole` + `resolveStudentScopeFilter`, จำกัด `GET /api/audit_logs` เฉพาะ **`admin` (แผนก IT)** และเชื่อมต่อ DB ด้วย Non-Superuser **`rmutp_app_user`** (ห้าม DDL, ห้ามอ่าน `users.password_hash`/`students.citizen_id` ดิบ, และ `audit_logs` แบบ Append-Only) |
| **3. คุ้มครองข้อมูลส่วนบุคคล (PDPA) และรหัสผ่าน** | `CWE-312`, `CWE-200`, `CWE-287` | รหัสผ่านเข้ารหัสด้วย `bcrypt` (seed cost 10 / `sp_reset_password` cost **12**), Reset Token สร้างจาก CSPRNG `gen_random_bytes(32)` เก็บเป็น SHA-256 หมดอายุ 30 นาที, ปกปิดเลขบัตรประชาชนใน `v_student_profiles` ด้วย `fn_mask_citizen_id()` เป็น `1-xxxx-xxxxx-xx-x` |
| **4. ป้องกันการโกงเช็กชื่อและส่งงาน** | Business Logic Security | `sp_check_in_attendance` ใช้เวลา `NOW() AT TIME ZONE 'Asia/Bangkok'` ของ **Database Server เท่านั้น** ตรวจ `is_open = TRUE` และมี `UNIQUE(session_id, student_id)`; `sp_submit_assignment` ตัดสิน `submitted` vs `late` จาก `NOW() > due_date` บน Server |
| **5. API Hardening, Rate Limit & Fail-Fast** | `CWE-20`, `CWE-307` | ติดตั้ง `helmet`, `cors`, จำกัด Body `1mb`, Rate Limit (Login/Reset `10 ครั้ง/15 นาที`, Check-in `15 ครั้ง/5 นาที`, General `200 ครั้ง/15 นาที`), Fail-Fast เมื่อ `NODE_ENV=production` ขาด `JWT_SECRET`/`PGPASSWORD`, และ Graceful Shutdown (`SIGTERM`/`SIGINT`) |
| **6. ความปลอดภัยไฟล์อัปโหลด** | `CWE-434` | อนุญาตเฉพาะ `.pdf`, `.png`, `.jpg`, `.jpeg`, `.docx` ขนาดไม่เกิน **5 MB** (`5242880` bytes) และตั้งชื่อไฟล์ใหม่เป็น `<student_id>_<timestamp>_<uuid>.<ext>` ป้องกัน Path Traversal |
| **7. Audit Trail, Loopback Binding & ซ่อน Error ภายใน** | `CWE-209`, `CWE-778`, `CWE-798` | บันทึก `USER_LOGIN`, `USER_LOGIN_FAILED`, `USER_LOGOUT`, `PASSWORD_RESET`, `UPDATE_GRADE`, `UPDATE_REQUEST_STATUS`, `CHECK_IN`, `SUBMIT_ASSIGNMENT` ลง `audit_logs`, ล็อกพอร์ต PostgreSQL (`127.0.0.1:54325`) และ pgAdmin 4 (`127.0.0.1:5050` เฉพาะ `--profile it-admin`) เฉพาะเครื่องโฮสต์แผนก IT, Global Error Handler ซ่อน SQL Error และกัน `.env` ใน `.gitignore` |

---

## 📂 3. โครงสร้างไฟล์ฐานข้อมูลและ Backend ในโปรเจกต์

| ส่วนประกอบ | ที่อยู่ไฟล์ | หน้าที่หลัก |
| :--- | :--- | :--- |
| **Database Schema & Least Privilege** | [01_standard_sql_setup.sql](file:///e:/Project-APP_RMUTP/database/university_sql_server/01_standard_sql_setup.sql) / [02_init_app_role_password.sh](file:///e:/Project-APP_RMUTP/database/university_sql_server/02_init_app_role_password.sh) | สคริปต์ **Pure PostgreSQL 15** (25 ตาราง + 6 Views + 6 RPC + Audit Triggers + ข้อมูลจำลอง 17 บัญชี + สิทธิ์ Least Privilege สำหรับ `rmutp_app_user`) |
| **Express REST Middleware** | [server.js](file:///e:/Project-APP_RMUTP/database/university_sql_server/api_server/server.js) | **Node.js + Express REST API** (`rmutp_app_user`, `helmet`, `cors`, Rate Limit, Session JWT Auth, RBAC แยก `admin`, Anti-IDOR, Transactions, Graceful Shutdown) |
| **Docker Image & Lockfile** | [Dockerfile](file:///e:/Project-APP_RMUTP/database/university_sql_server/api_server/Dockerfile) / [package.json](file:///e:/Project-APP_RMUTP/database/university_sql_server/api_server/package.json) / [package-lock.json](file:///e:/Project-APP_RMUTP/database/university_sql_server/api_server/package-lock.json) | สร้าง container API แบบ non-root (`USER node`) และติดตั้ง dependency ด้วย `npm ci --omit=dev --ignore-scripts` |
| **Docker Compose & pgAdmin 4** | [docker-compose.university.yml](file:///e:/Project-APP_RMUTP/database/university_sql_server/docker-compose.university.yml) / [servers.json](file:///e:/Project-APP_RMUTP/database/university_sql_server/pgadmin/servers.json) | สั่งรัน **PostgreSQL 15** (`127.0.0.1:54325`) + **Express API** (`4000`) และ **pgAdmin 4** (`127.0.0.1:5050` เฉพาะ `--profile it-admin`, ไม่มีรหัสผ่านใน `servers.json`) |
| **Flutter DB Config & Service** | [database_config.dart](file:///e:/Project-APP_RMUTP/lib/services/database_config.dart) / [database_service.dart](file:///e:/Project-APP_RMUTP/lib/services/database_service.dart) / [app_database_provider.dart](file:///e:/Project-APP_RMUTP/lib/providers/app_database_provider.dart) | เชื่อมต่อ Express REST API ด้วย `UNIVERSITY_API_URL`, แนบ `Authorization: Bearer <JWT>`, แยกโหลดข้อมูลตามบทบาทจริง |

---

## 📐 4. พจนานุกรมข้อมูล (25 Tables, 6 Views, Triggers & 6 RPCs)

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
  1. `sp_authenticate_user(p_email, p_password)`
  2. `sp_check_in_attendance(p_session_id, p_student_id, p_method)`
  3. `sp_submit_assignment(p_assignment_id, p_student_id, p_original_filename, p_file_size_bytes, p_mime_type)`
  4. `sp_submit_section_grades(p_teacher_id, p_subject_code, p_grades, p_submit_final)`
  5. `sp_request_password_reset(p_email)`
  6. `sp_reset_password(p_token, p_new_password)`

---

## 🛠️ 5. วิธีรันฐานข้อมูล Docker และรันแอป Flutter บนเครื่องตัวเอง

### ก. คัดลอก `.env` และเลือกโหมดเปิด Docker

- **โหมดมาตรฐาน (สำหรับนักพัฒนา / ทดสอบแอป Flutter — เปิดเฉพาะ PostgreSQL + Express API):**
  ```powershell
  copy .env.example .env
  docker-compose -f database/university_sql_server/docker-compose.university.yml --env-file .env up -d --build
  ```
- **โหมดแผนก IT (เปิดเพิ่ม pgAdmin 4 สำหรับผู้ดูแลระบบที่ `http://127.0.0.1:5050`):**
  ```powershell
  docker-compose -f database/university_sql_server/docker-compose.university.yml --env-file .env --profile it-admin up -d --build
  ```
  - เปิดเบราว์เซอร์ไปที่ `http://127.0.0.1:5050` แล้วเข้าสู่ระบบ pgAdmin ด้วย `PGADMIN_DEFAULT_EMAIL` / `PGADMIN_DEFAULT_PASSWORD` ใน `.env`
  - ระบบจะแสดงเซิร์ฟเวอร์ `RMUTP University PostgreSQL (IT Admin)` อัตโนมัติจาก `pgadmin/servers.json` และให้กรอกรหัสผ่าน `POSTGRES_PASSWORD` ทุกครั้งที่เชื่อมต่อ (ไม่มีการบันทึกรหัสผ่านในไฟล์ Config)

ตรวจสอบสถานะ API ได้ที่ `http://localhost:4000/api/health`

*(หากต้องการล้างข้อมูลและรีเซ็ตฐานข้อมูลจำลองใหม่ทั้งหมด:)*
```powershell
docker-compose -f database/university_sql_server/docker-compose.university.yml --profile it-admin down -v
docker-compose -f database/university_sql_server/docker-compose.university.yml --env-file .env up -d --build
```

### ข. การตั้งค่า `UNIVERSITY_API_URL` ตามอุปกรณ์ที่รัน
- **Web (Chrome / Edge บนเครื่องเดียวกัน):** `UNIVERSITY_API_URL=http://localhost:4000/api`
- **Android Emulator:** `UNIVERSITY_API_URL=http://10.0.2.2:4000/api`
- **มือถือจริง / เครื่องเพื่อนใน Wi-Fi วงเดียวกัน:** `UNIVERSITY_API_URL=http://<IP_เครื่องโฮสต์>:4000/api`
- **ต่อข้ามอินเทอร์เน็ต (Cloudflare Tunnel):** รัน `cloudflared tunnel --url http://localhost:4000` แล้วใส่ `https://<tunnel-domain>/api`

### ค. รันแอป Flutter
```powershell
flutter pub get
flutter run -d chrome --dart-define-from-file=.env
```
*(หรือกด **`F5`** ใน VS Code ผ่าน [.vscode/launch.json](file:///e:/Project-APP_RMUTP/.vscode/launch.json))*

---

## 🔗 6. Handoff Notes สำหรับทีม Frontend (เมธอดที่เตรียมไว้ใน `DatabaseService`)

| หน้าจอ (Frontend Screen) | สถานะปัจจุบัน | เมธอดที่เตรียมไว้พร้อมเรียกใช้ใน `DatabaseService` |
| :--- | :--- | :--- |
| [forgot_password_screen.dart](file:///e:/Project-APP_RMUTP/lib/screens/forgot_password_screen.dart) | ยังเป็น UI/Mock (`SnackBar`) | `DatabaseService.requestPasswordReset(email)` (ยิง `POST /api/rpc/sp_request_password_reset`) |
| [change_password_screen.dart](file:///e:/Project-APP_RMUTP/lib/screens/change_password_screen.dart) | ยังเป็น UI/Mock (`SnackBar`) | `DatabaseService.resetPassword(token: ..., newPassword: ...)` (ยิง `POST /api/rpc/sp_reset_password`) |
| [settings_screen.dart](file:///e:/Project-APP_RMUTP/lib/screens/settings_screen.dart) | ปุ่มแจ้งเตือน/ภาษายังเป็น local state | แนะนำเพิ่ม API/Provider สำหรับอัปเดต `users.preferred_language` และ `users.notification_enabled` ต่อยอดได้ (ส่วนปุ่ม Logout เชื่อม `logout()` + `POST /api/auth/logout` แล้ว) |

---

## 🔑 7. รายชื่อบัญชีผู้ใช้งานจริงในฐานข้อมูล (17 บัญชี)

ทุกบัญชีใช้รหัสผ่านเดียวกันคือ **`password123`**:

| บทบาท | อีเมลมหาวิทยาลัย | รหัสประจำตัว | ชื่อ - นามสกุล | ข้อมูลหลักในระบบ |
| :--- | :--- | :--- | :--- | :--- |
| **แผนก IT (`admin`)** | `it.admin@rmutp.ac.th` | `ADMIN` | ผู้ดูแลระบบ (แผนก IT) | เข้าถึง `GET /api/audit_logs` และจัดการ DB ผ่าน pgAdmin 4 เท่านั้น |
| **นักศึกษา** | `s650602001@rmutp.ac.th` – `s650602012@rmutp.ac.th` | `650602001` – `650602012` | น.ส.มินตรา ใจดี และเพื่อนร่วมห้อง Sec.1 (12 คน) | วศ.บ. วิศวกรรมคอมพิวเตอร์ ปี 2 |
| **อาจารย์** | `surachai.w@rmutp.ac.th` | `T-1024` | อ.สุรชัย วงศ์ใหญ่ | สอน `ENGCE302`, `ENGCE306` • ที่ปรึกษาปี 2 |
| **อาจารย์** | `naphat.c@rmutp.ac.th` | `T-1025` | ผศ.นภัส เจริญผล | สอน `ENGCE305`, `ENGCE303` |
| **อาจารย์** | `kittipong.t@rmutp.ac.th` | `T-1026` | รศ.ดร.กิตติพงศ์ ธีรเมธ | สอน `ENGCE307`, `ENGCE308` |
| **อาจารย์** | `praewpan.s@rmutp.ac.th` | `T-1027` | อ.ดร.แพรวพรรณ ศิริกุล | สอน `GEN101`, `MATH201` |
