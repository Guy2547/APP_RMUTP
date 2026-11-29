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

class _LanguageOption {
  final String value;
  final String subtitle;

  const _LanguageOption({required this.value, required this.subtitle});
}

const List<_LanguageOption> _languageOptions = [
  _LanguageOption(value: 'ไทย', subtitle: 'ภาษาไทย'),
  _LanguageOption(value: 'English', subtitle: 'ภาษาอังกฤษ'),
];

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selected = 'ไทย';
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is String &&
          _languageOptions.any((option) => option.value == arg)) {
        _selected = arg;
      }
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _selected);
        }
      },
      child: Scaffold(
        backgroundColor: scheme.surface,
        appBar: _buildHeader(context, 'ภาษา',
            onBack: () => Navigator.pop(context, _selected), scheme: scheme),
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
                      'เลือกภาษาที่ต้องการ',
                      style: _thai(context, 22, FontWeight.w600, lineHeight: 35),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'เลือกภาษาเพื่อบันทึกเป็นค่าที่ต้องการ',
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
                      for (final option in _languageOptions)
                        _RadioOptionTile(
                          title: option.value,
                          subtitle: option.subtitle,
                          selected: _selected == option.value,
                          onTap: () => setState(() => _selected = option.value),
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
                    'ต้นแบบนี้บันทึกตัวเลือกภาษา\nเนื้อหาหน้าจอยังคงแสดงเป็นภาษาไทย',
                    style: _thai(context, 12, FontWeight.w400,
                        color: _kPrimary, lineHeight: 19),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

PreferredSizeWidget _buildHeader(
  BuildContext context,
  String title, {
  required VoidCallback onBack,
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
          onTap: onBack,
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
