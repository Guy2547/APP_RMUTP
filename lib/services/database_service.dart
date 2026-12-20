import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../models/attendance_summary.dart';
import '../models/exam_event.dart';
import '../models/grade.dart';
import '../models/news_item.dart';
import '../models/notification_item.dart';
import '../models/request_item.dart';
import '../models/subject.dart';
import 'database_config.dart';

/// ข้อผิดพลาดการเข้าสู่ระบบที่แยกแยะสาเหตุได้ — เพื่อให้หน้าจอแสดงข้อความตรงปัญหา
/// (เชื่อมต่อเซิร์ฟเวอร์ไม่ได้ / rate limit / เซิร์ฟเวอร์ผิด) แทนที่จะขึ้น
/// "อีเมลหรือรหัสผ่านไม่ถูกต้อง" เสมอแม้ปัญหาจริงคือการเชื่อมต่อ
class AuthFailure implements Exception {
  AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// โมเดลข้อมูลผู้ใช้งานที่เข้าสู่ระบบสำเร็จ
class AuthenticatedUserSession {
  final String email;
  final String role; // 'student' | 'teacher' | 'admin'
  final String? studentId;
  final String? teacherId;
  final String displayName;
  final String subtitleInfo;
  final double gpax;
  final double currentTermGpa;
  final int earnedCredits;
  final int totalCreditsRequired;

  AuthenticatedUserSession({
    required this.email,
    required this.role,
    this.studentId,
    this.teacherId,
    required this.displayName,
    required this.subtitleInfo,
    this.gpax = 0.0,
    this.currentTermGpa = 0.0,
    this.earnedCredits = 0,
    this.totalCreditsRequired = 0,
  });

  bool get isTeacher => role == 'teacher';
}

/// โมเดลข้อมูลประวัติเชิงลึกของนักศึกษา (ใช้ PDPA Masking สำหรับ citizenId)
class StudentDeepProfile {
  final String studentId;
  final String fullNameTh;
  final String fullNameEn;
  final String universityEmail;
  final String citizenId;
  final String birthDate;
  final String bloodGroup;
  final String facultyNameTh;
  final String campus;
  final String departmentNameTh;
  final String degreeNameTh;
  final int yearLevel;
  final double gpax;
  final double currentTermGpa;
  final String creditsProgressLabel;
  final String advisorName;
  final String phone;
  final String lineId;
  final String currentAddress;
  final String permanentAddress;
  final String emergencyContactName;
  final String emergencyContactRelation;
  final String emergencyContactPhone;

  StudentDeepProfile({
    required this.studentId,
    required this.fullNameTh,
    required this.fullNameEn,
    required this.universityEmail,
    required this.citizenId,
    required this.birthDate,
    required this.bloodGroup,
    required this.facultyNameTh,
    required this.campus,
    required this.departmentNameTh,
    required this.degreeNameTh,
    required this.yearLevel,
    required this.gpax,
    required this.currentTermGpa,
    required this.creditsProgressLabel,
    required this.advisorName,
    required this.phone,
    required this.lineId,
    required this.currentAddress,
    required this.permanentAddress,
    required this.emergencyContactName,
    required this.emergencyContactRelation,
    required this.emergencyContactPhone,
  });
}

/// โมเดลข้อมูลใบแจ้งหนี้ค่าเทอมและใบเสร็จรับเงินอิเล็กทรอนิกส์ (e-Receipt)
class FinancialReceiptRecord {
  final String invoiceNo;
  final String termLabel;
  final double tuitionFee;
  final double universityFee;
  final double labEquipmentFee;
  final double scholarshipDiscount;
  final double totalAmount;
  final String dueDate;
  final String paymentStatus;
  final String? receiptNo;
  final String? bankName;
  final String? transactionRef;
  final String? paidAt;
  final String? receiptPdfUrl;

  FinancialReceiptRecord({
    required this.invoiceNo,
    required this.termLabel,
    required this.tuitionFee,
    required this.universityFee,
    required this.labEquipmentFee,
    required this.scholarshipDiscount,
    required this.totalAmount,
    required this.dueDate,
    required this.paymentStatus,
    this.receiptNo,
    this.bankName,
    this.transactionRef,
    this.paidAt,
    this.receiptPdfUrl,
  });
}

/// โมเดลรายการเช็กชื่อรายบุคคล
class AttendanceRecordItem {
  final String studentId;
  final String studentName;
  String status; // 'present' | 'late' | 'absent' | 'leave'
  String? checkInTime;
  bool remindedViaLine;

  AttendanceRecordItem({
    required this.studentId,
    required this.studentName,
    required this.status,
    this.checkInTime,
    this.remindedViaLine = false,
  });
}

/// โมเดลข้อมูลคาบเช็กชื่อล่าสุดจาก attendance_sessions
class AttendanceSessionInfo {
  final String id;
  final String subjectCode;
  final String roomCode;
  final bool isOpen;
  final String openTimeLabel;

  const AttendanceSessionInfo({
    required this.id,
    required this.subjectCode,
    required this.roomCode,
    required this.isOpen,
    required this.openTimeLabel,
  });
}

/// ผลลัพธ์การเช็กชื่อเข้าเรียนจาก Server (คืนเวลาจริงของ DB Server)
class CheckInResult {
  final bool success;
  final String? checkInTime;
  final String? status;
  final String? errorMessage;

