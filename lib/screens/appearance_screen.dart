import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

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

class _AppearanceOption {
  final String value;
  final String subtitle;
  final ThemeMode themeMode;

  const _AppearanceOption({
    required this.value,
    required this.subtitle,
    required this.themeMode,
  });
}

const List<_AppearanceOption> _appearanceOptions = [
  _AppearanceOption(
    value: 'ตามระบบ',
    subtitle: 'ใช้การตั้งค่าของอุปกรณ์',
    themeMode: ThemeMode.system,
  ),
  _AppearanceOption(
    value: 'สว่าง',
    subtitle: 'พื้นหลังสว่าง อ่านง่าย',
    themeMode: ThemeMode.light,
  ),
  _AppearanceOption(
    value: 'มืด',
    subtitle: 'พื้นหลังเข้ม ลดแสงรบกวน',
    themeMode: ThemeMode.dark,
  ),
];

class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});

  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  late ThemeMode _selected;

  @override
  void initState() {
    super.initState();
    _selected = context.read<ThemeProvider>().mode;
  }

  Future<void> _select(ThemeMode mode) async {
    await context.read<ThemeProvider>().setTheme(mode);
    if (!mounted) return;
    setState(() => _selected = mode);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: scheme.surface,
        appBar: _buildHeader(context, 'การแสดงผล', scheme: scheme),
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
                      'ปรับให้เหมาะกับคุณ',
                      style: _thai(context, 22, FontWeight.w600,
                          lineHeight: 35),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'เลือกโหมดการแสดงผลที่ต้องการ',
                      style: _thai(context, 13, FontWeight.w400,
                          color: scheme.onSurfaceVariant, lineHeight: 21),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: isDark
                        ? Border.all(color: scheme.outline.withValues(alpha: 0.2))
                        : null,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final option in _appearanceOptions)
                        _RadioOptionTile(
                          title: option.value,
                          subtitle: option.subtitle,
                          selected: _selected == option.themeMode,
                          onTap: () => _select(option.themeMode),
                          scheme: scheme,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest
                        .withValues(alpha: isDark ? 0.15 : 1.0),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'บันทึกตัวเลือกไว้ในเครื่อง\nธีมจะเปลี่ยนทั่วแอปทันที',
                    style: _thai(context, 12, FontWeight.w400,
                        color: scheme.primary, lineHeight: 19),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
}

class _BackChevronPainter extends CustomPainter {
  const _BackChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28, size.height / 28);
    final paint = Paint()
      ..color = const Color(0xFF4A148C)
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

class _RadioOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final ColorScheme scheme;

  const _RadioOptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 22, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: _thai(context, 16, FontWeight.w500, lineHeight: 26),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: _thai(context, 12, FontWeight.w400,
                          color: scheme.onSurfaceVariant, lineHeight: 19),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outline,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: selected
                    ? Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
