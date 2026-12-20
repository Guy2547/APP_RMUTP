# rmutp_campus_app

RMUTP Campus App — UI Prototype (Android + iOS + Web)

แอปต้นแบบสำหรับมหาวิทยาลัยเทคโนโลยีราชมงคลพระนคร (RMUTP) เขียนด้วย Flutter / Dart ออกแบบ UI ให้ตรงกับหน้าจอ RMUTP Student Portal จริง รองรับบทบาท **นักศึกษา / อาจารย์** และเชื่อมต่อฐานข้อมูลระบบเดียว (**Docker PostgreSQL 15 + Node.js/Express REST API**) ตามมาตรฐานความปลอดภัย OWASP Top 10 & CWE Top 25

---

## Quick Start (เปิดฐานข้อมูล Docker + รันแอปบนเครื่องตัวเองได้ทันที)

ไม่ต้องพึ่งเครื่องโฮสต์หรือ Cloud ภายนอก สามารถรันฐานข้อมูลและ API Server บนเครื่องตัวเองได้ใน 3 ขั้นตอน:

1. **คัดลอกไฟล์ตั้งค่า:**
   ```powershell
   copy .env.example .env
   ```
   *(ค่าเริ่มต้นใน `.env`: `UNIVERSITY_API_URL=http://localhost:4000/api` — **ตั้งแต่ 20 ธ.ค. 2026 แอปแปลง host ให้อัตโนมัติบน Android Emulator** (`localhost` → `10.0.2.2`) ไม่ต้องแก้ `.env` вручную ส่วนบน **มือถือจริง/เครื่องเพื่อนในวง LAN** ยังต้องใช้ `http://<IP_เครื่องโฮสต์>:4000/api`)*
2. **เปิดฐานข้อมูล PostgreSQL 15 + Express API ด้วย Docker:**
   - **โหมดมาตรฐาน (สำหรับนักพัฒนา / ทดสอบแอป Flutter — เปิดเฉพาะ DB + API):**
     ```powershell
     docker-compose -f database/university_sql_server/docker-compose.university.yml --env-file .env up -d --build
     ```
   - **โหมดแผนก IT (เปิดเพิ่ม pgAdmin 4 สำหรับผู้ดูแลระบบที่ `http://127.0.0.1:5050`):**
     ```powershell
     docker-compose -f database/university_sql_server/docker-compose.university.yml --env-file .env --profile it-admin up -d --build
     ```
   *(หากต้องการรีเซ็ตข้อมูลทดสอบใหม่ทั้งหมด: รัน `docker-compose -f database/university_sql_server/docker-compose.university.yml --profile it-admin down -v` แล้วรันคำสั่งด้านบนใหม่)*
3. **รันแอป Flutter (Web Chrome / มือถือ):**
   ```powershell
   flutter pub get
   flutter run -d chrome --dart-define-from-file=.env
   ```
   *(หรือกด `F5` ใน VS Code)*

**บัญชีทดสอบในฐานข้อมูล (รหัสผ่านทุกบัญชี: `password123`):**
- **นักศึกษา:** `650602001` – `650602012` (หรือ `s650602001@rmutp.ac.th`) — เข้าถึงผ่าน Express API เท่านั้น
- **อาจารย์:** `surachai.w@rmutp.ac.th` (`naphat.c@rmutp.ac.th`, `kittipong.t@rmutp.ac.th`, `praewpan.s@rmutp.ac.th`) — เข้าถึงผ่าน Express API เท่านั้น
- **แผนก IT (`admin`):** `it.admin@rmutp.ac.th` — ดู `audit_logs` และใช้งาน pgAdmin 4 (`http://127.0.0.1:5050`) ได้เฉพาะแผนก IT

ดูรายละเอียดสถาปัตยกรรมฐานข้อมูลทั้งหมดได้ที่ [DATABASE_GUIDE.md](DATABASE_GUIDE.md)

---

## เทคโนโลยีที่ใช้

- **Flutter** (Dart) — SDK: `>=3.0.0 <4.0.0`
- **google_fonts: 8.2.1** (ล็อกเวอร์ชันไว้ ห้าม `flutter pub upgrade google_fonts` เพราะเวอร์ชัน 9.x จะเกิด error `TextTheme`)
- **provider: ^6.1.2** — จัดการสถานะสลับบทบาท (`RoleProvider`) + ฐานข้อมูล (`AppDatabaseProvider`)
- **http: ^1.0.0** — เรียก REST API ฐานข้อมูลมหาวิทยาลัย
- **Material 3** + ฟอนต์ **Kanit** (ตามแบรนด์ rmutp.ac.th)

## โครงสร้างไฟล์ (`lib/`)

```
lib/
├── main.dart                 # App, ThemeData, Routes, MultiProvider(RoleProvider + AppDatabaseProvider)
├── providers/
│   ├── role_provider.dart    # AppRole (student / teacher) + notifyListeners
│   └── app_database_provider.dart # เชื่อมต่อ DatabaseService, จัดการข้อมูลนศ./อาจารย์
├── models/
│   ├── subject.dart          # รายวิชา, เวลา, ห้อง, ความคืบหน้า
│   ├── grade.dart            # เกรดนักศึกษา, แถวคะแนนอาจารย์
│   ├── news_item.dart        # ข่าว / ทุน / ฝึกงาน
│   ├── notification_item.dart# แจ้งเตือน
│   └── request_item.dart     # คำขอแจ้งซ่อม / ขอเอกสาร
├── screens/
│   ├── login_screen.dart         # เข้าสู่ระบบ, โลโก้ RMUTP, ฟอร์มอีเมล/รหัสผ่าน
│   ├── forgot_password_screen.dart # ลืมรหัสผ่าน, ส่งลิงก์รีเซ็ต
│   ├── home_screen.dart          # Dashboard: โปรไฟล์ + GPA + เมนูลัด + ตารางเรียน + แจ้งเตือน
│   ├── timetable_screen.dart     # ตารางเรียน / ตารางสอน สลับวันจันทร์–เสาร์ได้
│   ├── courses_screen.dart       # รายวิชาพร้อมแถบความคืบหน้าและงานค้าง
│   ├── course_detail_screen.dart # รายละเอียดวิชา, เอกสารดาวน์โหลด, ส่งงาน
│   ├── grades_screen.dart        # ผลการเรียน: การ์ด GPA + รายวิชาแยกเกรดตัวอักษร
│   ├── grade_submit_screen.dart  # อาจารย์กรอกคะแนนกลางภาค/ปลายภาค/เก็บ
│   ├── attendance_screen.dart    # เช็คชื่อ/QR (นศ.) / เปิดห้องเช็คชื่อ (อาจารย์)
│   ├── news_screen.dart          # ข่าว / ทุน / ฝึกงาน ตัวกรองประเภท
│   ├── news_detail_screen.dart   # รายละเอียดข่าว, สมัครทุน
│   ├── notif_screen.dart         # แจ้งเตือน + ปฏิทินการศึกษา
│   ├── requests_screen.dart      # แจ้งซ่อม / ขอเอกสาร / ร้องเรียน (แท็บหมวดหมู่)
│   ├── help_screen.dart          # เบอร์โทรทะเบียน/IT, คำถามพบบ่อย
│   └── profile_screen.dart       # โปรไฟล์แยกบทบาท, เกรดสะสม, การตั้งค่า, ออกจากระบบ
├── widgets/
│   ├── app_theme.dart       # สี, ฟอนต์, ปุ่มหลัก/ผี, Card, Chip, Toast
│   ├── role_pill.dart       # ปุ่มสลับบทบาท
│   ├── subject_card.dart    # การ์ดรายวิชา
│   ├── grade_card.dart      # แถวคะแนนสำหรับอาจารย์
│   ├── app_toast.dart       # Toast notification
│   └── custom_bottom_nav.dart # แถบนำทางด้านล่าง (5 แท็บหลัก)
└── services/
    ├── database_config.dart   # การตั้งค่าฐานข้อมูล 2 ระบบ (Supabase + University SQL)
    ├── database_service.dart  # บริการเรียก API, ตรวจสอบการเข้าสู่ระบบ, คำร้อง, เกรด
    └── mock_data.dart       # ข้อมูลจำลองสำหรับทดสอบเมื่อยังไม่ต่อ API
```