  const CheckInResult({
    required this.success,
    this.checkInTime,
    this.status,
    this.errorMessage,
  });
}

class DatabaseService {
  static const Duration _timeout = Duration(seconds: 6);
  static const int maxUploadBytes = 5242880; // 5 MB
  static const int maxInFilterItems = 50;
  static const List<String> _allowedExtensions = [
    '.pdf',
    '.png',
    '.jpg',
    '.jpeg',
    '.docx',
  ];
  static const Set<String> _allowedMimeTypes = {
    'application/pdf',
    'image/png',
    'image/jpeg',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  };

  /// Secure Storage สำหรับเก็บ Access Token แบบเข้ารหัส (Keystore / Keychain)
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _tokenKey = 'rmutp_access_token';

  /// สร้าง UUID แบบสุ่ม (เวอร์ชัน 4) ใช้สำหรับรหัสคำร้องใหม่เท่านั้น
  static String _generateUuid() {
    final random = Random.secure();
    return List.generate(36, (i) {
      if (i == 8 || i == 13 || i == 18 || i == 23) return '-';
      if (i == 14) return '4';
      if (i == 19) return '89ab'[random.nextInt(4)];
      return '0123456789abcdef'[random.nextInt(16)];
    }).join();
  }

  /// แบ่งชุดรายการสำหรับตัวกรอง `in.(...)` ไม่ให้เกินลิมิตของ API Server
  static List<List<String>> chunkInFilterValues(
    Iterable<String> values, {
    int maxPerChunk = maxInFilterItems,
  }) {
    final cleaned = values
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    if (cleaned.isEmpty) return [];
    final size = maxPerChunk < 1 ? 1 : maxPerChunk;
    final chunks = <List<String>>[];
    for (var i = 0; i < cleaned.length; i += size) {
      final end = (i + size) < cleaned.length ? i + size : cleaned.length;
      chunks.add(cleaned.sublist(i, end));
    }
    return chunks;
  }

  /// ปกปิดเลขบัตรประชาชนตามหลัก PDPA: 1-xxxx-xxxxx-xx-x
  static String maskCitizenId(String? rawCid) {
    final clean = (rawCid ?? '').trim();
    if (clean.contains('xxxx')) return clean;
    if (clean.length < 13) return 'x-xxxx-xxxxx-xx-x';
    return '${clean[0]}-xxxx-xxxxx-${clean.substring(10, 12)}-${clean[12]}';
  }

  /// ล้าง Session Token ฝั่ง Client (ทั้งหน่วยความจำและ Secure Storage)
  static Future<void> clearSession() async {
    DatabaseConfig.activeAccessToken = null;
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {
      // ป้องกัน MissingPluginException ในสภาพแวดล้อม Unit Test
    }
  }

  /// เพิกถอน Session บน Express API (`POST /api/auth/logout`) และล้าง Token ฝั่ง Client
  static Future<void> logoutUser({String? accessToken}) async {
    final token = (accessToken ?? DatabaseConfig.activeAccessToken ?? '').trim();
    try {
      if (canCallRemoteApi && token.isNotEmpty) {
        final uri = Uri.parse('${DatabaseConfig.activeRestBaseUrl}/auth/logout');
        await http
            .post(
              uri,
              headers: {
                'Authorization': 'Bearer $token',
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            )
            .timeout(_timeout);
      }
    } catch (_) {
      // ไม่บล็อกการออกจากระบบฝั่ง Client เมื่อเครือข่ายขัดข้อง
    } finally {
      await clearSession();
    }
  }

  /// ตรวจสอบว่าสามารถติดต่อ University API Server ได้หรือไม่
  static bool get canCallRemoteApi => DatabaseConfig.isConfigured;

  // ---------------------------------------------------------------------------
  // 1. ระบบตรวจสอบการเข้าสู่ระบบ และรีเซ็ตรหัสผ่าน
  // ---------------------------------------------------------------------------
  /// ตรวจสอบตัวตนกับ Express API (`/rpc/sp_authenticate_user`)
  ///
  /// ผลลัพธ์:
  /// - คืน [AuthenticatedUserSession] เมื่อสำเร็จ
  /// - คืน `null` เมื่อ credentials ผิดจริง (HTTP 401/403 หรือไม่มีแถวคืนกลับ)
  /// - โยน [AuthFailure] เมื่อเป็นปัญหาเชื่อมต่อ/เซิร์ฟเวอร์/rate limit
  ///   เพื่อให้ provider แสดงข้อความตรงสาเหตุ แทนที่จะขึ้น "รหัสผ่านไม่ถูกต้อง" เสมอ
  static Future<AuthenticatedUserSession?> authenticateUser(
    String email,
    String password,
  ) async {
    final cleanEmail = email.trim().toLowerCase();
    await clearSession();

    if (!canCallRemoteApi) {
      throw AuthFailure('ยังไม่ได้ตั้งค่า University API URL (UNIVERSITY_API_URL)');
    }

    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/rpc/sp_authenticate_user',
      );
      final res = await http
          .post(
            uri,
            headers: DatabaseConfig.defaultHeaders,
            body: jsonEncode({
              'p_email': cleanEmail,
              'p_password': password,
            }),
          )
          .timeout(_timeout);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final List<dynamic> data = jsonDecode(res.body);
        if (data.isEmpty) return null;
        final row = data.first as Map<String, dynamic>;

        final token =
            row['access_token']?.toString() ?? row['session_token']?.toString();
        if (token != null && token.isNotEmpty) {
          DatabaseConfig.activeAccessToken = token;
          try {
            await _storage.write(key: _tokenKey, value: token);
          } catch (_) {}
        }

        return AuthenticatedUserSession(
          email: row['email']?.toString() ?? cleanEmail,
          role: row['role']?.toString() ?? 'student',
          studentId: row['student_id']?.toString(),
          teacherId: row['teacher_id']?.toString(),
          displayName: row['display_name']?.toString() ?? cleanEmail,
          subtitleInfo: row['subtitle_info']?.toString() ?? '',
          gpax: double.tryParse(row['gpax']?.toString() ?? '') ?? 0.0,
          currentTermGpa:
              double.tryParse(row['current_term_gpa']?.toString() ?? '') ??
                  0.0,
          earnedCredits:
              int.tryParse(row['earned_credits']?.toString() ?? '') ?? 0,
          totalCreditsRequired:
              int.tryParse(row['total_credits_required']?.toString() ?? '') ??
                  0,
        );
      }

