import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/app_palette.dart';

const Color _kPrimary = Color(0xFF4A148C); // สีแบรนด์คงที่

TextStyle _thai(
  BuildContext context,
  double size,
  FontWeight weight, {
  Color? color,
  double? height,
}) {
  final scheme = Theme.of(context).colorScheme;
  return GoogleFonts.notoSansThai(
    fontSize: size,
    fontWeight: weight,
    color: color ?? scheme.onSurface,
    height: height,
  );
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ส่งลิงก์รีเซ็ตรหัสผ่านแล้ว',
            style: _thai(context, 14, FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurface)),
      ),
    );
    Navigator.pop(context);
  }

  void _back() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 50,
        centerTitle: true,
        systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        leadingWidth: 64,
        leading: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: InkWell(
              onTap: _back,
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
        title: Text('กู้คืนรหัสผ่าน',
            style: _thai(context, 21, FontWeight.w600)),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    _buildIntro(context, scheme, isDark),
                    const SizedBox(height: 30),
                    _buildForm(context, scheme, isDark),
                    const SizedBox(height: 34),
                    _buildGuidance(context, scheme, isDark),
                    const Spacer(),
                    const SizedBox(height: 32),
                    _buildReturnToLogin(context, scheme),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntro(BuildContext context, ColorScheme scheme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest
                    .withValues(alpha: isDark ? 0.2 : 1.0),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.lock_outline_rounded,
                  color: _kPrimary, size: 34),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RMUTP',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                    height: 1.5,
                  ),
                ),
                Text(
                  'STUDENT PORTAL',
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text('ลืมรหัสผ่าน?',
            style: _thai(context, 27, FontWeight.w600, height: 1.5)),
        const SizedBox(height: 6),
        Text(
          'กรอกอีเมลที่ลงทะเบียนไว้กับมหาวิทยาลัย\nเพื่อรับลิงก์สำหรับตั้งรหัสผ่านใหม่',
          style: _thai(context, 13, FontWeight.w400,
              color: scheme.onSurfaceVariant, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context, ColorScheme scheme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('อีเมลที่ลงทะเบียน',
              style: _thai(context, 14, FontWeight.w400, height: 1.4)),
          const SizedBox(height: 8),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _reset(),
            cursorColor: scheme.primary,
            style: _thai(context, 14, FontWeight.w400),
            decoration: InputDecoration(
              hintText: 'กรอกอีเมลของคุณ',
              hintStyle: _thai(context, 14, FontWeight.w400,
                  color: scheme.onSurfaceVariant),
              filled: true,
              fillColor: scheme.surfaceContainerHighest
                  .withValues(alpha: isDark ? 0.15 : 0.5),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: _fieldBorder(scheme.outline.withValues(alpha: 0.5)),
              enabledBorder: _fieldBorder(scheme.outline.withValues(alpha: 0.5)),
              focusedBorder: _fieldBorder(scheme.primary, width: 1.5),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: _back,
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onSurfaceVariant,
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('ยกเลิก',
                    style: _thai(context, 14, FontWeight.w500,
                        color: scheme.onSurfaceVariant)),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: _reset,
                style: ElevatedButton.styleFrom(
                  backgroundColor: scheme.primary,
                  foregroundColor: context.onBrand,
                  elevation: 0,
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text('ส่งลิงก์รีเซ็ตรหัสผ่าน',
                    style: _thai(context, 14, FontWeight.w600,
                        color: context.onBrand)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _fieldBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: width),
      );

  Widget _buildGuidance(BuildContext context, ColorScheme scheme, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest
            .withValues(alpha: isDark ? 0.2 : 1.0),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(Icons.info_outline_rounded,
                color: scheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ไม่พบอีเมลรีเซ็ตรหัสผ่าน?',
                  style: _thai(context, 13, FontWeight.w600,
                      color: scheme.primary, height: 1.5),
                ),
                const SizedBox(height: 8),
                Text(
                  'ตรวจสอบโฟลเดอร์สแปมหรืออีเมลขยะ\nหากเข้าใช้อีเมลไม่ได้ กรุณาติดต่อศูนย์ IT',
                  style: _thai(context, 11, FontWeight.w400,
                      color: scheme.onSurfaceVariant, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnToLogin(BuildContext context, ColorScheme scheme) {
    return Column(
      children: [
        Text('จำรหัสผ่านได้แล้ว?',
            style: _thai(context, 12, FontWeight.w400,
                color: scheme.onSurfaceVariant, height: 1.5)),
        TextButton(
          onPressed: _back,
          style: TextButton.styleFrom(
            foregroundColor: scheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          ),
          child: Text('กลับไปเข้าสู่ระบบ',
              style: _thai(context, 14, FontWeight.w600,
                  color: scheme.primary, height: 1.5)),
        ),
      ],
    );
  }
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