## สีแบรนด์ RMUTP

| ตัวแปร | สี | Hex |
|--------|-----|-----|
| `kDark` | ม่วงเข้ม | `#420671` |
| `kMain` | ม่วง | `#4D287B` |
| `kMid` | ม่วงกลาง | `#652D91` |
| `kLight` | ม่วงอ่อน | `#7632AB` |
| `kGold` | ทอง | `#F6DC04` |
| `kCream` | ครีม | `#F7E7BB` |
| `kBg` | พื้นจอ | `#F5F3FA` |

## คำสั่งที่ใช้ (รันในโฟลเดอร์โปรเจกต์)

```powershell
# ดึง dependencies (ต้องรันหลังแก้ pubspec.yaml ครั้งแรก)
flutter pub get

# ตรวจว่าโค้ดไม่มี error
flutter analyze

# รันลง Edge browser (เว็บ)
flutter run -d edge

# รันลง Android emulator / มือถือ
flutter run

# บิลด์เว็บสำหรับ deploy
flutter build web
```

## ผลการทดสอบ (ล่าสุด)

| การทดสอบ | ผล |
|-----------|-----|
| `flutter analyze` | ✅ ผ่าน (ไม่มี error, ไม่มี warning เหลือแค่ info ที่ไม่บล็อก build) |
| `flutter test` | ✅ ผ่าน **113 tests** (รวมเทส theme ทุกหน้า + emulator URL mapping) |
| `flutter build web` | ✅ สำเร็จ สร้างไฟล์ที่ `build/web` แล้ว |
| `flutter run -d edge` | ✅ รันบน Edge browser สำเร็จ แอปเปิดหน้า login ใช้งานได้ |

## หน้าจอทั้งหมด (15 เส้นทาง)

| เส้นทาง | หน้าจอ | รายละเอียด |
|---------|---------|-------------|
| `/login` | เข้าสู่ระบบ | โลโก้ RMUTP, ฟอร์มอีเมล/รหัสผ่าน, สลับโหมดฐานข้อมูล |
| `/forgot-password` | ลืมรหัสผ่าน | ฟอร์มอีเมล, ปุ่มส่งลิงก์รีเซ็ต |
| `/home` | หน้าแรก | โปรไฟล์นักศึกษา + การ์ด GPA + เมนูลัดกริด + ตารางเรียน + แจ้งเตือนล่าสุด |
| `/timetable` | ตารางเรียน | แท็บสลับวัน (จันทร์–เสาร์) + การ์ดวิชาพร้อมความคืบหน้า |
| `/grades` | เกรดสะสม | การ์ด GPA สะสม + รายวิชาแยกเกรดตัวอักษร (A, B+, B, ฯลฯ) |
| `/courses` | รายวิชา | รายวิชาพร้อมแถบความคืบหน้าและงานค้าง |
| `/course-detail` | รายละเอียดวิชา | เอกสารดาวน์โหลด, ส่งงาน, คะแนนย่อย |
| `/grade-submit` | ส่งเกรด (อาจารย์) | กรอกคะแนนกลางภาค/ปลายภาค/เก็บ, คำนวณเกรดอัตโนมัติ |
| `/attendance` | เช็คชื่อ | เช็คชื่อ/สแกน QR (นศ.) / เปิดห้องเช็คชื่อ (อาจารย์) |
| `/news` | ข่าว / ทุน / ฝึกงาน | รายการข่าว ตัวกรองประเภท |
| `/news-detail` | รายละเอียดข่าว | เนื้อหาข่าว, ปุ่มสมัครทุน |
| `/notif` | แจ้งเตือน + ปฏิทิน | รายการแจ้งเตือน, ปฏิทินการศึกษา |
| `/requests` | แจ้งเรื่อง / ขอเอกสาร | แท็บหมวดหมู่ (ทั้งหมด/แจ้งซ่อม/ขอเอกสาร/ร้องเรียน) + รายการคำร้อง |
| `/help` | ช่วยเหลือ | เบอร์โทรทะเบียน/IT, คำถามพบบ่อย |
| `/profile` | โปรไฟล์ | ข้อมูลส่วนตัว, เกรดสะสม, การตั้งค่า, ออกจากระบบ |

## แถบนำทางด้านล่าง (Bottom Navigation)

5 แท็บหลัก: หน้าแรก / ตาราง / เกรด / คำร้อง / โปรไฟล์

## ปัญหาที่พบและวิธีแก้ไข