      if (res.statusCode == 401 || res.statusCode == 403) {
        return null; // credentials ผิดจริง
      }
      if (res.statusCode == 429) {
        throw AuthFailure(
          'มีการพยายามเข้าสู่ระบบหลายครั้งเกินไป กรุณารอ 15 นาทีแล้วลองใหม่',
        );
      }
      throw AuthFailure(
        'เซิร์ฟเวอร์ตอบกลับผิดพลาด (HTTP ${res.statusCode}) กรุณาลองใหม่อีกครั้ง',
      );
    } on AuthFailure {
      rethrow;
    } catch (_) {
      // connection refused / timeout / cleartext ถูกบล็อก ฯลฯ — ไม่ใช่เรื่อง credentials
      throw AuthFailure(
        'เชื่อมต่อ University API ไม่สำเร็จ — ตรวจสอบว่า Docker (พอร์ต 4000) '
        'กำลังรันอยู่ และใช้ http://10.0.2.2:4000/api บน Android Emulator',
      );
    }
  }

  /// ส่งคำขอรีเซ็ตรหัสผ่านไปยัง `/rpc/sp_request_password_reset`
  static Future<bool> requestPasswordReset(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !canCallRemoteApi) return false;
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/rpc/sp_request_password_reset',
      );
      final res = await http
          .post(
            uri,
            headers: DatabaseConfig.defaultHeaders,
            body: jsonEncode({'p_email': cleanEmail}),
          )
          .timeout(_timeout);
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  /// ตั้งรหัสผ่านใหม่ด้วย Reset Token ผ่าน `/rpc/sp_reset_password`
  static Future<bool> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final cleanToken = token.trim();
    if (cleanToken.isEmpty || newPassword.length < 8 || !canCallRemoteApi) {
      return false;
    }
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/rpc/sp_reset_password',
      );
      final res = await http
          .post(
            uri,
            headers: DatabaseConfig.defaultHeaders,
            body: jsonEncode({
              'p_token': cleanToken,
              'p_new_password': newPassword,
            }),
          )
          .timeout(_timeout);
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // 2. ดึงข้อมูลโปรไฟล์เชิงลึกของนักศึกษา (v_student_profiles + PDPA Masking)
  // ---------------------------------------------------------------------------
  static Future<StudentDeepProfile> fetchStudentDeepProfile(
    String studentId,
  ) async {
    if (canCallRemoteApi && studentId.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
          '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.viewStudentProfiles}?student_id=eq.${Uri.encodeComponent(studentId)}',
        );
        final res = await http
            .get(uri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          if (list.isNotEmpty) {
            final r = list.first as Map<String, dynamic>;
            return StudentDeepProfile(
              studentId: r['student_id']?.toString() ?? studentId,
              fullNameTh: r['full_name_th']?.toString() ?? '-',
              fullNameEn: r['full_name_en']?.toString() ?? '-',
              universityEmail: r['university_email']?.toString() ?? '-',
              citizenId: maskCitizenId(r['citizen_id']?.toString()),
              birthDate: r['birth_date']?.toString() ?? '-',
              bloodGroup: r['blood_group']?.toString() ?? '-',
              facultyNameTh: r['faculty_name_th']?.toString() ?? '-',
              campus: r['campus']?.toString() ?? '-',
              departmentNameTh: r['department_name_th']?.toString() ?? '-',
              degreeNameTh: r['degree_name_th']?.toString() ?? '-',
              yearLevel: int.tryParse(r['year_level']?.toString() ?? '') ?? 0,
              gpax: double.tryParse(r['gpax']?.toString() ?? '') ?? 0.0,
              currentTermGpa:
                  double.tryParse(r['current_term_gpa']?.toString() ?? '') ??
                      0.0,
              creditsProgressLabel:
                  r['credits_progress_label']?.toString() ?? '0/0',
              advisorName: r['advisor_name']?.toString() ?? '-',
              phone: r['phone']?.toString() ?? '-',
              lineId: r['line_id']?.toString() ?? '-',
              currentAddress: r['current_address']?.toString() ?? '-',
              permanentAddress:
                  '${r['permanent_address'] ?? ''} ${r['subdistrict'] ?? ''} ${r['district'] ?? ''} ${r['province'] ?? ''} ${r['postal_code'] ?? ''}'
                      .trim(),
              emergencyContactName:
                  r['emergency_contact_name']?.toString() ?? '-',
              emergencyContactRelation:
                  r['emergency_contact_relation']?.toString() ?? '-',
              emergencyContactPhone:
                  r['emergency_contact_phone']?.toString() ?? '-',
            );
          }
        }
      } catch (_) {}
    }

    return _defaultDeepProfile(studentId);
  }

  // ---------------------------------------------------------------------------
  // 3. ดึงประวัติค่าเทอมและใบเสร็จรับเงิน (v_student_financial_records)
  // ---------------------------------------------------------------------------
  static Future<List<FinancialReceiptRecord>> fetchFinancialRecords(
    String studentId,
  ) async {
    if (canCallRemoteApi && studentId.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
          '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.viewStudentFinancialRecords}?student_id=eq.${Uri.encodeComponent(studentId)}',
        );
        final res = await http
            .get(uri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          if (list.isNotEmpty) {
            return list.map((e) {
              final r = e as Map<String, dynamic>;
              return FinancialReceiptRecord(
                invoiceNo: r['invoice_no']?.toString() ?? '',
                termLabel: r['term_label']?.toString() ?? '-',
                tuitionFee:
                    double.tryParse(r['tuition_fee']?.toString() ?? '') ?? 0.0,
                universityFee:
                    double.tryParse(r['university_fee']?.toString() ?? '') ??
                        0.0,
                labEquipmentFee:
                    double.tryParse(r['lab_equipment_fee']?.toString() ?? '') ??
                        0.0,
                scholarshipDiscount: double.tryParse(
                      r['scholarship_discount']?.toString() ?? '',
                    ) ??
                    0.0,
                totalAmount:
                    double.tryParse(r['total_amount']?.toString() ?? '') ?? 0.0,
                dueDate: r['due_date']?.toString() ?? '-',
                paymentStatus: r['payment_status']?.toString() ?? 'unpaid',
                receiptNo: r['receipt_no']?.toString(),
                bankName: r['bank_name']?.toString(),
                transactionRef: r['transaction_ref']?.toString(),
                paidAt: r['paid_at']?.toString(),
                receiptPdfUrl: r['receipt_pdf_url']?.toString(),
              );
            }).toList();
          }
        }
      } catch (_) {}
    }

    return _defaultFinancialRecords(studentId);
  }

  // ---------------------------------------------------------------------------
  // 4. ดึงตารางเรียนและรายวิชา (v_student_timetable & v_teacher_timetable)
  // ---------------------------------------------------------------------------
  static Future<List<Subject>> fetchStudentTimetable(String studentId) async {
    if (canCallRemoteApi && studentId.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
          '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.viewStudentTimetable}?student_id=eq.${Uri.encodeComponent(studentId)}',
        );
        final res = await http
            .get(uri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          if (list.isNotEmpty) {
            return list.map((e) {
              final r = e as Map<String, dynamic>;
              return Subject(
                code: r['code']?.toString() ?? '',
                name: r['name']?.toString() ?? '',
                section: r['section']?.toString() ?? '-',
                dayOfWeek: r['day_of_week']?.toString() ?? '',
                time: r['time']?.toString() ?? '',
                room: r['room']?.toString() ?? '',
                teacher: r['teacher']?.toString() ?? '-',
                status: r['status']?.toString() ?? '-',
                courseSummary: r['course_summary']?.toString() ?? '',
                progress: int.tryParse(r['progress']?.toString() ?? '') ?? 0,
                pendingAssignments:
                    int.tryParse(r['pending_assignments']?.toString() ?? '') ??
                        0,
                isLab: r['is_lab'] == true,
              );
            }).toList();
          }
        }
      } catch (_) {}
    }
    return [];
  }

  static Future<List<Subject>> fetchTeacherTimetable(String teacherId) async {
    if (canCallRemoteApi && teacherId.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
          '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.viewTeacherTimetable}?teacher_id=eq.${Uri.encodeComponent(teacherId)}',
        );
        final res = await http
            .get(uri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          if (list.isNotEmpty) {
            return list.map((e) {
              final r = e as Map<String, dynamic>;
              return Subject(
                code: r['code']?.toString() ?? '',
                name: r['course_name']?.toString() ?? '',
                section: r['section']?.toString() ?? '-',
                dayOfWeek: r['day_of_week']?.toString() ?? '',
                time: r['time']?.toString() ?? '',
                room: r['room']?.toString() ?? '',
                teacher: r['student_count_label']?.toString() ?? '-',
                status: r['status']?.toString() ?? '-',
                courseSummary: r['course_summary']?.toString() ?? '',
                progress: int.tryParse(r['progress']?.toString() ?? '') ?? 0,
              );
            }).toList();
          }
        }
      } catch (_) {}
    }
    return [];
  }

  // ---------------------------------------------------------------------------
  // 5. ดึงผลการเรียนและใบกรอกคะแนนอาจารย์ + บันทึกเกรดแบบ Transaction
  // ---------------------------------------------------------------------------
  static Future<List<GradeItem>> fetchStudentGrades(String studentId) async {
    if (canCallRemoteApi && studentId.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
          '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.viewStudentGrades}?student_id=eq.${Uri.encodeComponent(studentId)}',
        );
        final res = await http
            .get(uri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          if (list.isNotEmpty) {
            return list.map((e) {
              final r = e as Map<String, dynamic>;
              return GradeItem(
                subjectCode: r['subject_code']?.toString() ?? '',
                subjectName: r['subject_name']?.toString() ?? '',
                letter: r['letter']?.toString() ?? '-',
                score: double.tryParse(r['score']?.toString() ?? '') ?? 0.0,
                isWarning: r['is_warning'] == true,
                credits: int.tryParse(r['credits']?.toString() ?? '') ?? 0,
                termLabel: r['term_label']?.toString() ?? '',
                isCurrent: r['is_current'] == true,
              );
            }).toList();
          }
        }
      } catch (_) {}
    }
    return [];
  }

  static Future<List<StudentRow>> fetchTeacherGradeSheet(
    String subjectCode,
  ) async {
    if (canCallRemoteApi && subjectCode.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
          '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.viewTeacherGradeSheet}?subject_code=eq.${Uri.encodeComponent(subjectCode)}',
        );
        final res = await http
            .get(uri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          if (list.isNotEmpty) {
            return list.map((e) {
              final r = e as Map<String, dynamic>;
              return StudentRow(
                id: r['id']?.toString() ?? '',
                name: r['full_name']?.toString() ?? r['name']?.toString() ?? '',
                midterm: int.tryParse(r['midterm']?.toString() ?? '') ?? 0,
                finalExam:
                    int.tryParse(r['final_exam']?.toString() ?? '') ?? 0,
                coursework:
                    int.tryParse(r['coursework']?.toString() ?? '') ?? 0,
                status: r['status']?.toString() ?? 'ร่าง',
              );
            }).toList();
          }
        }
      } catch (_) {}
    }
    return [];
  }

  static Future<bool> saveTeacherGrades(
    String subjectCode,
    List<StudentRow> rows, {
    required bool submitFinal,
    required String teacherId,
  }) async {
    for (final row in rows) {
      if (row.midterm < 0 ||
          row.midterm > 30 ||
          row.finalExam < 0 ||
          row.finalExam > 40 ||
          row.coursework < 0 ||
          row.coursework > 30) {
        return false;
      }
    }

    if (!canCallRemoteApi) return false;
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/rpc/sp_submit_section_grades',
      );
      final payload = rows
          .map(
            (r) => {
              'student_id': r.id,
              'midterm': r.midterm,
              'final_exam': r.finalExam,
              'coursework': r.coursework,
            },
          )
          .toList();

      final res = await http
          .post(
            uri,
            headers: DatabaseConfig.defaultHeaders,
            body: jsonEncode({
              'p_teacher_id': teacherId,
              'p_subject_code': subjectCode,
              'p_grades': payload,
              'p_submit_final': submitFinal,
            }),
          )
          .timeout(_timeout);
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // 6. ระบบเช็กชื่อเข้าเรียน (ใช้ Session ID จริงและเวลา Server จาก PostgreSQL)
  // ---------------------------------------------------------------------------
  static Future<AttendanceSessionInfo?> fetchLatestAttendanceSession() async {
    if (!canCallRemoteApi) return null;
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableAttendanceSessions}?order=opened_at.desc',
      );
      final res = await http
          .get(uri, headers: DatabaseConfig.defaultHeaders)
          .timeout(_timeout);
      if (res.statusCode != 200) return null;
      final List<dynamic> list = jsonDecode(res.body);
      if (list.isEmpty) return null;

      Map<String, dynamic> chosen = list.first as Map<String, dynamic>;
      for (final item in list) {
        final m = item as Map<String, dynamic>;
        if (m['is_open'] == true) {
          chosen = m;
          break;
        }
      }
      final id = chosen['id']?.toString() ?? '';
      if (id.isEmpty) return null;
      return AttendanceSessionInfo(
        id: id,
        subjectCode: chosen['subject_code']?.toString() ?? '',
        roomCode: chosen['room_code']?.toString() ?? '',
        isOpen: chosen['is_open'] == true,
        openTimeLabel: chosen['open_time_label']?.toString() ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  static Future<List<AttendanceRecordItem>> fetchAttendanceSessionRecords(
    String sessionId,
  ) async {
    if (!canCallRemoteApi || sessionId.trim().isEmpty) return [];
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableAttendanceRecords}?session_id=eq.${Uri.encodeComponent(sessionId)}',
      );
      final res = await http
          .get(uri, headers: DatabaseConfig.defaultHeaders)
          .timeout(_timeout);
      if (res.statusCode != 200) return [];
      final List<dynamic> list = jsonDecode(res.body);
      return list.map((e) {
        final r = e as Map<String, dynamic>;
        final sid = r['student_id']?.toString() ?? '';
        return AttendanceRecordItem(
          studentId: sid,
          studentName: sid,
          status: r['status']?.toString() ?? 'absent',
          checkInTime: r['check_in_time']?.toString(),
          remindedViaLine: r['reminded_via_line'] == true,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static CheckInResult parseCheckInResponse(int statusCode, String body) {
    try {
      final decoded = jsonDecode(body);
      if (statusCode >= 200 && statusCode < 300) {
        if (decoded is List && decoded.isNotEmpty) {
          final first = decoded.first as Map<String, dynamic>;
          return CheckInResult(
            success: true,
            checkInTime: first['check_in_time']?.toString(),
            status: first['status']?.toString(),
          );
        }
        return const CheckInResult(success: true);
      }
      if (decoded is Map<String, dynamic> && decoded['error'] != null) {
        return CheckInResult(
          success: false,
          errorMessage: decoded['error'].toString(),
        );
      }
    } catch (_) {}
    return const CheckInResult(
      success: false,
      errorMessage: 'ไม่สามารถเช็กชื่อเข้าเรียนได้ กรุณาลองใหม่อีกครั้ง',
    );
  }

  static Future<CheckInResult> checkInAttendance({
    required String studentId,
    required String sessionId,
    String method = 'qr_scan',
  }) async {
    final cleanSid = sessionId.trim();
    if (cleanSid.isEmpty) {
      return const CheckInResult(
        success: false,
        errorMessage: 'ไม่พบห้องเช็กชื่อที่เปิดใช้งานในขณะนี้',
      );
    }
    if (!canCallRemoteApi) {
      return const CheckInResult(
        success: false,
        errorMessage: 'ยังไม่ได้ตั้งค่าการเชื่อมต่อฐานข้อมูล',
      );
    }
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/rpc/sp_check_in_attendance',
      );
      final res = await http
          .post(
            uri,
            headers: DatabaseConfig.defaultHeaders,
            body: jsonEncode({
              'p_session_id': cleanSid,
              'p_student_id': studentId,
              'p_method': method,
            }),
          )
          .timeout(_timeout);
      return parseCheckInResponse(res.statusCode, res.body);
    } catch (_) {
      return const CheckInResult(
        success: false,
        errorMessage: 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์เช็กชื่อได้',
      );
    }
  }

  static Future<bool> toggleAttendanceSession(
    bool isOpen, {
    required String sessionId,
  }) async {
    final cleanSid = sessionId.trim();
    if (cleanSid.isEmpty || !canCallRemoteApi) return false;
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableAttendanceSessions}?id=eq.${Uri.encodeComponent(cleanSid)}',
      );
      final res = await http
          .patch(
            uri,
            headers: DatabaseConfig.defaultHeaders,
            body: jsonEncode({'is_open': isOpen}),
          )
          .timeout(_timeout);
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // 7. ระบบส่งการบ้าน (ใช้ Assignment ID จริง + ตรวจสอบไฟล์/ขนาด/MIME)
  // ---------------------------------------------------------------------------
  static Future<String?> fetchLatestAssignmentId({String? subjectCode}) async {
    if (!canCallRemoteApi) return null;
    try {
      final filter = subjectCode != null && subjectCode.trim().isNotEmpty
          ? '?subject_code=eq.${Uri.encodeComponent(subjectCode.trim())}&order=due_date.asc'
          : '?order=due_date.asc';
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableAssignments}$filter',
      );
      final res = await http
          .get(uri, headers: DatabaseConfig.defaultHeaders)
          .timeout(_timeout);
      if (res.statusCode != 200) return null;
      final List<dynamic> list = jsonDecode(res.body);
      if (list.isEmpty) return null;
      final id = (list.first as Map<String, dynamic>)['id']?.toString() ?? '';
      return id.isEmpty ? null : id;
    } catch (_) {
      return null;
    }
  }

  static bool isValidUploadFile(
    String fileName, {
    int fileSizeBytes = 256000,
    String mimeType = 'application/pdf',
  }) {
    final lower = fileName.trim().toLowerCase();
    if (lower.contains('..') || lower.contains('/') || lower.contains('\\')) {
      return false;
    }
    final hasValidExt = _allowedExtensions.any((ext) => lower.endsWith(ext));
    if (!hasValidExt) return false;
    if (!_allowedMimeTypes.contains(mimeType)) return false;
    if (fileSizeBytes <= 0 || fileSizeBytes > maxUploadBytes) return false;
    return true;
  }

  static Future<bool> submitAssignment({
    required String studentId,
    required String fileName,
    required String assignmentId,
    int fileSizeBytes = 256000,
    String mimeType = 'application/pdf',
  }) async {
    final cleanAssignmentId = assignmentId.trim();
    if (cleanAssignmentId.isEmpty) return false;
    if (!isValidUploadFile(
      fileName,
      fileSizeBytes: fileSizeBytes,
      mimeType: mimeType,
    )) {
      return false;
    }
    if (!canCallRemoteApi) return false;
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/rpc/sp_submit_assignment',
      );
      final res = await http
          .post(
            uri,
            headers: DatabaseConfig.defaultHeaders,
            body: jsonEncode({
              'p_assignment_id': cleanAssignmentId,
              'p_student_id': studentId,
              'p_original_filename': fileName.trim(),
              'p_file_size_bytes': fileSizeBytes,
              'p_mime_type': mimeType,
            }),
          )
          .timeout(_timeout);
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // 8. ระบบคำร้องและแจ้งเรื่อง (Service Requests)
  // ---------------------------------------------------------------------------
  static Future<List<RequestItem>> fetchServiceRequests() async {
    if (canCallRemoteApi) {
      try {
        final uri = Uri.parse(
          '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableServiceRequests}?order=created_at.desc',
        );
        final res = await http
            .get(uri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          if (list.isNotEmpty) {
            return list.map((e) {
              final r = e as Map<String, dynamic>;
              final hex = r['chip_color_hex']?.toString() ?? '#FFC107';
              return RequestItem(
                id: r['request_code']?.toString() ?? '',
                title: r['title']?.toString() ?? '',
                description: r['description']?.toString() ?? '',
                category: r['category']?.toString() ?? 'document',
                studentId: r['student_id']?.toString() ?? '',
                status: r['status_student']?.toString() ?? 'รอดำเนินการ',
                statusTeacher: r['status_teacher']?.toString() ?? 'รออนุมัติ',
                chipColor: _parseHexColor(hex),
                progress:
                    double.tryParse(r['progress']?.toString() ?? '') ?? 0.0,
                resultPdfUrl: r['result_pdf_url']?.toString(),
              );
            }).toList();
          }
        }
      } catch (_) {}
    }
    return [];
  }

  static Future<RequestItem> createServiceRequest({
    required String studentId,
    required String category,
    required String title,
    required String description,
    String? teacherId,
  }) async {
    if (!canCallRemoteApi) {
      throw Exception('ยังไม่ได้ตั้งค่าการเชื่อมต่อฐานข้อมูล');
    }

    final code = '#RQ-${_generateUuid().substring(0, 8).toUpperCase()}';
    final uri = Uri.parse(
      '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableServiceRequests}',
    );
    final res = await http
        .post(
          uri,
          headers: DatabaseConfig.defaultHeaders,
          body: jsonEncode({
            'request_code': code,
            'student_id': studentId,
            'category': category,
            'title': title,
            'description': description,
            'status_student': 'รอดำเนินการ',
            'status_teacher': 'รออนุมัติ',
            'chip_color_hex': '#FFC107',
            'progress': 0.30,
            if (teacherId != null && teacherId.isNotEmpty)
              'assigned_teacher_id': teacherId,
          }),
        )
        .timeout(_timeout);

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('บันทึกคำร้องไม่สำเร็จ (${res.statusCode})');
    }

    return RequestItem(
      id: code,
      title: title,
      description: description,
      category: category,
      studentId: studentId,
      status: 'รอดำเนินการ',
      statusTeacher: 'รออนุมัติ',
      chipColor: Colors.amber,
      progress: 0.30,
    );
  }

  static Future<bool> updateServiceRequestStatus({
    required String requestCode,
    required bool approved,
  }) async {
    if (!canCallRemoteApi) return false;
    try {
      final encodedCode = Uri.encodeComponent(requestCode);
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableServiceRequests}?request_code=eq.$encodedCode',
      );
      final res = await http
          .patch(
            uri,
            headers: DatabaseConfig.defaultHeaders,
            body: jsonEncode({
              'status_student': approved
                  ? 'เสร็จแล้ว • โหลด PDF'
                  : 'ตีกลับให้แก้ไขเอกสาร',
              'status_teacher': approved ? 'เสร็จสิ้น' : 'ตีกลับ',
              'chip_color_hex': approved ? '#4CAF50' : '#F44336',
              'progress': approved ? 1.0 : 0.2,
            }),
          )
          .timeout(_timeout);
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // 9. ข่าวสารและการแจ้งเตือน (News Announcements & Notifications)
  // ---------------------------------------------------------------------------
  static Future<List<NewsItem>> fetchNewsAnnouncements() async {
    if (canCallRemoteApi) {
      try {
        final uri = Uri.parse(
          '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableNewsAnnouncements}?order=published_at.desc',
        );
        final res = await http
            .get(uri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          if (list.isNotEmpty) {
            return list.map((e) {
              final r = e as Map<String, dynamic>;
              return NewsItem(
                title: r['title']?.toString() ?? '',
                subtitle: r['subtitle']?.toString() ?? '',
                type: r['news_type']?.toString() ?? 'ประกาศ',
                detail: r['detail']?.toString() ?? '',
                buttonLabel: r['button_label']?.toString() ?? 'ดูรายละเอียด',
              );
            }).toList();
          }
        }
      } catch (_) {}
    }
    return [];
  }

  /// กำหนดการสอบจากตาราง academic_calendar_events (event_type = 'exam')
  static Future<List<ExamEvent>> fetchExamEvents() async {
    if (!canCallRemoteApi) return [];
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableCalendarEvents}'
        '?event_type=eq.exam&select=title,date_display,start_date,end_date,description&order=start_date.asc',
      );
      final res = await http
          .get(uri, headers: DatabaseConfig.defaultHeaders)
          .timeout(_timeout);
      if (res.statusCode != 200) return [];
      final List<dynamic> list = jsonDecode(res.body);
      return list.map((e) {
        final r = e as Map<String, dynamic>;
        return ExamEvent(
          title: r['title']?.toString() ?? '',
          dateDisplay: r['date_display']?.toString() ?? '',
          startDate: r['start_date']?.toString() ?? '',
          endDate: r['end_date']?.toString(),
          description: r['description']?.toString() ?? '',
        );
      }).toList();
    } catch (_) {}
    return [];
  }

  /// กล่องข้อความของนักศึกษาที่ล็อกอินอยู่ (ตาราง notifications)
  static Future<List<NotificationItem>> fetchNotifications(
    String studentId,
  ) async {
    if (canCallRemoteApi && studentId.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
          '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableNotifications}?student_id=eq.${Uri.encodeComponent(studentId)}&order=created_at.desc',
        );
        final res = await http
            .get(uri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          return list.map((e) {
            final r = e as Map<String, dynamic>;
            return NotificationItem(
              title: r['title']?.toString() ?? '',
              subtitle: r['subtitle']?.toString() ?? '',
              accentColor: _parseHexColor(
                r['accent_color_hex']?.toString() ?? '#652D91',
              ),
              isRead: r['is_read'] == true,
              createdAt: r['created_at']?.toString(),
            );
          }).toList();
        }
      } catch (_) {}
    }
    return [];
  }

  /// ทำเครื่องหมายข้อความทั้งหมดของนักศึกษาว่าอ่านแล้ว
  static Future<void> markNotificationsRead(String studentId) async {
    if (!canCallRemoteApi || studentId.trim().isEmpty) return;
    try {
      final uri = Uri.parse(
        '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableNotifications}?student_id=eq.${Uri.encodeComponent(studentId)}',
      );
      await http
          .patch(
            uri,
            headers: DatabaseConfig.defaultHeaders,
            body: jsonEncode({'is_read': true}),
          )
          .timeout(_timeout);
    } catch (_) {}
  }

  /// สรุปสถิติเช็กชื่อรายวิชาของนักศึกษา (แบ่งชุดไม่เกิน 50 รายการ + encode URL)
  static Future<List<AttendanceCourseSummary>> fetchAttendanceHistory(
    String studentId,
  ) async {
    if (!canCallRemoteApi || studentId.trim().isEmpty) return [];
    try {
      final base = DatabaseConfig.activeRestBaseUrl;
      final recordsUri = Uri.parse(
        '$base/${DatabaseConfig.tableAttendanceRecords}?student_id=eq.${Uri.encodeComponent(studentId)}&select=session_id,status',
      );
      final recordsRes = await http
          .get(recordsUri, headers: DatabaseConfig.defaultHeaders)
          .timeout(_timeout);
      if (recordsRes.statusCode != 200) return [];
      final List<dynamic> records = jsonDecode(recordsRes.body);
      if (records.isEmpty) return [];

      final sessionIds = <String>{};
      for (final e in records) {
        final sid = (e as Map<String, dynamic>)['session_id']?.toString();
        if (sid != null && sid.isNotEmpty) sessionIds.add(sid);
      }
      if (sessionIds.isEmpty) return [];

      final sessionToSubject = <String, String>{};
      final subjectCodes = <String>{};
      for (final chunk in chunkInFilterValues(sessionIds)) {
        final encodedIds = chunk.map(Uri.encodeComponent).join(',');
        final sessionsUri = Uri.parse(
          '$base/${DatabaseConfig.tableAttendanceSessions}?id=in.($encodedIds)&select=id,subject_code',
        );
        final sessionsRes = await http
            .get(sessionsUri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (sessionsRes.statusCode != 200) continue;
        for (final e in jsonDecode(sessionsRes.body) as List<dynamic>) {
          final m = e as Map<String, dynamic>;
          final sid = m['id']?.toString();
          final code = m['subject_code']?.toString();
          if (sid != null && code != null) {
            sessionToSubject[sid] = code;
            subjectCodes.add(code);
          }
        }
      }
      if (subjectCodes.isEmpty) return [];

      final subjectNames = <String, String>{};
      for (final chunk in chunkInFilterValues(subjectCodes)) {
        final encodedCodes = chunk.map(Uri.encodeComponent).join(',');
        final subjectsUri = Uri.parse(
          '$base/${DatabaseConfig.tableSubjects}?subject_code=in.($encodedCodes)&select=subject_code,name_th',
        );
        final subjectsRes = await http
            .get(subjectsUri, headers: DatabaseConfig.defaultHeaders)
            .timeout(_timeout);
        if (subjectsRes.statusCode != 200) continue;
        for (final e in jsonDecode(subjectsRes.body) as List<dynamic>) {
          final m = e as Map<String, dynamic>;
          final code = m['subject_code']?.toString();
          final name = m['name_th']?.toString();
          if (code != null && name != null) subjectNames[code] = name;
        }
      }

      // [present, late, absent] ต่อรหัสวิชา
      final counts = <String, List<int>>{};
      for (final e in records) {
        final m = e as Map<String, dynamic>;
        final code = sessionToSubject[m['session_id']?.toString()];
        if (code == null) continue;
        final row = counts.putIfAbsent(code, () => [0, 0, 0]);
        switch (m['status']?.toString()) {
          case 'present':
            row[0]++;
            break;
          case 'late':
            row[1]++;
            break;
          case 'absent':
            row[2]++;
            break;
        }
      }

      return counts.entries
          .map(
            (entry) => AttendanceCourseSummary(
              subjectCode: entry.key,
              subjectName: subjectNames[entry.key] ?? entry.key,
              present: entry.value[0],
              late: entry.value[1],
              absent: entry.value[2],
            ),
          )
          .toList();
    } catch (_) {}
    return [];
  }

  static Future<NewsItem> createNewsAnnouncement({
    required String title,
    required String type,
    required String detail,
    required String teacherId,
  }) async {
    if (!canCallRemoteApi) {
      throw Exception('ยังไม่ได้ตั้งค่าการเชื่อมต่อฐานข้อมูล');
    }

    final uri = Uri.parse(
      '${DatabaseConfig.activeRestBaseUrl}/${DatabaseConfig.tableNewsAnnouncements}',
    );
    final res = await http
        .post(
          uri,
          headers: DatabaseConfig.defaultHeaders,
          body: jsonEncode({
            'title': title,
            'subtitle': '$type • เพิ่งประกาศ',
            'news_type': type,
            'detail': detail,
            'button_label': 'ดูรายละเอียด',
            'author_teacher_id': teacherId,
          }),
        )
        .timeout(_timeout);

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('ประกาศข่าวสารไม่สำเร็จ (${res.statusCode})');
    }

    return NewsItem(
      title: title,
      subtitle: '$type • เพิ่งประกาศ',
      type: type,
      detail: detail,
      buttonLabel: 'ดูรายละเอียด',
    );
  }

  static Color _parseHexColor(String hex) {
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    }
    return Colors.amber;
  }

  // ---------------------------------------------------------------------------
  // Fallback data เมื่อไม่มีข้อมูลในฐานข้อมูล (ค่าว่าง/เป็นกลางเท่านั้น — ไม่มี PII ปลอม)
  // ---------------------------------------------------------------------------
  static StudentDeepProfile _defaultDeepProfile(String studentId) {
    return StudentDeepProfile(
      studentId: studentId.trim().isEmpty ? '-' : studentId,
      fullNameTh: '-',
      fullNameEn: '-',
      universityEmail: '-',
      citizenId: 'x-xxxx-xxxxx-xx-x',
      birthDate: '-',
      bloodGroup: '-',
      facultyNameTh: '-',
      campus: '-',
      departmentNameTh: '-',
      degreeNameTh: '-',
      yearLevel: 0,
      gpax: 0.0,
      currentTermGpa: 0.0,
      creditsProgressLabel: '0/0',
      advisorName: '-',
      phone: '-',
      lineId: '-',
      currentAddress: '-',
      permanentAddress: '-',
      emergencyContactName: '-',
      emergencyContactRelation: '-',
      emergencyContactPhone: '-',
    );
  }

  static List<FinancialReceiptRecord> _defaultFinancialRecords(
    String studentId,
  ) {
    return [];
  }
}
