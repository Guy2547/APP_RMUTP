import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_test/flutter_test.dart';
import 'package:rmutp_campus_app/services/database_config.dart';

void main() {
  // flutter_test ตั้งค่า defaultTargetPlatform มาเป็น android โดยค่าเริ่มต้น
  // — ต้อง override ชัดเจนในแต่ละเทสต์เพื่อแยก branch ของ emulator mapping
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });
  group('DatabaseConfig table names (20 ตาราง)', () {
    test('คงที่ชื่อตารางทุกตัวถูกต้อง', () {
      expect(DatabaseConfig.tableFaculties, 'faculties');
      expect(DatabaseConfig.tableDepartments, 'departments');
      expect(DatabaseConfig.tableAcademicTerms, 'academic_terms');
      expect(DatabaseConfig.tableCalendarEvents, 'academic_calendar_events');
      expect(DatabaseConfig.tableUsers, 'users');
      expect(DatabaseConfig.tableTeachers, 'teachers');
      expect(DatabaseConfig.tableStudents, 'students');
      expect(DatabaseConfig.tableSubjects, 'subjects');
      expect(DatabaseConfig.tableCourseSections, 'course_sections');
      expect(DatabaseConfig.tableEnrollments, 'enrollments');
      expect(DatabaseConfig.tableCourseMaterials, 'course_materials');
      expect(DatabaseConfig.tableAssignments, 'assignments');
      expect(DatabaseConfig.tableAssignmentSubmissions, 'assignment_submissions');
      expect(DatabaseConfig.tableAttendanceSessions, 'attendance_sessions');
      expect(DatabaseConfig.tableAttendanceRecords, 'attendance_records');
      expect(DatabaseConfig.tableTuitionInvoices, 'tuition_invoices');
      expect(DatabaseConfig.tablePaymentReceipts, 'payment_receipts');
      expect(DatabaseConfig.tableServiceRequests, 'service_requests');
      expect(DatabaseConfig.tableNewsAnnouncements, 'news_announcements');
      expect(DatabaseConfig.tableNotifications, 'notifications');
    });
  });

  group('DatabaseConfig view names (5 Views)', () {
    test('คงที่ชื่อ View ทุกตัวถูกต้อง', () {
      expect(DatabaseConfig.viewStudentProfiles, 'v_student_profiles');
      expect(DatabaseConfig.viewStudentTimetable, 'v_student_timetable');
      expect(DatabaseConfig.viewTeacherTimetable, 'v_teacher_timetable');
      expect(DatabaseConfig.viewTeacherGradeSheet, 'v_teacher_grade_sheet');
      expect(DatabaseConfig.viewStudentFinancialRecords,
          'v_student_financial_records');
    });
  });

  group('DatabaseConfig configuration (Docker Single-DB)', () {
    tearDown(() {
      DatabaseConfig.customUniversityApiUrl = DatabaseConfig.envUniversityApiUrl;
      DatabaseConfig.activeAccessToken = null;
    });

    test('isConfigured เป็น true เมื่อมี UNIVERSITY_API_URL และ false เมื่อค่าว่าง', () {
      expect(DatabaseConfig.isConfigured, isTrue);

      DatabaseConfig.customUniversityApiUrl = '   ';
      expect(DatabaseConfig.isConfigured, isFalse);
    });

    test('defaultHeaders มี Content-Type/Accept และแนบ Bearer JWT เมื่อล็อกอิน', () {
      final guestHeaders = DatabaseConfig.defaultHeaders;
      expect(guestHeaders['Content-Type'], 'application/json');
      expect(guestHeaders['Accept'], 'application/json');
      expect(guestHeaders.containsKey('Authorization'), isFalse);

      DatabaseConfig.activeAccessToken = 'test-jwt-token';
      final authHeaders = DatabaseConfig.defaultHeaders;
      expect(authHeaders['Authorization'], 'Bearer test-jwt-token');
    });

    test('restApiUrl ตัดเครื่องหมาย / ท้าย URL ออกอัตโนมัติ', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      DatabaseConfig.customUniversityApiUrl = 'http://localhost:4000/api///';
      expect(DatabaseConfig.restApiUrl, 'http://localhost:4000/api');
    });

    test('activeRestBaseUrl แปลง localhost → 10.0.2.2 เมื่อรันบน Android', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      DatabaseConfig.customUniversityApiUrl = 'http://localhost:4000/api';
      expect(DatabaseConfig.restApiUrl, 'http://10.0.2.2:4000/api');
    });

    test('activeRestBaseUrl ไม่แปลง host เมื่อรันบน Windows', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      DatabaseConfig.customUniversityApiUrl = 'http://localhost:4000/api';
      expect(DatabaseConfig.restApiUrl, 'http://localhost:4000/api');
    });
  });

  group('applyEmulatorHostMapping (Android Emulator → 10.0.2.2)', () {
    test('แปลง localhost เป็น 10.0.2.2 พร้อมคง port/path', () {
      expect(
        DatabaseConfig.applyEmulatorHostMapping('http://localhost:4000/api'),
        'http://10.0.2.2:4000/api',
      );
    });

    test('แปลง 127.0.0.1 เป็น 10.0.2.2', () {
      expect(
        DatabaseConfig.applyEmulatorHostMapping('http://127.0.0.1:4000/api'),
        'http://10.0.2.2:4000/api',
      );
    });

    test('localhost ไม่มี port ยังแปลงได้', () {
      expect(
        DatabaseConfig.applyEmulatorHostMapping('http://localhost/api'),
        'http://10.0.2.2/api',
      );
    });

    test('ไม่แตะ host ที่เป็น LAN IP (มือถือจริงในวง LAN)', () {
      const lanUrl = 'http://192.168.1.50:4000/api';
      expect(DatabaseConfig.applyEmulatorHostMapping(lanUrl), lanUrl);
    });

    test('ไม่แตะ HTTPS tunnel domain (production)', () {
      const tunnelUrl = 'https://abc-def.trycloudflare.com/api';
      expect(DatabaseConfig.applyEmulatorHostMapping(tunnelUrl), tunnelUrl);
    });

    test('URL ที่ parse ไม่สำเร็จคืนค่าเดิมโดยไม่ throw', () {
      expect(
        DatabaseConfig.applyEmulatorHostMapping('not a url !!!'),
        'not a url !!!',
      );
    });

    test('isAndroidPlatform เป็นจริงเฉพาะเมื่อ target platform เป็น Android', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(DatabaseConfig.isAndroidPlatform, isTrue);

      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(DatabaseConfig.isAndroidPlatform, isFalse);

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(DatabaseConfig.isAndroidPlatform, isFalse);
    });
  });
}