| ปัญหาที่เจอ | สาเหตุ | วิธีแก้ไข |
|-------------|--------|-----------|
| `google_fonts 9.x` ทำให้ error `TextTheme` | google_fonts เวอร์ชันใหม่ใช้ TextTheme คนละคลาสกับที่โค้ดอ้างอิง | ล็อกเวอร์ชันไว้ที่ `google_fonts: 8.2.1` ใน `pubspec.yaml` **ห้าม upgrade** |
| ไม่มีไฟล์หน้าจอ / โครงสร้างกระจัดกระจาย | โปรเจกต์เริ่มต้นมีแค่ `main.dart` ไฟล์เดียว | สร้างโครงสร้างใหม่: `providers/`, `models/`, `screens/`, `widgets/`, `services/` แยกตามหน้าจอ |
| ไม่มีระบบจัดการสถานะบทบาท | ยังไม่มี provider | เพิ่ม `provider: ^6.1.2` สร้าง `RoleProvider` (student/teacher) และ `AppDatabaseProvider` |
| ไม่มีข้อมูลสำหรับทดสอบ | ต้องต่อ API จริงก่อนถึงจะเห็นข้อมูล | สร้าง `lib/services/mock_data.dart` ย้ายข้อมูลจาก `index.html` มาใช้เป็น mock data |
| **`RenderFlex overflowed by 10 pixels on the bottom`** | เนื้อหาใน `SingleChildScrollView` ชนกับแถบนำทางด้านล่าง เนื่องจากใช้ `padding` ค่าคงที่ไม่ครอบคลุม safe area ของมือถือ (เช่น home indicator ของ iPhone) | สร้างฟังก์ชัน `bottomPadding(context)` ที่อ่านจาก `MediaQuery.of(context).padding.bottom` แทนค่าคงที่ แล้วใส่ใน `SingleChildScrollView` และ `ListView.builder` ทุกหน้าจอ |
| **โครงสร้าง `home_screen.dart` ทำให้ layout พัง** | ใช้ `GridView.count(shrinkWrap: true)` และ `Row(children: [Expanded, Expanded])` ภายใน `Column` ภายใน `SingleChildScrollView` ทำให้ Flutter คำนวณความสูงผิดพลาด | เปลี่ยน `GridView` เป็น `Column` + สอง `Row` (การ์ด 4 ตัวแบ่ง 2 แถว) และเปลี่ยน `Row+Expanded` เป็น `Column` ซ้อนแนวตั้ง |
| **กดปุ่มนำทางด้านล่างซ้ำๆ ได้หลายครั้ง** | Debounce state ถูกเก็บใน `State` ของ `CustomBottomNav` ซึ่งถูกสร้างใหม่ทุกครั้งที่เปลี่ยน route ทำให้ตัวจับเวลารีเซ็ตตลอด | ย้าย state debounce ไว้เป็น `static` (`_lastRoute`, `_lastTapTime`) จำเวลากดข้ามหน้าได้ เช็กว่ากด route ปัจจุบันซ้ำหรือไม่ก่อนนำทาง หน่วงเวลา 500ms ก่อนอนุญาตให้กด route เดิมอีกครั้ง |

## หมายเหตุสำคัญ

- **ห้าม `flutter pub upgrade google_fonts`** เด็ดขาด เพราะเวอร์ชัน 9.x จะเกิด error `TextTheme` ซ้ำ ต้องล็อกไว้ที่ `google_fonts: 8.2.1` เท่านั้น
- หน้าทั้งหมดใช้ **ข้อมูลจำลอง (mock data)** จาก `lib/services/mock_data.dart` ถ้าจะเชื่อมระบบจริง (Supabase / University SQL API) ให้ตั้งค่า URL และ Key ในหน้า Login หรือผ่านไฟล์ `.env`
- สำหรับ iOS ต้องใช้ Mac กับ Xcode ถ้าอยู่บน Windows จะรันได้แค่ Android (หรือทดสอบบน web ก่อนได้)
- โปรเจกต์อยู่ที่ path ภาษาอังกฤษไม่มีช่องว่างแล้ว (`C:\data\My data\dev\APP`) จึงไม่มีปัญหา flutter analyze เรื่อง path ภาษาไทย

## 🔒 การแก้ไขความปลอดภัยและ UI (ล่าสุด)

### ปรับหน้า Login ตามดีไซน์ใหม่
- เปลี่ยนพื้นหลังเป็นสีเทาอ่อน `#F5F3FA` เต็มจอ ไม่มี AppBar
- โลโก้ RMUTP ใช้รูปภาพจาก `assets/images/rmutp_logo.png` (ไฟล์จริงจากโฟลเดอร์ Logo App)
- หัวข้อเป็น "Log in" ขนาดใหญ่ + คำอธิบาย "เข้าสู่มหาวิทยาลัยเทคโนโลยีราชมงคลพระนคร RMUTP"
- ฟอร์มอีเมลและรหัสผ่านเป็นพื้นหลังขาว โค้งมน 16px มีไอคอนจดหมายและกุญแจ
- ปุ่ม "ลืมรหัสผ่าน?" วางอยู่ขวาบนของฟิลด์รหัสผ่าน (overlay)
- ปุ่ม "เข้าสู่ระบบ" สีม่วงเข้ม สูง 56px โค้งมน 16px
- แถวล่างแสดง "ลืมรหัสผ่าน?" + "เข้าสู่บัญชี RMUTP" ในแถวเดียว
- **ลบ** ส่วนตั้งค่าฐานข้อมูล (Supabase/University SQL) ออกจากหน้า Login
- **ลบ** รายชื่อบัญชีทดสอบและรหัสผ่านที่แสดงใน UI ออกทั้งหมด

### ลบแถบนำทางด้านล่างออกจากทุกหน้า
- ลบ `CustomBottomNav` ออกจากทุกหน้าจอ (home, grades, timetable, courses, course-detail, grade-submit, attendance, news, news-detail, notif, requests, profile, help)
- เหลือเฉพาะ `bottomPadding` สำหรับรองรับ safe area ของมือถือ

### แก้ไขช่องโหว่ความปลอดภัย (Security Fixes)

| ลำดับ | ช่องโหว่ | ระดับ | การแก้ไข |
|-------|----------|-------|----------|
| 1 | รหัสผ่านทดสอบ `password123` ฮาร์ดโค้ดใน `_localAccounts` | Critical | ลบ map `_localAccounts` ทั้งหมด ต้องยืนยันตัวตนผ่าน API จริงเท่านั้น |
| 2 | ข้อมูลส่วนตัวจริง (เลขบัตรประชาชน, ที่อยู่, เบอร์โทร, ข้อมูลธนาคาร) ฝังในโค้ด | Critical | ลบ `_defaultDeepProfile()` และ `_defaultFinancialRecords()` ที่มีข้อมูลจริง แทนที่ด้วย dummy data ว่างเปล่า |
| 3 | `teacherId = 'T-1024'` ค่าเริ่มต้นใน `saveTeacherGrades()` | High | เอาค่าเริ่มต้นออก บังคับต้องระบุ `teacherId` จาก session จริงเท่านั้น |
| 4 | โทเค็นเข้าสู่ระบบเก็บใน static variable | High | ใช้ `flutter_secure_storage` เก็บใน Keystore/Keychain แทน ล้างเมื่อออกจากระบบ |
| 5 | URL เขียนผิด `https:https://...` | Low | แก้เป็น `https://qnsdreorzllhpxsuilpa.supabase.co` |
| 6 | รหัสระบุตัวตนเดาได้ (`7777...`, `6666...`, `#RQ-${second}`) | Medium | ใช้ `_generateUuid()` สร้าง UUID แบบสุ่มแทน |
| 7 | เพิ่ม dependencies | — | `dio: ^5.7.0`, `flutter_secure_storage: ^9.0.0` |

