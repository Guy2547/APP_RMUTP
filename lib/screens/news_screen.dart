import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/role_provider.dart';
import '../providers/app_database_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/app_palette.dart';
import '../widgets/custom_bottom_nav.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.watch<RoleProvider>().role;
    final db = context.watch<AppDatabaseProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTeacher = role == AppRole.teacher;

    return Scaffold(
      appBar: AppBar(
        title: const Text('📢 ข่าว / ทุน / ฝึกงาน'),
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ChipTag(
                  label: 'ทั้งหมด',
                  backgroundColor: scheme.primary,
                  textColor: context.onBrand,
                ),
                const SizedBox(width: 6),
                ChipTag(
                  label: 'ทุน',
                  backgroundColor: Theme.of(context).cardColor,
                  textColor: scheme.onSurface,
                ),
                const SizedBox(width: 6),
                ChipTag(
                  label: 'ฝึกงาน',
                  backgroundColor: Theme.of(context).cardColor,
                  textColor: scheme.onSurface,
                ),
                const SizedBox(width: 6),
                ChipTag(
                  label: 'กิจกรรม',
                  backgroundColor: Theme.of(context).cardColor,
                  textColor: scheme.onSurface,
                ),
                if (isTeacher) ...[
                  const SizedBox(width: 6),
                  ChipTag(
                    label: 'ประกาศของฉัน',
                    backgroundColor: Theme.of(context).cardColor,
                    textColor: scheme.onSurface,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            ...db.newsList.map((news) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  border: Border.all(
                      color: scheme.outline.withValues(alpha: 0.3)),
                  padding: const EdgeInsets.all(12),
                  child: InkWell(
                    onTap: () => Navigator.pushNamed(context, '/news-detail'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ChipTag(
                              label: news.type,
                              backgroundColor: news.type == 'ทุน'
                                  ? scheme.secondary.withValues(alpha: isDark ? 0.15 : 0.1)
                                  : Theme.of(context).cardColor,
                              textColor: news.type == 'ทุน'
                                  ? scheme.secondary
                                  : scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          news.title,
                          style: AppText.kanit(
                              fontSize: 14, fontWeight: FontWeight.w600,
                              color: scheme.onSurface),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          news.detail,
                          style: AppText.kanit(
                              fontSize: 11, color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 10),
                        PrimaryButton(
                          text: news.buttonLabel,
                          onPressed: () => Navigator.pushNamed(context, '/news-detail'),
                          backgroundColor: kGold,
                          foregroundColor: scheme.onSurface,
                        ),
                      ],
                    ),
                  ),
                  ),
                );
              }),
            if (isTeacher) ...[
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.all(14),
                color: Theme.of(context).cardColor,
                child: Row(
                  children: [
                    const Text('👩‍🏫 ', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ประกาศของฉัน: ส่งไปแล้ว 2 • ยอดอ่าน 312',
                        style: AppText.kanit(
                            fontSize: 12, color: scheme.onSurfaceVariant),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('เปิดฟอร์มลงประกาศ (demo)')),
                      ),
                      child: Text(
                        '+ ลงประกาศในวิชา',
                        style: AppText.kanit(fontSize: 11, color: scheme.primary)
                            .copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentRoute: '/news',
        onTap: (route) => Navigator.pushNamed(context, route),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? scheme.primary,
        foregroundColor: foregroundColor ?? context.onBrand,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(vertical: 10),
      ),
      child: Text(text),
    );
  }
}

class ChipTag extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  const ChipTag({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: backgroundColor == null ? Border.all(color: context.line) : null,
      ),
      child: Text(
        label,
        style: AppText.kanit(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor ?? context.ink),
      ),
    );
  }
}
