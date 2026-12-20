// =============================================================================
// lib/services/database_config.dart
// การตั้งค่าการเชื่อมต่อฐานข้อมูลหลักระบบเดียว (Single-Database Architecture):
//   University PostgreSQL 15 Server + Node.js/Express JWT REST API (Docker Port 4000)
// =============================================================================

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DatabaseConfig {
  /// URL ของ Node.js + Express REST API Middleware (ดึงจาก --dart-define-from-file=.env)
  static const String envUniversityApiUrl = String.fromEnvironment(
    'UNIVERSITY_API_URL',
    defaultValue: 'http://localhost:4000/api',
  );

  /// URL ปัจจุบันของ API Server (รองรับการสลับเป็น LAN IP หรือ Tunnel URL แบบ Runtime)
  static String customUniversityApiUrl = envUniversityApiUrl;

  /// JWT Access Token ที่ได้รับหลังเข้าสู่ระบบผ่าน /api/rpc/sp_authenticate_user
  static String? activeAccessToken;

  /// ตรวจสอบว่ามีการกำหนด URL ของ University API Server แล้วหรือยัง
  static bool get isConfigured => customUniversityApiUrl.trim().isNotEmpty;

  /// Base URL ปัจจุบันสำหรับเรียก REST API และ RPC (ตัดเครื่องหมาย / ท้ายออกอัตโนมัติ)
  ///
  /// บน Android (Emulator/เครื่องจริง) จะแปลง host `localhost`/`127.0.0.1`
  /// เป็น `10.0.2.2` ให้อัตโนมัติ เพราะบน Emulator `localhost` คือตัวเครื่องจำลองเอง
  /// ไม่ใช่เครื่อง host ที่รัน Docker (ดู README/DATABASE_GUIDE.md)
  static String get activeRestBaseUrl {
    final trimmed = customUniversityApiUrl.trim().replaceAll(RegExp(r'/+$'), '');
    return isAndroidPlatform ? applyEmulatorHostMapping(trimmed) : trimmed;
  }

  /// ตรวจสอบว่ากำลังรันบน Android (Emulator หรือเครื่องจริง) — ไม่ใช่ Web
  static bool get isAndroidPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// แปลง host `localhost`/`127.0.0.1` ใน URL เป็น `10.0.2.2`
  /// (Pure function — unit test ได้โดยไม่ต้อง mock `defaultTargetPlatform`)
  /// ถ้า host เป็นอื่น (LAN IP, tunnel domain) หรือ parse ไม่สำเร็จ จะคืนค่าเดิม
  static String applyEmulatorHostMapping(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return url;
    if (uri.host != 'localhost' && uri.host != '127.0.0.1') return url;
    return uri.replace(host: '10.0.2.2').toString();
  }

  /// Alias ของ activeRestBaseUrl
  static String get restApiUrl => activeRestBaseUrl;

  /// Headers มาตรฐานสำหรับการเรียก API (แนบ JWT Bearer Token อัตโนมัติ)
  static Map<String, String> get defaultHeaders => {
        if (activeAccessToken != null && activeAccessToken!.isNotEmpty)
          'Authorization': 'Bearer $activeAccessToken',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // ---------------------------------------------------------------------------
  // รายชื่อตารางหลัก (Tables) ทั้ง 23 ตารางในฐานข้อมูล
  // ---------------------------------------------------------------------------
  static const String tableFaculties = 'faculties';
  static const String tableDepartments = 'departments';
  static const String tableCurriculums = 'curriculums';
  static const String tableBuildingsRooms = 'buildings_rooms';
  static const String tableAcademicTerms = 'academic_terms';
  static const String tableCalendarEvents = 'academic_calendar_events';
  static const String tableUsers = 'users';
  static const String tableTeachers = 'teachers';
  static const String tableStudents = 'students';
  static const String tableSubjects = 'subjects';
  static const String tableCourseSections = 'course_sections';
  static const String tableEnrollments = 'enrollments';
  static const String tableCourseMaterials = 'course_materials';
  static const String tableAssignments = 'assignments';
  static const String tableAssignmentSubmissions = 'assignment_submissions';
  static const String tableAttendanceSessions = 'attendance_sessions';
  static const String tableAttendanceRecords = 'attendance_records';
  static const String tableTuitionInvoices = 'tuition_invoices';
  static const String tablePaymentReceipts = 'payment_receipts';
  static const String tableServiceRequests = 'service_requests';
  static const String tableNewsAnnouncements = 'news_announcements';
  static const String tableNotifications = 'notifications';
  static const String tableAuditLogs = 'audit_logs';

  // ---------------------------------------------------------------------------
  // รายชื่อ Views สำเร็จรูปทั้ง 6 Views
  // ---------------------------------------------------------------------------
  static const String viewStudentProfiles = 'v_student_profiles';
  static const String viewStudentTimetable = 'v_student_timetable';
  static const String viewTeacherTimetable = 'v_teacher_timetable';
  static const String viewTeacherGradeSheet = 'v_teacher_grade_sheet';
  static const String viewStudentGrades = 'v_student_grades';
  static const String viewStudentFinancialRecords = 'v_student_financial_records';
}