### ไฟล์ที่แก้ไขทั้งหมด (21 ไฟล์)
- `pubspec.yaml` — เพิ่ม `dio`, `flutter_secure_storage`, assets รูปโลโก้
- `pubspec.lock` — อัปเดตตาม dependencies ใหม่
- `lib/services/database_service.dart` — ลบรหัสผ่านฮาร์ดโค้ด, ลบข้อมูลส่วนตัวจริง, ใช้ `FlutterSecureStorage`, สร้าง UUID สุ่ม, แก้ `teacherId` เป็น required parameter
- `lib/providers/app_database_provider.dart` — ตรวจสอบ `teacherId` ก่อนส่งเกรด
- `lib/screens/login_screen.dart` — เขียน UI ใหม่ทั้งหมด, ลบรหัสผ่าน grอกล่วงหน้า, ลบบัตรบัญชีทดสอบ
- `lib/screens/home_screen.dart` — เขียนใหม่เป็นกริดเมนู 3×2 + แจ้งเตือน, ลบ bottom nav
- `lib/screens/grades_screen.dart`, `course_detail_screen.dart`, `attendance_screen.dart`, `courses_screen.dart`, `grade_submit_screen.dart`, `help_screen.dart`, `news_detail_screen.dart`, `news_screen.dart`, `notif_screen.dart`, `profile_screen.dart`, `timetable_screen.dart`, `requests_screen.dart` — ลบ `CustomBottomNav` ออกทั้งหมด

## 🆕 รอบ work ล่าสุด: รวม UI เต็มชุด + Database-only + Login Guard

### สิ่งที่เพิ่มเข้าไป
- รวม UI จากโปรเจกต์ `C:\data\My data\dev\APP_RMUTP-feat-ui-screensgit` แบบ 100% เข้าโปรเจกต์นี้ (_merge_ ไม่ได้แทนที่โปรเจกต์) — ปรับปรุงหน้าเดิมและเพิ่มหน้าใหม่ 8 หน้า:
  `about_screen.dart`, `appearance_screen.dart`, `change_password_screen.dart`, `exam_schedule_screen.dart`, `language_screen.dart`, `privacy_screen.dart`, `settings_screen.dart`, `transcript_screen.dart`
- **ลบ Device Preview ออกทั้งระบบ**: ลบ import/wrapper ใน `main.dart`, ลบ `device_preview: 1.2.0` ออกจาก `pubspec.yaml` (และ `device_frame` ถูกตัดออกจาก lock ด้วย)
- **แก้โลโก้ RMUTP**: ใช้ไฟล์จริงจาก `C:\data\My data\dev\Logo App` copy เป็น `assets/images/rmutp_logo.png` และประกาศ `- assets/images/` ใน `pubspec.yaml`
- **บังคับล็อกอินก่อนเห็นข้อมูล**: `currentUser` เริ่มเป็น `null`, `initialRoute: '/login'` และมี `_protectedRoutes` ใน `onGenerateRoute` — ถ้ายังไม่ล็อกอินแล้วพยายามเข้า `/home`, `/grades`, `/news` ฯลฯ จะถูกส่งกลับหน้า Login
- **โหลดข้อมูลจากฐานข้อมูลเท่านั้น**: `AppDatabaseProvider` ไม่ import `mock_data.dart` อีกต่อไป, รายการเริ่มต้นเป็น `[]` และดึงผ่าน `DatabaseService` หลังล็อกอิน
  - `courses_screen.dart` ใช้ `teacherTimetable` / `studentTimetable`
  - `grade_submit_screen.dart` ใช้ `teacherGradeRows`, `submittedGradeCount`
  - `news_screen.dart` ใช้ `newsList`, `requests_screen.dart` ใช้ `allRequests`
  - `home_screen.dart` แสดงชื่อ/รหัสนักศึกษาจาก `currentUser` แทนค่าที่ฝังไว้
- **เพิ่ม/อัปเดตเทส**: `test/smoke_test.dart`, `test/integration/app_flow_test.dart`, `test/unit/app_database_provider_auth_test.dart`, `test/unit/login_identifier_test.dart`

### ปัญหาที่พบ และวิธีแก้

| ปัญหาที่เจอ | สาเหตุ | วิธีแก้ |
|-------------|--------|--------|
| `flutter test` พังด้วย `ProviderNotFoundException` ตอน build `RMUTPApp` | `onGenerateRoute` เรียก `context.read<AppDatabaseProvider>()` แต่เทส pump `RMUTPApp` โดยไม่มี provider อยู่ด้านบน | ห่อด้วย `MultiProvider(RoleProvider + AppDatabaseProvider)` ใน smoke/integration test |
| Integration test เดิมกด "เข้าสู่ระบบ" โดยไม่กรอกอะไรแล้วคาดว่าไป `/home` | เทสเขียนไว้ก่อนมี login guard | เปลี่ยนเป็นเทสว่า "ยังไม่ล็อกอินแล้ว `pushNamed('/home')` ต้องถูกกันกลับมา Login" และใช้ session จำลองแทนการยิง network |
| Compile error เรื่อง `currentUser` เป็น nullable | เปลี่ยนจากค่าเริ่มต้นเป็น session จริงทำให้ทุกการเข้าถึงต้องเช็ค null | ใช้ `currentUser?.`, `isEmpty`, early return ใน provider ทุกจุด |
| กด "ออกจากระบบ"แล้วข้อมูลยังอยู่ | `settings_screen` แค่ navigate ไป `/login` ไม่ได้ล้าง `currentUser` จึงย้อนกลับเข้าเส้นทางที่ป้องกันได้ | เพิ่ม `logout()` ใน provider ล้าง session + ข้อมูลทั้งหมด และเรียกก่อน navigate |
| ล็อกอินด้วยรหัสนักศึกษาแล้วไม่ผ่าน | UI แสดงช่อง "รหัสนักศึกษา" แต่ `sp_authenticate_user` เปรียบเทียบกับ `p_email` เท่านั้น (ดู SQL จริง) | เพิ่ม `normalizeLoginIdentifier()` แปลง `650602001` → `s650602001@rmutp.ac.th` ตาม `DATABASE_GUIDE.md`; ถ้ากรอกอีเมลมาครบอยู่แล้วปล่อยผ่าน |
| ยังมีข้อมูลตัวอย่างค้างอยู่ | provider มี `attendanceRecords` 12 คนแบบ hardcode และหน้าตัดเกรดโชว์ "28/40" คงที่ | เปลี่ยนเป็น `[]` และคำนวณจาก `db.teacherGradeRows` / `db.submittedGradeCount` |
| `flutter analyze` เจอ 9 info (`use_build_context_synchronously`, `unnecessary_to_list_in_spreads`, `withOpacity` deprecated, `prefer_final_fields`) | โค้ดเขียนด้วย API/รูปแบบเก่า | ใช้ `context.mounted`, ลบ `.toList()` ใน spread, เปลี่ยน `withOpacity` → `withValues(alpha:)`, ใช้ getter แทน field คงที่ |
| มีไฟล์โลโก้ซ้ำใน `lib/assets/images/` | คopi UI ต้นฉบับเข้ามาแล้วไม่ได้ใช้ | ลบออก เหลือเฉพาะ `assets/images/rmutp_logo.png` ที่ประกาศใน pubspec |

