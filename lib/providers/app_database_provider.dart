import 'dart:async';
import 'package:flutter/material.dart';
import '../models/attendance_summary.dart';
import '../models/exam_event.dart';
import '../models/grade.dart';
import '../models/news_item.dart';
import '../models/notification_item.dart';
import '../models/request_item.dart';
import '../models/subject.dart';
import '../services/database_config.dart';
import '../services/database_service.dart';

class AppDatabaseProvider extends ChangeNotifier {
  bool isLoading = false;
  String? lastError;

  // ข้อมูลผู้ใช้งานที่เข้าสู่ระบบปัจจุบัน (เริ่มต้นเป็น null จนกว่าจะล็อกอินสำเร็จ)
  AuthenticatedUserSession? currentUser;

  StudentDeepProfile? studentProfile;
  List<FinancialReceiptRecord> financialRecords = [];

  List<Subject> studentTimetable = [];
  List<Subject> teacherTimetable = [];

  List<GradeItem> studentGrades = [];
  List<StudentRow> teacherGradeRows = [];

  String? activeSessionId;
  String? activeAssignmentId;
  bool isAttendanceRoomOpen = true;
  String? attachedHomeworkFile;
  bool isHomeworkSubmitted = false;

  // ข้อมูลเช็กชื่อจะถูกโหลดจากฐานข้อมูลเท่านั้น — ไม่เก็บข้อมูลตัวอย่างไว้ในแอป
  List<AttendanceRecordItem> attendanceRecords = [];
  List<AttendanceCourseSummary> attendanceHistory = [];

  List<RequestItem> allRequests = [];
  List<NewsItem> newsList = [];
  List<NotificationItem> notifications = [];
  List<ExamEvent> examEvents = [];
  List<String> academicCalendar = [];

  String get backendModeLabel {
    return DatabaseConfig.isConfigured
        ? 'University PostgreSQL (Docker Express API)'
        : 'University API (Not Configured)';
  }

  /// อัปเดต URL ของ University API Server แบบ Runtime
  Future<void> updateConnectionConfig({String? universityApiUrl}) async {
    if (universityApiUrl != null) {
      DatabaseConfig.customUniversityApiUrl = universityApiUrl.trim();
    }
    notifyListeners();
    await refreshAllData();
  }

  // ---------------------------------------------------------------------------
  // เข้าสู่ระบบด้วยอีเมลและรหัสผ่านจริง
  // ---------------------------------------------------------------------------
  Future<AuthenticatedUserSession?> loginWithCredentials(
    String email,
    String password,
  ) async {
    isLoading = true;
    lastError = null;
    notifyListeners();

    final AuthenticatedUserSession? session;
    try {
      session = await DatabaseService.authenticateUser(email, password);
    } on AuthFailure catch (e) {
      // ปัญหาเชื่อมต่อ/เซิร์ฟเวอร์/rate limit — แสดงข้อความตรงสาเหตุ
      // ไม่ใช่ "รหัสผ่านไม่ถูกต้อง" เพื่อบังคับให้ผู้ใช้ตรวจสอบ creds ที่ถูกอยู่แล้ว
      isLoading = false;
      lastError = e.message;
      notifyListeners();
      return null;
    }
    if (session == null) {
      isLoading = false;
      lastError = 'อีเมลมหาวิทยาลัย หรือ รหัสผ่านไม่ถูกต้อง';
      notifyListeners();
      return null;
    }

    currentUser = session;
    await refreshAllData();
    isLoading = false;
    notifyListeners();
    return session;
  }

  /// ออกจากระบบ: เพิกถอน Session บน Express API (POST /api/auth/logout)
  /// และล้างข้อมูลทั้งหมดที่โหลดไว้สำหรับผู้ใช้คนก่อนทันที
  void logout() {
    final token = DatabaseConfig.activeAccessToken;
    DatabaseConfig.activeAccessToken = null;
    currentUser = null;
    studentProfile = null;
    financialRecords = [];
    studentTimetable = [];
    teacherTimetable = [];
    studentGrades = [];
    teacherGradeRows = [];
    attendanceRecords = [];
    attendanceHistory = [];
    allRequests = [];
    newsList = [];
    notifications = [];
    examEvents = [];
    academicCalendar = [];
    activeSessionId = null;
    activeAssignmentId = null;
    isAttendanceRoomOpen = true;
    attachedHomeworkFile = null;
    isHomeworkSubmitted = false;
    lastError = null;
    isLoading = false;
    unawaited(DatabaseService.logoutUser(accessToken: token));
    notifyListeners();
  }

