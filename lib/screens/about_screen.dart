import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _kPrimary = Color(0xFF4A148C); // สีแบรนด์คงที่

TextStyle _thai(
  BuildContext context,
  double size,
  FontWeight weight, {
  Color? color,
  double? lineHeight,
}) {
  final scheme = Theme.of(context).colorScheme;
  return GoogleFonts.notoSansThai(
    fontSize: size,
    fontWeight: weight,
    color: color ?? scheme.onSurface,
    height: lineHeight != null ? lineHeight / size : 1.45,
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: _buildHeader(context, 'เกี่ยวกับแอป', scheme: scheme),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: isDark
                      ? Border.all(color: scheme.outline.withValues(alpha: 0.2))
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RMUTP',
                      style: _thai(context, 32, FontWeight.w600,
                          color: _kPrimary, lineHeight: 51),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Student Portal',
                      style: _thai(context, 20, FontWeight.w600, lineHeight: 32),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'บริการนักศึกษาในที่เดียว',
                      style: _thai(context, 14, FontWeight.w400,
                          color: scheme.onSurfaceVariant, lineHeight: 22),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'เวอร์ชัน 1.0.0',
                      style: _thai(context, 12, FontWeight.w400,
                          color: _kPrimary, lineHeight: 19),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: isDark
                      ? Border.all(color: scheme.outline.withValues(alpha: 0.2))
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'เพื่อชีวิตการเรียนที่สะดวกขึ้น',
                      style: _thai(context, 16, FontWeight.w600, lineHeight: 26),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'เข้าถึงบัตรนักศึกษา ผลการเรียน ตารางเรียน ตารางสอบ และข้อความแจ้งเตือนจากพอร์ทัลนักศึกษา',
                      style: _thai(context, 14, FontWeight.w400,
                          color: scheme.onSurfaceVariant, lineHeight: 22),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _ResourceCard(
                title: 'ความเป็นส่วนตัว',
                subtitle: 'อ่านแนวทางการดูแลข้อมูล',
                onTap: () => Navigator.pushNamed(context, '/privacy'),
                scheme: scheme,
              ),
              const SizedBox(height: 10),
              _ResourceCard(
                title: 'ศูนย์ช่วยเหลือ',
                subtitle: 'ดูคำแนะนำและคำถามที่พบบ่อย',
                onTap: () => Navigator.pushNamed(context, '/help'),
                scheme: scheme,
              ),
              const SizedBox(height: 20),
              Text(
                'RMUTP Student Portal',
                textAlign: TextAlign.center,
                style: _thai(context, 12, FontWeight.w400,
                    color: scheme.onSurfaceVariant, lineHeight: 19),
              ),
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
    backgroundColor: scheme.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    toolbarHeight: 50,
    centerTitle: true,
    systemOverlayStyle: Theme.of(context).brightness == Brightness.dark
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
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: SizedBox(
              width: 28,
              height: 28,
              child: CustomPaint(painter: _BackChevronPainter()),
            ),
          ),
        ),
      ),
    ),
    title: Text(title, style: _thai(context, 21, FontWeight.w600)),
  );
}

class _BackChevronPainter extends CustomPainter {
  const _BackChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28, size.height / 28);
    final paint = Paint()
      ..color = _kPrimary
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ResourceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final ColorScheme scheme;

  const _ResourceCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: _thai(context, 15, FontWeight.w500,
                    color: _kPrimary, lineHeight: 24),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: _thai(context, 12, FontWeight.w400,
                    color: scheme.onSurfaceVariant, lineHeight: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