### ผลการตรวจสอบ
- `flutter test` → **63 tests passed**
- `flutter analyze` → **No issues found**
- `google_fonts` ยังล็อกอยู่ที่ **8.2.1** (ห้าม upgrade เป็น 9.x เพราะจะเกิด error `TextTheme`)

### หมายเหตุ
รอบถัดมา (ด้านล่าง) แปลงหน้าที่เหลือให้ดึงข้อมูลจากฐานข้อมูลจริงแล้ว

## 🆕 รอบ work ล่าสุด: แปลงทุกหน้าที่เหลือให้ดึงจาก DB + Unit Test

### สิ่งที่ทำเพิ่ม
- `timetable_screen.dart`: ลบ array `_weeklySchedule` ใช้ `db.getTimetableForDay()` จาก `v_student_timetable` / `v_teacher_timetable`; แปลงช่วงเวลา `'09:00–12:00'` เป็นจำนวนชั่วโมงด้วย `hoursFromTime()`
- `grades_screen.dart`: ลบ array `_semesters` ใช้ `buildSemesters(db.studentGrades)` จาก `v_student_grades`, จัดกลุ่มตาม `term_label` และคำนวณ GPA แบบถ่วงน้ำหนักหน่วยกิต; GPAX/หน่วยกิตสะสมอ่านจาก `currentUser`
- `transcript_screen.dart`: ใช้ `buildTranscriptSemesters(db.studentGrades)` และแสดงชื่อ/รหัส/GPAX จาก session แทนค่าที่ฝังไว้
- `notif_screen.dart`: ใช้ `db.notifications` (ตาราง `notifications`), เพิ่ม `fetchNotifications()` / `markNotificationsRead()` ใน `DatabaseService` และ `markAllNotificationsRead()` ใน provider (อัปเดตสถานะในเครื่องทันที แล้ว PATCH ขึ้น DB ถ้ามี session)
- `attendance_screen.dart`: ใช้ `db.attendanceHistory` ที่รวมจาก `attendance_records` → `attendance_sessions` → `subjects`; ปุ่มเช็คชื่อเรียก `db.checkInCurrentStudent()` จริง แทนข้อความจำลอง
- `exam_schedule_screen.dart`: ใช้ `db.examEvents` จาก `academic_calendar_events` (`event_type='exam'`) แทนตารางสอบที่ฝังไว้; แยกกลางภาค/ปลายภาคจากชื่อ event
- โมเดลใหม่: `attendance_summary.dart`, `exam_event.dart`; ขยาย `GradeItem` ด้วย `credits/termLabel/isCurrent` และ `NotificationItem` ด้วย `isRead/createdAt`
- ทุกหน้าเมื่อไม่มีข้อมูลจาก DB จะแสดง empty state แทนข้อมูลตัวอย่าง และ `logout()` ล้างข้อมูลใหม่ทั้งหมด
- `profile_screen.dart` (บัตรนักศึกษา): ลบค่าที่ฝังไว้ `Theerachut / 65012345678-9 / Faculty of Engineering / Computer Engineering / 31 MAY 2027` เปลี่ยนเป็น `buildStudentCardInfo()` ที่อ่านจาก `currentUser` + `studentProfile` (รหัสใช้ทั้งบัตรและ barcode); แถบ "VALID UNTIL" ที่ไม่มีข้อมูลใน DB ถูกลบออก
- **Unit test ใหม่**: `test/unit/database_driven_data_test.dart` ครอบคลุม mapper ของ `v_student_grades`, การคำนวณ GPA, `hoursFromTime`, `AttendanceCourseSummary`, การแยก event สอบ, ข้อมูลบัตรนักศึกษา (unit + widget test), และ provider (mark-read / logout)

### ปัญหาที่พบ และวิธีแก้
| ปัญหาที่เจอ | สาเหตุ | วิธีแก้ |
|-------------|--------|--------|
| Unit test `markAllNotificationsRead` fail | provider `return` ทันทีเมื่อไม่มี `currentUser` เลยไม่ได้อัปเดตสถานะในเครื่อง | อัปเดต `isRead` + `notifyListeners()` ก่อน แล้วค่อยยิง PATCH เฉพาะเมื่อมี `studentId` |
| `flutter analyze` ฟ้อง `library_private_types_in_public_api` | เปิด helper `buildSemesters()` / `buildTranscriptSemesters()` เป็น public เพื่อเทส แต่ return type เป็นคลาส private | เปลี่ยน `SemesterData`, `CourseResult`, `TranscriptSemester`, `TranscriptCourse` เป็น public |
| ตาราง `academic_calendar_events` ไม่มีห้องสอบ/เลขที่นั่งรายวิชา | schema เก็บแค่ event ระดับสัปดาห์ (`date_display`, `description`) | แสดงเฉพาะข้อมูลที่มีจริงใน DB; ช่องที่ไม่มีแสดง `-` และไม่สร้างข้อมูลขึ้นเอง |

### ผลการตรวจสอบ (รอบนี้)
- `flutter test --reporter compact` → **63 tests passed**
- `flutter analyze` → **No issues found**

## 🆕 รอบ work ล่าสุด: แก้ชื่อในบัตรนักศึกษาไม่ตรงกับผู้ล็อกอิน

