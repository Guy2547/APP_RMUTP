import 'package:flutter_test/flutter_test.dart';
import 'package:rmutp_campus_app/services/database_config.dart';

void main() {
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
      DatabaseConfig.customUniversityApiUrl = 'http://localhost:4000/api///';
      expect(DatabaseConfig.restApiUrl, 'http://localhost:4000/api');
    });
  });
}
