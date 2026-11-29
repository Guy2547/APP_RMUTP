import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/role_provider.dart';
import '../providers/app_database_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/app_palette.dart';
import '../widgets/custom_bottom_nav.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final role = context.watch<RoleProvider>().role;
    final db = context.watch<AppDatabaseProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTeacher = role == AppRole.teacher;
    final items = isTeacher ? db.teacherTimetable : db.studentTimetable;
    final filtered = items.where((item) {
      return item.code.toLowerCase().contains(_query.toLowerCase()) ||
          item.name.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isTeacher ? '📚 รายวิชาที่สอน (2)' : '📚 รายวิชาของฉัน (6)'),
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'ค้นหาวิชา / รหัสวิชา...',
                prefixIcon: Icon(Icons.search, size: 20, color: scheme.onSurfaceVariant),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: scheme.primary, width: 2),
                ),
                hintStyle: AppText.kanit(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final item = filtered[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    color: Theme.of(context).cardColor,
                    border: Border(left: BorderSide(color: scheme.primary, width: 6)),
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/course-detail'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.displayName,
                                style: AppText.kanit(
                                    fontSize: 14, fontWeight: FontWeight.w600,
                                    color: scheme.onSurface),
                              ),
                              if (item.pendingAssignments > 0)
                                ChipTag(
                                  label: 'งานค้าง ${item.pendingAssignments}',
                                  backgroundColor: scheme.error.withValues(alpha: isDark ? 0.15 : 0.1),
                                  textColor: scheme.error,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.status,
                            style: AppText.kanit(fontSize: 11, color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: item.progress / 100,
                            backgroundColor: scheme.surfaceContainerHighest
                                .withValues(alpha: isDark ? 0.3 : 0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(
                                item.progress >= 70 ? kMid : kGold),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentRoute: '/courses',
        onTap: (route) => Navigator.pushNamed(context, route),
      ),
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