### สิ่งที่ทำเพิ่ม
- `lib/screens/profile_screen.dart`: เปลี่ยนหน้า "บัตรนักศึกษา" จากข้อมูลที่ฝังไว้ในโค้ดมาเป็นข้อมูลจากฐานข้อมูลทั้งหมด
  - **ชื่อ**: `currentUser.displayName` → fallback `studentProfile.fullNameTh`
  - **รหัสนักศึกษา**: `currentUser.studentId` (ใช้ทั้งบนบัตรและป้ายใต้ barcode)
  - **คณะ/สาขา**: `studentProfile.facultyNameTh` / `departmentNameTh`
  - เพิ่ม `StudentCardInfo` + `buildStudentCardInfo(AppDatabaseProvider db)` เป็น mapper กลาง เพื่อให้เขียนเทสได้และไม่กระจายการอ่าน provider หลายจุด
  - หน้าถูกเปลี่ยนเป็น `context.watch<AppDatabaseProvider>()` จึงอัปเดตทันทีหลังล็อกอิน/รีเฟรช/ออกจากระบบ
- `test/unit/database_driven_data_test.dart`: เพิ่ม 4 เทสใหม่
  - mapper อ่านค่าจาก session + deep profile
  - fallback ชื่อ/รหัสจาก `studentProfile` เมื่อยังไม่มี session
  - ไม่มีข้อมูลเลยต้องได้ `-` (ไม่ใช่ค่าตัวอย่าง)
  - **widget test** pump `ProfileScreen` พร้อม provider ตรวจว่าเห็นชื่อ/รหัสจาก DB และไม่เหลือ `Theerachut` / `65012345678-9`

### ปัญหาที่เจอ และวิธีแก้
| ปัญหาที่เจอ | สาเหตุ | วิธีแก้ |
|-------------|--------|--------|
| ชื่อในหน้าบัตรนักศึกษาไม่ตรงกับชื่อผู้ใช้ (หน้าแรก/ทรานสคริปต์) | หน้าอื่นอ่าน `currentUser` จาก DB แต่ `profile_screen.dart` ยังฝังค่าตัวอย่างไว้ตั้งแต่พอร์ต UI: `Theerachut`, `65012345678-9`, `Faculty of Engineering`, `Computer Engineering` | ใช้ mapper `buildStudentCardInfo()` อ่านจาก provider เพียงแหล่งเดียว; ลบค่าคงที่ทั้งหมดและใช้รหัสตัวเดียวกันทั้งบัตรและ barcode |
| แถบ "VALID UNTIL / 31 MAY 2027" ไม่มีอยู่ใน schema | มาจาก UI ต้นฉบับ ไม่มีคอลัมน์วันหมดอายุในตาราง `students` หรือ `academic_terms` ที่โหลดอยู่ใน provider | ลบแถวนี้ออกแทนการเดาวันจากที่อื่น (ไม่สร้างข้อมูลที่ไม่มีใน DB) |
| ไม่สามารถอ่านภาพที่ผู้ใช้แนบมาเพื่อชี้ตำแหน่งปัญหาได้ | โมเดลที่ใช้ในเซสชันไม่รองรับ image input | ให้ผู้ใช้ระบุเป็นข้อความว่า "ชื่อนักศึกษากับหน้าบัตรไม่ตรงกัน" แล้วสแกนโค้ดหาค่าที่ฝังไว้จนเจอสาเหตุ; แนะนำโมเดลที่รองรับภาพ (Gemini/Claude/GPT-5/6) สำหรับการตรวจภาพในรอบถัดไป |
| ต้องการให้เทสครอบคลุมไม่ใช่แค่ mapper | mapper อย่างเดียวไม่รับประกันว่าหน้าได้ provider ถูกต้อง | เพิ่ม widget test พร้อม `MultiProvider` ตรวจผลลัพธ์บนหน้าจอจริง |

### ผลการตรวจสอบ (รอบนี้)
- `flutter analyze` → **No issues found**
- `flutter test --reporter compact` → **63 tests passed**
- Commit `e2802a5` ถูก push ขึ้น `master` แล้ว (รอบนี้เขียน README เพิ่มและ push อีกครั้ง)

## 🆕 รอบ work ล่าสุด: Dark Mode ดำสนิททุกหน้า + Security 2–4 + Checklist PDF

### สิ่งที่ทำเพิ่ม

**1) ระบบ Theme สว่าง / มืด / ตามระบบ (ใหม่ทั้งระบบ)**
- เพิ่ม `shared_preferences: ^2.3.3` ใน `pubspec.yaml` ใช้เก็บค่าธีมในเครื่อง (ไม่ซิงก์กับ DB)
- ไฟล์ใหม่ `lib/providers/theme_provider.dart` — `ThemeMode.system/light/dark`, key `app_theme_mode`, default `system`, โหลดตอนเปิดแอปแล้ว `notifyListeners()`
- `lib/main.dart` — เพิ่ม `ThemeProvider` ใน `MultiProvider` และส่ง `themeMode`, `theme: AppThemes.lightTheme`, `darkTheme: AppThemes.darkTheme` ให้ `MaterialApp`
- `lib/screens/appearance_screen.dart` — เขียนใหม่ให้เลือก 3 โหมดและใช้สีจาก `Theme.of(context)`
- `lib/widgets/app_theme.dart` — แยก `AppThemes.lightTheme` / `AppThemes.darkTheme`
  - **โหมดมืดใช้ดำสนิทแบบ Facebook Marketplace**: `kDarkBg = #000000`, `kDarkSurface = #121212`, ข้อความ `#FFFFFF` / `#B0B0B0`, เส้นขอบ `#333333`
  - สีแบรนด์ม่วงยังอยู่ (`kDark = #420671`) แต่โทน Primary ในโหมดมืดปล่อยให้ Material สร้างโทนสว่างเพื่ออ่านบนพื้นดำได้
- ไฟล์ใหม่ `lib/widgets/app_palette.dart` — extension `AppPalette` บน `BuildContext` รวม getter `appBg`, `cardBg`, `ink`, `muted`, `line`, `softSurface`, `brand`, `onBrand`, `isDark` ใช้แทนสี `const` เดิม
- **แปลงทุกหน้า (24 หน้า) และ shared widget ให้ theme-aware**: `AppCard`, `PrimaryButton`, `GhostButton`, `ChipTag`, `SubjectCard`, `GradeRow`, `TeacherGradeRow`, `RolePill`, `CustomBottomNav`, `AppToast` — ไม่มีพื้นขาวค้างในโหมดมืด

