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

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: _buildHeader(context, 'ศูนย์ช่วยเหลือ', scheme: scheme),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ให้เราช่วยคุณ',
                    style: _thai(context, 22, FontWeight.w600, lineHeight: 35),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ทางลัดและคำแนะนำสำหรับการใช้งาน',
                    style: _thai(context, 13, FontWeight.w400,
                        color: scheme.onSurfaceVariant, lineHeight: 21),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _HelpShortcutCard(
                title: 'จัดการรหัสผ่าน',
                subtitle: 'ไปที่หน้าสำหรับเปลี่ยนรหัสผ่าน',
                onTap: () => Navigator.pushNamed(context, '/change-password'),
                scheme: scheme,
              ),
              const SizedBox(height: 10),
              _HelpShortcutCard(
                title: 'ดูบัตรนักศึกษา',
                subtitle: 'ตรวจสอบข้อมูลบัญชีและบัตรนักศึกษา',
                onTap: () => Navigator.pushNamed(context, '/profile'),
                scheme: scheme,
              ),
              const SizedBox(height: 10),
              _HelpShortcutCard(
                title: 'ดูข้อความแจ้งเตือน',
                subtitle: 'เปิดรายการข้อความแจ้งเตือนทั้งหมด',
                onTap: () => Navigator.pushNamed(context, '/notif'),
                scheme: scheme,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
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
                      'คำถามที่พบบ่อย',
                      style: _thai(context, 16, FontWeight.w600, lineHeight: 26),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'ปิดการแจ้งเตือนได้ที่ไหน?',
                      style: _thai(context, 14, FontWeight.w500, lineHeight: 22),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'กลับไปหน้าตั้งค่า แล้วแตะสวิตช์ด้านข้าง “การแจ้งเตือน” เพื่อเปิดหรือปิด',
                      style: _thai(context, 13, FontWeight.w400,
                          color: scheme.onSurfaceVariant, lineHeight: 21),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'ข้อมูลไม่ถูกต้อง ควรทำอย่างไร?',
                      style: _thai(context, 14, FontWeight.w500, lineHeight: 22),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'ติดต่อหน่วยงานที่ดูแลข้อมูลนักศึกษาผ่านช่องทางทางการของมหาวิทยาลัย',
                      style: _thai(context, 13, FontWeight.w400,
                          color: scheme.onSurfaceVariant, lineHeight: 21),
                    ),
                  ],
                ),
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

class _HelpShortcutCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final ColorScheme scheme;

  const _HelpShortcutCard({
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
