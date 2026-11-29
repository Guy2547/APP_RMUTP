import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/app_database_provider.dart';
import '../widgets/app_palette.dart';

const Color _kPrimary = Color(0xFF4A148C); // สีแบรนด์คงที่

TextStyle _thai(
  BuildContext context,
  double size,
  FontWeight weight, {
  Color? color,
}) {
  final scheme = Theme.of(context).colorScheme;
  return GoogleFonts.notoSansThai(
    fontSize: size,
    fontWeight: weight,
    color: color ?? scheme.onSurface,
    height: 1.4,
  );
}

TextStyle _inter(
  BuildContext context,
  double size,
  FontWeight weight, {
  Color? color,
}) {
  final scheme = Theme.of(context).colorScheme;
  return GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    color: color ?? scheme.onSurface,
    height: 1.4,
  );
}

class _CourseAttendance {
  final String title;
  final int present;
  final int late;
  final int absent;

  const _CourseAttendance({
    required this.title,
    required this.present,
    required this.late,
    required this.absent,
  });

  int get total => present + late + absent;
  int get attended => present + late;
  int get percent => total == 0 ? 0 : ((attended / total) * 100).round();
}

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  bool _checkedIn = false;

  Future<void> _handleScanCheckIn() async {
    final db = context.read<AppDatabaseProvider>();
    final time = await db.checkInCurrentStudent();
    if (!mounted) return;
    setState(() => _checkedIn = time.isNotEmpty);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          time.isEmpty
              ? (db.lastError ?? 'เช็คชื่อไม่สำเร็จ')
              : 'เช็คชื่อเข้าเรียนเวลา $time น. เรียบร้อยแล้ว',
          style: _thai(context, 13, FontWeight.w400, color: Colors.white),
        ),
        backgroundColor: _kPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<AppDatabaseProvider>();
    final scheme = Theme.of(context).colorScheme;
    final history = db.attendanceHistory
        .map(
          (item) => _CourseAttendance(
            title: item.subjectName,
            present: item.present,
            late: item.late,
            absent: item.absent,
          ),
        )
        .toList();

    return Scaffold(
      backgroundColor: context.appBg,
      appBar: _buildHeader(context, 'เช็คชื่อ', scheme: scheme),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CheckInHeroCard(
                checkedIn: _checkedIn,
                onScanTap: _handleScanCheckIn,
                scheme: scheme,
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'ประวัติการเข้าเรียน',
                    style: _thai(context, 17, FontWeight.w600),
                  ),
                  Text(
                    'ภาคเรียน 1/2569',
                    style: _thai(context, 10, FontWeight.w400,
                        color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (history.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'ยังไม่มีประวัติการเช็กชื่อในฐานข้อมูล',
                    style: _thai(context, 13, FontWeight.w400,
                        color: scheme.onSurfaceVariant),
                  ),
                )
              else
                for (int i = 0; i < history.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _AttendanceHistoryCard(record: history[i], scheme: scheme),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

PreferredSizeWidget _buildHeader(
  BuildContext context,
  String title, {
  required ColorScheme scheme,
}) {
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
    title: Text(title, style: _thai(context, 21, FontWeight.w600)),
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

class _CheckInHeroCard extends StatelessWidget {
  final bool checkedIn;
  final VoidCallback onScanTap;
  final ColorScheme scheme;

  const _CheckInHeroCard({
    required this.checkedIn,
    required this.onScanTap,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: _kPrimary,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _kPrimary.withValues(alpha: isDark ? 0.25 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'เช็คชื่อเข้าเรียนตอนนี้',
                style: _thai(context, 18, FontWeight.w600, color: Colors.white),
              ),
              Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  color: _kPrimary.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  checkedIn ? 'เช็คชื่อแล้ว' : 'เปิดเช็คชื่อ',
                  style: _thai(context, 10, FontWeight.w500,
                      color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '09:00 – 12:00',
            style: _inter(context, 12, FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 9),
          Text(
            'การเขียนโปรแกรมเชิงวัตถุ',
            style: _thai(context, 17, FontWeight.w600, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            '040203201 · อาคาร 6 ห้อง 604',
            style: _thai(context, 11, FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Icon(
                Icons.where_to_vote_outlined,
                size: 17,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'GPS ยืนยันแล้ว · อยู่ในพื้นที่ห้องเรียน',
                  style: _thai(context, 11, FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.85)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: onScanTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.cardBg,
                foregroundColor: context.brand,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    checkedIn
                        ? Icons.check_circle_outline_rounded
                        : Icons.qr_code_scanner_rounded,
                    size: 22,
                    color: context.brand,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    checkedIn
                        ? 'เช็คชื่อเข้าเรียนเรียบร้อยแล้ว'
                        : 'สแกน QR Code เพื่อเช็คชื่อ',
                    style: _thai(context, 14, FontWeight.w600,
                        color: context.brand),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceHistoryCard extends StatelessWidget {
  final _CourseAttendance record;
  final ColorScheme scheme;

  const _AttendanceHistoryCard({
    required this.record,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 11, 15, 13),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            record.title,
            style: _thai(context, 14, FontWeight.w600),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'รวมมาเรียนและสาย ${record.attended}/${record.total} ครั้ง',
                style: _thai(context, 10, FontWeight.w400,
                    color: context.muted),
              ),
              Text(
                '${record.percent}%',
                style: _inter(context, 12, FontWeight.w600,
                    color: _kPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: context.softSurface,
              borderRadius: BorderRadius.circular(3),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                if (record.present > 0)
                  Expanded(
                    flex: record.present,
                    child: Container(color: _kPrimary),
                  ),
                if (record.late > 0)
                  Expanded(
                    flex: record.late,
                    child: Container(color: scheme.secondary),
                  ),
                if (record.absent > 0)
                  Expanded(
                    flex: record.absent,
                    child: const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _StatPill(
                  label: 'มาเรียน ${record.present}',
                  bgColor: _kPrimary.withValues(alpha: isDark ? 0.15 : 0.95),
                  textColor: isDark
                      ? Colors.white
                      : _kPrimary,
                  scheme: scheme,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatPill(
                  label: 'สาย ${record.late}',
                  bgColor: scheme.secondary.withValues(alpha: isDark ? 0.15 : 0.95),
                  textColor: isDark
                      ? Colors.white
                      : scheme.onSecondary,
                  scheme: scheme,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatPill(
                  label: 'ขาดเรียน ${record.absent}',
                  bgColor: scheme.error.withValues(alpha: isDark ? 0.15 : 0.95),
                  textColor: isDark
                      ? Colors.white
                      : scheme.onError,
                  scheme: scheme,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final ColorScheme scheme;

  const _StatPill({
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: _thai(context, 10, FontWeight.w500, color: textColor),
      ),
    );
  }
}