**2) Security fixes ลำดับ 2–4 (ต่อจากรอบก่อน)**
- SQL ทั้ง 2 ไฟล์ (`database/supabase_cloud/full_supabase_setup.sql`, `database/university_sql_server/01_standard_sql_setup.sql`): เพิ่มตาราง `password_reset_tokens` + `sp_request_password_reset` + `sp_reset_password`
- `full_supabase_setup.sql`: เพิ่ม RLS, policy และ `GRANT EXECUTE` สำหรับ stored procedure ใหม่
- `lib/services/database_service.dart`: ลบ `assigned_teacher_id = 'T-1024'` ที่ฝังไว้ใน `createServiceRequest()`; แทนที่ fallback GPA/หน่วยกิต/โปรไฟล์ปลอมด้วยค่าเป็นกลาง
- `lib/providers/app_database_provider.dart`: ส่ง `teacherId: currentUser?.teacherId` จาก session จริง

**3) เอกสาร**
- สร้าง `DATABASE_CHECKLIST.pdf` (3 หน้า A4) สรุป 24 ตาราง, 6 view, RPC, trigger, bucket, security และช่องว่างที่ยังต้องทำ

**4) เทสใหม่**
- `test/unit/theme_provider_test.dart` — ค่าเริ่มต้น, เปลี่ยนโหมด, บันทึก/โหลดจาก SharedPreferences, แจ้ง listener
- `test/widget/appearance_screen_test.dart` — เลือก 3 โหมดแล้ว provider เปลี่ยนตาม
- `test/widget/dark_every_screen_test.dart` — pump ครบ 24 หน้าภายใต้ `ThemeMode.dark` ตรวจว่าพื้นหลังและ AppBar เป็นสีมืด + เทสสลับโหมดแล้ว Theme ของแอปเปลี่ยนจริง
- อัปเดต `test/smoke_test.dart` และ `test/integration/app_flow_test.dart` ให้มี `ThemeProvider`

### ปัญหาที่พบ และวิธีแก้

| ปัญหาที่เจอ | สาเหตุ | วิธีแก้ |
|-------------|--------|--------|
| เปลี่ยนเป็น "มืด" แล้วไม่มืดทุกหน้า | หลายหน้ายังใช้สี `const` ฝังไว้ (`Colors.white`, `_kBg`, `_kInk`, `_kMuted`, `kDark`, `kBorderLight`) | สร้าง `AppPalette` แล้วแทนที่ด้วย getter ที่อ่านจาก `Theme.of(context)` ครบทั้ง 24 หน้า + shared widget |
| พื้นมืดยังออกม่วง/เทา ไม่ใช่ดำสนิท | `kDarkBg` เดิมเป็นโทนม่วงเข้ม | ตั้ง `kDarkBg = #000000`, `kDarkSurface = #121212`, `cardColor` ของ dark theme ชี้ที่ surface |
| AppBar ของ `news_detail` / `requests` ยังสว่างในโหมดมืด | ใช้ `context.brand` เป็นพื้นหลัง และ dark primary ที่ Material สร้างให้เป็นม่วงอ่อน (`#DBB9F9`) | เปลี่ยนเป็น `context.cardBg` + `context.ink`; **เทส `dark_every_screen_test` เป็นตัวจับจุดนี้เอง** |
| ข้อความ/ไอคอนขาวบนปุ่มสีแบรนด์อ่านแทบไม่เห็นในโหมดมืด | Primary ใน dark สว่างขึ้น แต่โค้ดยังใช้ `Colors.white` | เพิ่ม `context.onBrand` (เข้มในโหมดมืด / ขาวในโหมดสว่าง) แล้วใช้กับ Chip, ปุ่ม และข้อความบนการ์ดสีแบรนด์ |
| `flutter analyze` ฟ้อง `Undefined name 'context'` ใน `grade_card.dart` | `_inputField()` เป็น method ที่ไม่ได้รับ `BuildContext` แต่ใช้ `context.muted/cardBg/brand` | เพิ่มพารามิเตอร์ `BuildContext context` และส่งตอนเรียกทั้ง 3 จุด |
| `CustomBottomNav` หายจาก `courses_screen.dart` | เขียนไฟล์ใหม่แล้วลืม import | เติม `import '../widgets/custom_bottom_nav.dart'` กลับ |
| `news_screen.dart` error `Expected to find ')'` | เขียนใหม่แล้วขาดวงเล็บปิดตอนปิด `AppCard` | เติม `)` ให้ครบ |
| `ChipTag` / `PrimaryButton` ที่ประกาศซ้ำในแต่ละหน้ามี default `Colors.white` / `Colors.black` | default ตายตัวจะโผล่เป็นการ์ดขาวในโหมดมืด | เปลี่ยน field เป็น nullable แล้ว fallback หา `context.cardBg` / `context.ink` / `context.onBrand` ใน `build()` |
| ไม่สามารถดูภาพที่ผู้ใช้แนบเพื่อเทียบสีได้ | โมเดลในเซสชันไม่รองรับ image input | ใช้คำอธิบายเป็นข้อความ + เขียน widget test ตรวจสีจริงแทนการเทียบด้วยตา |
| SharedPreferences อาจปนกันระหว่างเทส | แต่ละเทสใช้ค่าที่เซ็ตจากเทสก่อนหน้า | `setMockInitialValues({})` ใน `setUp()` ของทุกไฟล์เทสที่เกี่ยวข้อง |

### ผลการตรวจสอบ (รอบนี้)
- `flutter analyze` → **No issues found!**
- `flutter test` → **98 tests passed!**
- `google_fonts` ยังล็อกที่ **8.2.1** (ห้าม upgrade เป็น 9.x)

## 🆕 รอบ work ล่าสุด (20 ธ.ค. 2026): แก้ล็อกอินไม่ผ่านบน Android Emulator

> **วันที่แก้ไข:** 20 ธันวาคม 2026 (2026-12-20)

### อาการ
- ล็อกอินบน Android Emulator (XL API 37.2) ไม่ผ่านขึ้น "อีเมลมหาวิทยาลัย หรือ รหัสผ่านไม่ถูกต้อง" เสมอ
- ดูจากภาพก่อนหน้า Docker containers (backend พอร์ต 4000, Postgres, pgAdmin) ดูเหมือนรันอยู่ปกติ
- credentials ถูกต้องตลอด: `password123` (11 ตัวอักษร = จุด 11 จุดในภาพ), seed user `s650602001@rmutp.ac.th` มีอยู่จริง, bcrypt hash ตรง

