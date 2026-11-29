import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/app_database_provider.dart';
import '../widgets/app_palette.dart';

TextStyle _thai(double size, FontWeight weight, Color color) =>
    GoogleFonts.notoSansThai(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.45,
    );

TextStyle _inter(double size, FontWeight weight, Color color) =>
    GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.45,
    );

class _ClassSlot {
  final String timeRange;
  final int hours;
  final String code;
  final String title;
  final String location;
  final String instructor;

  const _ClassSlot({
    required this.timeRange,
    required this.hours,
    required this.code,
    required this.title,
    required this.location,
    required this.instructor,
  });
}

class _DaySchedule {
  final String shortEn;
  final String fullTh;
  final List<_ClassSlot> classes;

  const _DaySchedule({
    required this.shortEn,
    required this.fullTh,
    required this.classes,
  });

  int get totalHours => classes.fold<int>(0, (sum, c) => sum + c.hours);
}

const List<_DayMeta> _dayMetas = [
  _DayMeta('Mon', 'วันจันทร์', 'mon'),
  _DayMeta('Tue', 'วันอังคาร', 'tue'),
  _DayMeta('Wed', 'วันพุธ', 'wed'),
  _DayMeta('Thu', 'วันพฤหัสบดี', 'thu'),
  _DayMeta('Fri', 'วันศุกร์', 'fri'),
  _DayMeta('Sat', 'วันเสาร์', 'sat'),
];

class _DayMeta {
  final String shortEn;
  final String fullTh;
  final String key;

  const _DayMeta(this.shortEn, this.fullTh, this.key);
}

/// นับชั่วโมงจากรูปแบบเวลาในฐานข้อมูล เช่น '09:00–12:00'
int hoursFromTime(String time) {
  final parts = time.split(RegExp(r'[–—-]'));
  if (parts.length != 2) return 3;
  final start = int.tryParse(parts[0].trim().split(':').first);
  final end = int.tryParse(parts[1].trim().split(':').first);
  if (start == null || end == null || end <= start) return 3;
  return end - start;
}

/// สร้างตารางจากข้อมูลที่โหลดจาก v_student_timetable / v_teacher_timetable
List<_DaySchedule> _buildWeeklySchedule(AppDatabaseProvider db) {
  final isTeacher = db.currentUser?.isTeacher ?? false;
  return _dayMetas
      .map(
        (meta) => _DaySchedule(
          shortEn: meta.shortEn,
          fullTh: meta.fullTh,
          classes: db
              .getTimetableForDay(isTeacher, meta.key)
              .map(
                (subject) => _ClassSlot(
                  timeRange: subject.time,
                  hours: hoursFromTime(subject.time),
                  code: subject.code,
                  title: subject.name,
                  location: subject.room,
                  instructor: subject.teacher,
                ),
              )
              .toList(),
        ),
      )
      .toList();
}

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  int _selectedDayIndex = 0;

  @override
  Widget build(BuildContext context) {
    final db = context.watch<AppDatabaseProvider>();
    final schedule = _buildWeeklySchedule(db);
    final dayIndex = _selectedDayIndex.clamp(0, schedule.length - 1);
    final day = schedule[dayIndex];

    return Scaffold(
      backgroundColor: context.appBg,
      appBar: _buildHeader(context, 'ตารางเรียน'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'ภาคเรียนที่ 1/2569',
                    style: _thai(13, FontWeight.w500, context.muted),
                  ),
                  Text(
                    'RMUTP',
                    style: _inter(10, FontWeight.w600, context.brand),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (int i = 0; i < schedule.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _WeekdayPill(
                        label: schedule[i].shortEn,
                        selected: i == dayIndex,
                        onTap: () =>
                            setState(() => _selectedDayIndex = i),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    day.fullTh,
                    style: _thai(18, FontWeight.w600, context.ink),
                  ),
                  Text(
                    '${day.classes.length} วิชา · ${day.totalHours} ชั่วโมง',
                    style: _thai(11, FontWeight.w400, context.muted),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (day.classes.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 40,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.line, width: 1),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available_outlined,
                        size: 36,
                        color: context.muted,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'ไม่มีตารางเรียนในวันนี้',
                        style: _thai(14, FontWeight.w500, context.muted),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: [
                    for (int i = 0; i < day.classes.length; i++)
                      _TimelineClassRow(
                        slot: day.classes[i],
                        isFirst: i == 0,
                        isLast: i == day.classes.length - 1,
                      ),
                  ],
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

class _WeekdayPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _WeekdayPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 64,
        decoration: BoxDecoration(
          color: selected ? context.brand : context.cardBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: _inter(
                13,
                FontWeight.w600,
                selected ? context.onBrand : context.muted,
              ),
            ),
            if (selected) ...[
              const SizedBox(height: 6),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: context.onBrand,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimelineClassRow extends StatelessWidget {
  final _ClassSlot slot;
  final bool isFirst;
  final bool isLast;

  const _TimelineClassRow({
    required this.slot,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                if (!isFirst)
                  Container(width: 2, height: 20, color: context.line)
                else
                  const SizedBox(height: 20),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isFirst ? context.brand : context.appBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.brand,
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: context.line),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Container(
                padding: const EdgeInsets.fromLTRB(15, 13, 15, 15),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: context.line,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: context.softSurface,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            slot.timeRange,
                            style: _inter(11, FontWeight.w600, context.brand),
                          ),
                        ),
                        Text(
                          '${slot.hours} ชม.',
                          style: _thai(10, FontWeight.w400, context.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      slot.code,
                      style: _inter(10, FontWeight.w500, context.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      slot.title,
                      style: _thai(15, FontWeight.w600, context.ink),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.apartment_outlined,
                          size: 16,
                          color: context.muted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            slot.location,
                            style: _thai(12, FontWeight.w400, context.muted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 16,
                          color: context.muted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            slot.instructor,
                            style: _thai(12, FontWeight.w400, context.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