  /// ทำเครื่องหมายข้อความทั้งหมดว่าอ่านแล้ว
  Future<void> markAllNotificationsRead() async {
    if (notifications.every((n) => n.isRead)) return;
    for (final n in notifications) {
      n.isRead = true;
    }
    notifyListeners();
    final stuId = currentUser?.studentId ?? '';
    if (stuId.isEmpty) return;
    await DatabaseService.markNotificationsRead(stuId);
  }

  /// โหลดข้อมูลทั้งหมดจากฐานข้อมูลแยกตาม Role ที่ล็อกอินจริง (ไม่ยิงข้ามสิทธิ์)
  Future<void> refreshAllData() async {
    final user = currentUser;
    final stuId = user?.studentId ?? '';
    final tchId = user?.teacherId ?? '';

    if (user == null || (stuId.isEmpty && tchId.isEmpty)) {
      lastError = 'ยังไม่ได้ล็อกอิน';
      return;
    }

    final isTeacherOrAdmin = user.role == 'teacher' || user.role == 'admin';

    examEvents = await DatabaseService.fetchExamEvents();
    final remoteRequests = await DatabaseService.fetchServiceRequests();
    if (remoteRequests.isNotEmpty) {
      allRequests = remoteRequests;
    }
    final remoteNews = await DatabaseService.fetchNewsAnnouncements();
    if (remoteNews.isNotEmpty) {
      newsList = remoteNews;
    }

    final latestSession = await DatabaseService.fetchLatestAttendanceSession();
    if (latestSession != null) {
      activeSessionId = latestSession.id;
      isAttendanceRoomOpen = latestSession.isOpen;
      attendanceRecords =
          await DatabaseService.fetchAttendanceSessionRecords(latestSession.id);
    }

    if (isTeacherOrAdmin) {
      if (tchId.isNotEmpty) {
        final remoteTeacherTimetable =
            await DatabaseService.fetchTeacherTimetable(tchId);
        if (remoteTeacherTimetable.isNotEmpty) {
          teacherTimetable = remoteTeacherTimetable;
        }
      }
      final targetSubject =
          teacherTimetable.isNotEmpty ? teacherTimetable.first.code : 'ENGCE302';
      final remoteGradeSheet =
          await DatabaseService.fetchTeacherGradeSheet(targetSubject);
      if (remoteGradeSheet.isNotEmpty) {
        teacherGradeRows = remoteGradeSheet;
      }
      activeAssignmentId = await DatabaseService.fetchLatestAssignmentId(
        subjectCode: targetSubject,
      );
    } else if (stuId.isNotEmpty) {
      studentProfile = await DatabaseService.fetchStudentDeepProfile(stuId);
      financialRecords = await DatabaseService.fetchFinancialRecords(stuId);
      notifications = await DatabaseService.fetchNotifications(stuId);
      attendanceHistory = await DatabaseService.fetchAttendanceHistory(stuId);

      final remoteStudentTimetable =
          await DatabaseService.fetchStudentTimetable(stuId);
      if (remoteStudentTimetable.isNotEmpty) {
        studentTimetable = remoteStudentTimetable;
      }

      final remoteGrades = await DatabaseService.fetchStudentGrades(stuId);
      if (remoteGrades.isNotEmpty) {
        studentGrades = remoteGrades;
      }

      activeAssignmentId = await DatabaseService.fetchLatestAssignmentId();
    }

    notifyListeners();
  }

  /// กรองตารางเรียนตามวัน ('mon' -> 'MON', 'tue' -> 'TUE', ...)
  List<Subject> getTimetableForDay(bool isTeacher, String dayKey) {
    final code = dayKey.toUpperCase();
    final source = isTeacher ? teacherTimetable : studentTimetable;
    return source.where((s) => s.dayOfWeek.toUpperCase() == code).toList();
  }

  /// รายการคำร้องสำหรับนักศึกษาที่ล็อกอินอยู่
  List<RequestItem> get studentRequests {
    final stuId = currentUser?.studentId ?? '';
    final list = allRequests.where((r) => r.studentId == stuId).toList();
    return list.isNotEmpty ? list : allRequests;
  }