### สาเหตุจริง (3 ชั้นซ้อนกัน)
| # | สาเหตุ | รายละเอียด |
|---|--------|-----------|
| 1 | **Docker containers ตายอยู่จริง** | ทั้ง 3 ตัว (`rmutp-university-express-api`, `rmutp-university-postgres`, `rmutp-university-pgadmin`) เป็น `Exited (0)` ตั้งแต่ ~19 ชม.ก่อน (จากรีบูตเครื่อง/ปิด Docker Desktop) — แอปไม่มี backend ให้เรียกตั้งแต่แรก |
| 2 | **Emulator เรียกผิด host** | `.env` ตั้ง `UNIVERSITY_API_URL=http://localhost:4000/api` แต่บน Android emulator `localhost` = **ตัว emulator เอง** ไม่ใช่เครื่อง host ที่รัน Docker — ต้องใช้ `10.0.2.2:4000` |
| 3 | **Android บล็อก HTTP plain text** | Android 9+ (API 28+) บล็อก `http://` (cleartext) โดยค่าเริ่มต้น แต่ manifest ไม่มีการ opt-in (emulator เป็น API 37) — ต่อให้แก้ URL ถูกแล้วยังโดนบล็อก (`SocketException: Cleartext HTTP traffic not permitted`) |

**ทำไมหาสาเหตุยาก:** `database_service.dart` เดิมทำ `catch (_)` กลืน**ทุก** exception (connection refused / cleartext block / timeout) แล้วคืน `null` เหมือนกันหมด → UI จึงขึ้น "รหัสผ่านไม่ถูกต้อง" เสมอแม้ปัญหาจริงคือการเชื่อมต่อ

### การแก้ไข (4 ไฟล์ + เทสต์)
| ไฟล์ | สิ่งที่แก้ |
|------|-----------|
| `lib/services/database_config.dart` | เพิ่ม `applyEmulatorHostMapping()` (pure function เทสต์ได้) + `isAndroidPlatform()` — บน Android แปลง host `localhost`/`127.0.0.1` → `10.0.2.2` อัตโนมัติใน `activeRestBaseUrl` (ไม่แตะ LAN IP / HTTPS tunnel / แพลตฟอร์มอื่น; ใช้ `flutter/foundation` แทน `dart:io` เพื่อไม่พัง build web) — **ไม่ต้องแก้ `.env`** |
| `android/app/src/debug/AndroidManifest.xml` + `profile/AndroidManifest.xml` | เพิ่ม `android:usesCleartextTraffic="true"` เฉพาะ debug/profile (release build ยังบล็อก cleartext ตามปกติ) |
| `lib/services/database_service.dart` | เพิ่ม exception `AuthFailure` — `authenticateUser` ไม่กลืน network error อีก: แยก 401/403 (credentials ผิดจริง → `null`), 429 (rate limit), อื่น ๆ + connection refused/timeout (→ โยน `AuthFailure`) |
| `lib/providers/app_database_provider.dart` | จับ `AuthFailure` แล้วตั้ง `lastError` ตรงสาเหตุ เช่น *"เชื่อมต่อ University API ไม่สำเร็จ — ตรวจสอบว่า Docker (พอร์ต 4000) กำลังรันอยู่..."* แทนข้อความ password ผิดเสมอ |
| `test/unit/database_config_test.dart` | +8 เทสต์: localhost→10.0.2.2, 127.0.0.1, ไม่มี port, LAN IP ไม่แตะ, tunnel ไม่แตะ, URL พังไม่ throw, แยก branch ตาม platform (ใช้ `debugDefaultTargetPlatformOverride` เพราะ `flutter_test` ดีฟอลต์เป็น android) |

### ผลการตรวจสอบ (รอบนี้)
- `POST /api/auth/login` ผ่าน curl → ได้ `access_token` + ข้อมูลนักศึกษา (พิสูจน์ว่า Docker + DB seed + bcrypt hash ถูกต้อง)
- `flutter analyze` → **No issues found**
- `flutter test` → **113/113 ผ่าน**
- `flutter build apk --debug` → สำเร็จ; merged manifest มี `android:usesCleartextTraffic="true"` ยืนยันแล้ว

### วิธีรัน (หลังแก้ครั้งนี้)
1. **เปิด Docker containers** (ข้อมูลเดิมยังอยู่ใน volume `rmutp_university_sql_data` — ไม่ต้อง seed ใหม่):
   ```powershell
   docker-compose -f database/university_sql_server/docker-compose.university.yml --env-file .env --profile it-admin up -d
   ```
2. **ตรวจว่า backend มาถึงก่อนเปิดแอป:**
   ```powershell
   curl.exe http://localhost:4000/api/health   # ต้องได้ status: ok
   .\test-login.bat                             # ต้องได้ access_token กลับมา
   ```
3. **รันแอป** — บน Android emulator ไม่ต้องแตะ `.env` (โค้ดแปลงเป็น `10.0.2.2` ให้อัตโนมัติ):
   ```powershell
   flutter run --dart-define-from-file=.env
   ```
   *(หรือกด Run/F5 ใน Android Studio / VS Code — ⚠️ รอบแรกหลังแก้ manifest ต้องเป็น **rebuild เต็ม** hot reload ใช้ไม่ได้)*
4. **ล็อกอิน:** `s650602001@rmutp.ac.th` / `password123` (หรือกรอกแค่ `650602001` — `normalizeLoginIdentifier()` แปลงให้อัตโนมัติ)

### หมายเหตุสำคัญ
- **ถ้ารีบูตเครื่องแล้วล็อกอินพังซ้ำ** ให้เช็ก `docker ps` ก่อนเสมอ — containers อาจไม่กลับมาเอง; ขึ้นใหม่ด้วยคำสั่งข้อ 1
- **Rate limit:** `express-rate-limit` บน login = 10 ครั้ง/15 นาที — ถ้าลองหลายรอบเกินจะเจอ HTTP 429 ซึ่งตอนนี้แอปแสดงข้อความแยกจาก password ผิดแล้ว
- **รีเซ็ตข้อมูลทดสอบ:** `docker-compose ... --profile it-admin down -v` แล้ว `up -d` ใหม่ (init script จะรันเฉพาะครั้งแรกที่ volume ว่าง)
- **ถ้ายังเข้าไม่ได้บน emulator:** ข้อความ error ใหม่จะบอกสาเหตุตรง (เชื่อมต่อไม่ได้ / rate limit / server error / password ผิด) — เช็กเพิ่มได้: Docker รันอยู่, `curl http://localhost:4000/api/health` ตอบ, emulator เปิดอยู่ (`adb devices`)

## เอกสารอ้างอิง

- `SESSION_SUMMARY.md` — บันทึกเซสชันแก้ไขก่อนหน้า (ปัญหา Gradle, java_home, google_fonts เวอร์ชัน ฯลฯ)
- `DATABASE_CHECKLIST.pdf` — checklist โครงสร้างฐานข้อมูล 24 ตาราง / 6 view / RPC / trigger / bucket / security
- `index.html` (ใน `C:\data\My data\dev\`) — ต้นฉบับ UI ที่พอร์ตมาสร้างแอปนี้
