import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/app_database_provider.dart';
import '../widgets/app_palette.dart';

const Color _kPrimary = Color(0xFF4A148C);
const Color _kOnPrimaryMuted = Color(0xFFE5D6F8);

TextStyle _thai(double size, FontWeight weight, Color color) =>
    GoogleFonts.notoSansThai(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.45,
    );

TextStyle _inter(
  double size,
  FontWeight weight,
  Color color, {
  double? letterSpacing,
}) =>
    GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.45,
      letterSpacing: letterSpacing,
    );

/// ข้อมูลที่ใช้แสดงบนบัตรนักศึกษา — ดึงจาก session + deep profile เท่านั้น
class StudentCardInfo {
  final String displayName;
  final String studentId;
  final String faculty;
  final String major;

  const StudentCardInfo({
    required this.displayName,
    required this.studentId,
    this.faculty = '-',
    this.major = '-',
  });
}

StudentCardInfo buildStudentCardInfo(AppDatabaseProvider db) {
  final user = db.currentUser;
  final profile = db.studentProfile;

  return StudentCardInfo(
    displayName: user?.displayName ?? profile?.fullNameTh ?? '-',
    studentId: user?.studentId ?? profile?.studentId ?? '-',
    faculty: profile?.facultyNameTh ?? '-',
    major: profile?.departmentNameTh ?? profile?.degreeNameTh ?? '-',
  );
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _highBrightness = true;

  @override
  Widget build(BuildContext context) {
    final db = context.watch<AppDatabaseProvider>();
    final info = buildStudentCardInfo(db);

    return Scaffold(
      backgroundColor: context.appBg,
      appBar: _buildHeader(context, 'บัตรนักศึกษา'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              _StudentIdCard(info: info),
              const SizedBox(height: 20),
              _CampusAccessCard(studentId: info.studentId),
              const SizedBox(height: 16),
              _BrightnessControlCard(
                value: _highBrightness,
                onChanged: (v) => setState(() => _highBrightness = v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

PreferredSizeWidget _buildHeader(BuildContext context, String title) {
  return AppBar(
    backgroundColor: context.cardBg,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    toolbarHeight: 50,
    centerTitle: true,
    systemOverlayStyle: context.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark,
    leadingWidth: 64,
    leading: Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: SizedBox(
              width: 28,
              height: 28,
              child: CustomPaint(
                painter: _BackChevronPainter(color: context.brand),
              ),
            ),
          ),
        ),
      ),
    ),
    title: Text(title, style: _thai(21, FontWeight.w600, context.ink)),
  );
}

class _BackChevronPainter extends CustomPainter {
  final Color color;

  const _BackChevronPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28, size.height / 28);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(17, 6)
      ..lineTo(9, 14)
      ..lineTo(17, 22);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BackChevronPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _StudentIdCard extends StatelessWidget {
  final StudentCardInfo info;

  const _StudentIdCard({required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _kPrimary.withValues(alpha: 0.09),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 98,
                color: _kPrimary,
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RMUTP',
                          style: _inter(29, FontWeight.w700, Colors.white),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'มหาวิทยาลัยเทคโนโลยีราชมงคลพระนคร',
                          style: _thai(10, FontWeight.w400, _kOnPrimaryMuted),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'STUDENT ID',
                        style: _inter(
                          10,
                          FontWeight.w600,
                          _kOnPrimaryMuted,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: 27,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: context.softSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: context.brand,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'ใช้งานได้',
                                style: _thai(11, FontWeight.w500, context.brand),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      info.displayName,
                      style: _inter(22, FontWeight.w600, context.ink),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      info.studentId,
                      style: _inter(15, FontWeight.w500, context.brand),
                    ),
                    const SizedBox(height: 15),
                    Divider(height: 1, thickness: 1, color: context.line),
                    const SizedBox(height: 15),
                    Text(
                      'FACULTY',
                      style: _inter(
                        9,
                        FontWeight.w600,
                        context.muted,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      info.faculty,
                      style: _inter(14, FontWeight.w500, context.ink),
                    ),
                    const SizedBox(height: 11),
                    Text(
                      'MAJOR',
                      style: _inter(
                        9,
                        FontWeight.w600,
                        context.muted,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      info.major,
                      style: _inter(14, FontWeight.w500, context.ink),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: 24,
            top: 78,
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: context.softSurface,
                shape: BoxShape.circle,
                border: Border.all(color: context.cardBg, width: 5),
              ),
              child: const Center(
                child: Icon(
                  Icons.person_rounded,
                  size: 46,
                  color: Color(0xFFB5A4CB),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CampusAccessCard extends StatelessWidget {
  final String studentId;

  const _CampusAccessCard({required this.studentId});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(19, 14, 19, 18),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'สแกนเพื่อเข้าใช้งาน',
            style: _thai(16, FontWeight.w600, context.ink),
          ),
          const SizedBox(height: 4),
          Text(
            'อาคารเรียน · ห้องสมุด · บริการในมหาวิทยาลัย',
            style: _thai(10.5, FontWeight.w400, context.muted),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 60,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _BarcodePainter(color: context.ink),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      studentId,
                      style: _inter(12, FontWeight.w500, context.ink),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'BARCODE',
                      style: _inter(
                        9,
                        FontWeight.w500,
                        context.muted,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 91,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: context.line,
              ),
              Column(
                children: [
                  SizedBox(
                    width: 108,
                    height: 108,
                    child: CustomPaint(
                      painter: _QrCodePainter(color: context.ink),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'QR CODE',
                    style: _inter(
                      9,
                      FontWeight.w500,
                      context.muted,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BrightnessControlCard extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _BrightnessControlCard({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 17),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(
              Icons.wb_sunny_outlined,
              size: 22,
              color: context.brand,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'เพิ่มความสว่าง',
                    style: _thai(14, FontWeight.w500, context.ink),
                  ),
                  Text(
                    'ช่วยให้เครื่องอ่านสแกนได้ง่ายขึ้น',
                    style: _thai(10, FontWeight.w400, context.muted),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 28,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? _kPrimary : context.softSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  final Color color;

  const _BarcodePainter({required this.color});

  // Code 128-style bar/space widths (ลายที่ใช้แสดงผลเท่านั้น)
  static const List<int> _pattern = [
    2, 1, 1, 4, 1, 2, 1, 2, 2, 1, 3, 1, 1, 1, 2, 2,
    3, 1, 2, 1, 1, 3, 1, 2, 2, 2, 1, 1, 2, 1, 3, 1,
    1, 2, 1, 1, 3, 2, 2, 1, 1, 2, 2, 1, 1, 3, 1, 1,
    2, 2, 1, 2, 3, 1, 1, 1, 2, 1, 2, 2, 2, 1, 1, 3,
    1, 2, 1, 2, 2, 1, 3, 1, 1, 2, 2, 3, 1, 1, 1, 2,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final totalUnits = _pattern.fold<int>(0, (sum, w) => sum + w);
    final unitWidth = size.width / totalUnits;
    double x = 0;
    for (int i = 0; i < _pattern.length; i++) {
      final w = _pattern[i] * unitWidth;
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      }
      x += w;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _QrCodePainter extends CustomPainter {
  final Color color;

  const _QrCodePainter({required this.color});

  static const int _gridSize = 21;

  static const List<String> _matrix = [
    '111111101011001111111',
    '100000100100101000001',
    '101110101110001011101',
    '101110100010101011101',
    '101110101001001011101',
    '100000100110101000001',
    '111111101010101111111',
    '000000001101000000000',
    '101101110010110110101',
    '010010001101001001010',
    '110111101011101101101',
    '001000010100010010010',
    '101110111010111011011',
    '000000001011001001001',
    '111111100100101011100',
    '100000101110000100111',
    '101110100010111011010',
    '101110101101001000101',
    '101110100110101110011',
    '100000101001000011100',
    '111111101100111010111',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final cell = size.width / _gridSize;
    for (int r = 0; r < _gridSize; r++) {
      final row = _matrix[r];
      for (int c = 0; c < _gridSize; c++) {
        if (row[c] == '1') {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell + 0.25, cell + 0.25),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrCodePainter oldDelegate) =>
      oldDelegate.color != color;
}