  /// จำนวนนักศึกษาที่ส่งเกรดแล้วในหน้าตัดเกรดของอาจารย์
  int get submittedGradeCount =>
      teacherGradeRows.where((r) => r.status == 'ส่งแล้ว').length;

  /// จำนวนนักศึกษาที่มาเรียนหรือมาสายในคาบเช็กชื่อ
  int get presentAttendanceCount =>
      attendanceRecords
          .where((r) => r.status == 'present' || r.status == 'late')
          .length;

  /// บันทึกร่างหรือส่งเกรดเข้าระบบทะเบียนจริง
  Future<void> saveOrSubmitGrades({
    required String subjectCode,
    required bool submitFinal,
  }) async {
    final tchId = currentUser?.teacherId;
    if (tchId == null) {
      lastError = 'เฉพาะอาจารย์ที่ล็อกอินเท่านั้นที่ส่งเกรดได้';
      notifyListeners();
      return;
    }
    final ok = await DatabaseService.saveTeacherGrades(
      subjectCode,
      teacherGradeRows,
      submitFinal: submitFinal,
      teacherId: tchId,
    );
    if (!ok) {
      lastError = 'บันทึกคะแนนไม่สำเร็จ กรุณาตรวจสอบช่วงคะแนนและการเชื่อมต่อ';
      notifyListeners();
      return;
    }
    if (submitFinal) {
      for (final row in teacherGradeRows) {
        row.status = 'ส่งแล้ว';
      }
    }
    lastError = null;
    notifyListeners();
  }

  /// นักศึกษากดเช็กชื่อเข้าเรียนด้วย Session จริงและเวลาจริงจาก Database Server
  Future<String> checkInCurrentStudent() async {
    final stuId = currentUser?.studentId ?? '';
    if (stuId.isEmpty) {
      lastError = 'ยังไม่ได้ล็อกอิน';
      notifyListeners();
      return '';
    }

    if (activeSessionId == null || activeSessionId!.isEmpty) {
      final latest = await DatabaseService.fetchLatestAttendanceSession();
      activeSessionId = latest?.id;
    }
    final sessionId = activeSessionId ?? '';
    if (sessionId.isEmpty) {
      lastError = 'ไม่พบห้องเช็กชื่อที่เปิดใช้งานในขณะนี้';
      notifyListeners();
      return '';
    }

    final result = await DatabaseService.checkInAttendance(
      studentId: stuId,
      sessionId: sessionId,
    );
    if (!result.success) {
      lastError = result.errorMessage ?? 'เช็คชื่อไม่สำเร็จ';
      notifyListeners();
      return '';
    }

    final serverTime = (result.checkInTime ?? '').trim();
    final serverStatus = result.status ?? 'present';
    for (final rec in attendanceRecords) {
      if (rec.studentId == stuId) {
        rec.status = serverStatus;
        if (serverTime.isNotEmpty) {
          rec.checkInTime = serverTime;
        }
      }
    }
    lastError = null;
    notifyListeners();
    return serverTime;
  }

  /// อาจารย์เปิด/ปิดห้องเช็กชื่อ (ใช้ Session ID จริงจากฐานข้อมูล)
  Future<void> toggleAttendanceRoom(bool open) async {
    if (activeSessionId == null || activeSessionId!.isEmpty) {
      final latest = await DatabaseService.fetchLatestAttendanceSession();
      activeSessionId = latest?.id;
    }
    final sessionId = activeSessionId ?? '';
    if (sessionId.isEmpty) {
      lastError = 'ไม่พบห้องเช็กชื่อที่ต้องการเปิด/ปิด';
      notifyListeners();
      return;
    }

    final ok = await DatabaseService.toggleAttendanceSession(
      open,
      sessionId: sessionId,
    );
    if (!ok) {
      lastError = 'เปลี่ยนสถานะห้องเช็กชื่อไม่สำเร็จ';
      notifyListeners();
      return;
    }
    isAttendanceRoomOpen = open;
    lastError = null;
    notifyListeners();
  }

