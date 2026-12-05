import 'package:flutter_test/flutter_test.dart';
import 'package:rmutp_campus_app/providers/app_database_provider.dart';
import 'package:rmutp_campus_app/services/database_config.dart';
import 'package:rmutp_campus_app/services/database_service.dart';

void main() {
  group('DatabaseService helpers & validation', () {
    test('chunkInFilterValues แบ่งรายการไม่เกิน 50 รายการต่อชุด', () {
      final items = List.generate(125, (i) => 'ITEM_${i + 1}');
      final chunks = DatabaseService.chunkInFilterValues(items);

      expect(chunks, hasLength(3));
      expect(chunks[0], hasLength(50));
      expect(chunks[1], hasLength(50));
      expect(chunks[2], hasLength(25));
    });

    test('parseCheckInResponse อ่านเวลาและสถานะจาก Server จริงได้', () {
      final ok = DatabaseService.parseCheckInResponse(
        200,
        '[{"student_id":"650602001","status":"present","check_in_time":"09:04"}]',
      );
      expect(ok.success, isTrue);
      expect(ok.status, 'present');
      expect(ok.checkInTime, '09:04');

      final err = DatabaseService.parseCheckInResponse(
        409,
        '{"error":"คุณได้เช็กชื่อในคาบนี้ไปแล้ว"}',
      );
      expect(err.success, isFalse);
      expect(err.errorMessage, 'คุณได้เช็กชื่อในคาบนี้ไปแล้ว');
    });

    test('Write ops ปฏิเสธ ID ว่างโดยไม่สุ่ม UUID ปลอม', () async {
      final checkInRes = await DatabaseService.checkInAttendance(
        studentId: '650602001',
        sessionId: '   ',
      );
      expect(checkInRes.success, isFalse);
      expect(checkInRes.errorMessage, isNotEmpty);

      final toggleRes = await DatabaseService.toggleAttendanceSession(
        true,
        sessionId: '',
      );
      expect(toggleRes, isFalse);

      final assignRes = await DatabaseService.submitAssignment(
        studentId: '650602001',
        fileName: 'hw.pdf',
        assignmentId: '',
      );
      expect(assignRes, isFalse);
    });

    test('requestPasswordReset และ resetPassword ตรวจสอบ input เบื้องต้น', () async {
      expect(await DatabaseService.requestPasswordReset('   '), isFalse);
      expect(
        await DatabaseService.resetPassword(token: '', newPassword: 'Password123'),
        isFalse,
      );
      expect(
        await DatabaseService.resetPassword(token: 'valid-tok', newPassword: '123'),
        isFalse,
      );
    });
  });

  group('AppDatabaseProvider logout & checkIn safety', () {
    test('logout ล้าง activeSessionId, activeAssignmentId และ token', () {
      final db = AppDatabaseProvider();
      DatabaseConfig.activeAccessToken = 'dummy-jwt';
      db.activeSessionId = '77777777-7777-7777-7777-777777777701';
      db.activeAssignmentId = '66666666-6666-6666-6666-666666666601';

      db.logout();

      expect(db.activeSessionId, isNull);
      expect(db.activeAssignmentId, isNull);
      expect(DatabaseConfig.activeAccessToken, isNull);
    });

    test('checkInCurrentStudent คืนค่าว่างและแจ้ง error เมื่อยังไม่ได้ล็อกอิน', () async {
      final db = AppDatabaseProvider();
      final result = await db.checkInCurrentStudent();
      expect(result, isEmpty);
      expect(db.lastError, 'ยังไม่ได้ล็อกอิน');
    });
  });
}