  /// อาจารย์กดส่งแจ้งเตือนไลน์หานักศึกษาที่ยังไม่มาเรียน
  void remindStudentViaLine(String studentId) {
    for (final rec in attendanceRecords) {
      if (rec.studentId == studentId) {
        rec.remindedViaLine = true;
      }
    }
    notifyListeners();
  }

  /// นักศึกษาแนบไฟล์และกดส่งการบ้าน
  void attachHomeworkFile(String fileName) {
    attachedHomeworkFile = fileName;
    notifyListeners();
  }

  Future<void> submitHomeworkFile() async {
    final stuId = currentUser?.studentId ?? '';
    if (stuId.isEmpty) {
      lastError = 'ยังไม่ได้ล็อกอิน';
      notifyListeners();
      return;
    }
    if (activeAssignmentId == null || activeAssignmentId!.isEmpty) {
      activeAssignmentId = await DatabaseService.fetchLatestAssignmentId();
    }
    final assignmentId = activeAssignmentId ?? '';
    if (assignmentId.isEmpty) {
      lastError = 'ไม่พบรายการงานที่เปิดรับส่งในระบบ';
      notifyListeners();
      return;
    }

    final file = attachedHomeworkFile ?? '${stuId}_HW6_ER_3NF.pdf';
    final ok = await DatabaseService.submitAssignment(
      studentId: stuId,
      fileName: file,
      assignmentId: assignmentId,
    );
    if (!ok) {
      lastError = 'ส่งงานไม่สำเร็จ กรุณาตรวจสอบไฟล์และการเชื่อมต่อ';
      notifyListeners();
      return;
    }

    attachedHomeworkFile = file;
    isHomeworkSubmitted = true;
    lastError = null;
    notifyListeners();
  }

  /// นักศึกษาสร้างคำร้องใหม่
  Future<RequestItem> submitNewServiceRequest({
    required String category,
    required String title,
    required String description,
  }) async {
    final stuId = currentUser?.studentId ?? '';
    final tchId = currentUser?.teacherId;
    if (stuId.isEmpty) {
      lastError = 'ยังไม่ได้ล็อกอิน';
      throw Exception('ยังไม่ได้ล็อกอิน');
    }
    try {
      final created = await DatabaseService.createServiceRequest(
        studentId: stuId,
        category: category,
        title: title,
        description: description,
        teacherId: tchId,
      );
      allRequests.insert(0, created);
      lastError = null;
      notifyListeners();
      return created;
    } catch (e) {
      lastError = 'ส่งคำร้องไม่สำเร็จ กรุณาลองใหม่อีกครั้ง';
      notifyListeners();
      rethrow;
    }
  }

  /// อาจารย์กดอนุมัติหรือตีกลับคำร้อง
  Future<void> reviewServiceRequest({
    required String requestCode,
    required bool approved,
  }) async {
    final ok = await DatabaseService.updateServiceRequestStatus(
      requestCode: requestCode,
      approved: approved,
    );
    if (!ok) {
      lastError = 'อัปเดตสถานะคำร้องไม่สำเร็จ';
      notifyListeners();
      return;
    }
    for (final req in allRequests) {
      if (req.id == requestCode) {
        req.status = approved ? 'เสร็จแล้ว • โหลด PDF' : 'ตีกลับให้แก้ไขเอกสาร';
        req.statusTeacher = approved ? 'เสร็จสิ้น' : 'ตีกลับ';
        req.chipColor = approved ? Colors.green : Colors.red;
        req.progress = approved ? 1.0 : 0.2;
      }
    }
    lastError = null;
    notifyListeners();
  }

  /// อาจารย์ลงประกาศข่าวสารใหม่
  Future<void> publishTeacherAnnouncement({
    required String title,
    required String type,
    required String detail,
  }) async {
    final tchId = currentUser?.teacherId ?? '';
    if (tchId.isEmpty) {
      lastError = 'ยังไม่ได้ล็อกอินในฐานะอาจารย์';
      notifyListeners();
      return;
    }
    try {
      final created = await DatabaseService.createNewsAnnouncement(
        title: title,
        type: type,
        detail: detail,
        teacherId: tchId,
      );
      newsList.insert(0, created);
      lastError = null;
      notifyListeners();
    } catch (_) {
      lastError = 'ลงประกาศข่าวสารไม่สำเร็จ';
      notifyListeners();
    }
  }
}
