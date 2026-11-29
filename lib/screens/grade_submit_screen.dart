import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/grade.dart';
import '../providers/app_database_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/app_palette.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/grade_card.dart';

class GradeSubmitScreen extends StatefulWidget {
  const GradeSubmitScreen({super.key});

  @override
  State<GradeSubmitScreen> createState() => _GradeSubmitScreenState();
}

class _GradeSubmitScreenState extends State<GradeSubmitScreen> {
  List<StudentRow> get _rows {
    final db = context.read<AppDatabaseProvider>();
    return db.teacherGradeRows;
  }

  int get _totalCount => _rows.length;

  int get _submittedCount =>
      context.read<AppDatabaseProvider>().submittedGradeCount;

  void _submitGrades() {
    final scheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: const Text('ยืนยันส่งเกรด'),
        content: const Text('ยืนยันส่งเกรด ENGCE302 Sec.1 เข้าระบบทะเบียน?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('ยกเลิก', style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
          PrimaryButton(
            text: 'ยืนยัน',
            onPressed: () {
              setState(() {
                for (var row in _rows) {
                  row.status = 'ส่งแล้ว';
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('ส่งเกรดเข้าระบบเรียบร้อย ✅')),
              );
            },
            backgroundColor: kGold,
            foregroundColor: scheme.onSurface,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('👩‍🏫 ตรวจ + ส่งเกรดเข้าระบบ'),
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
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: 'ENGCE302 Sec.1 (40 คน)',
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      filled: true,
                      fillColor: Theme.of(context).cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.5)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.5)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: scheme.primary, width: 2),
                      ),
                    ),
                    items: ['ENGCE302 Sec.1 (40 คน)', 'ENGCE305 Sec.2 (38 คน)']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v, style: TextStyle(color: scheme.onSurface))))
                        .toList(),
                    onChanged: (_) {},
                    dropdownColor: Theme.of(context).cardColor,
                    style: TextStyle(color: scheme.onSurface),
                  ),
                ),
                const SizedBox(width: 8),
                GhostButton(
                  text: 'CSV',
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Export CSV แล้ว 📥')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'เทอม 1/2569 • ตัดเกรด: A≥80 B+≥75 B≥70 C+≥65 C≥60 D+≥55 D≥50',
              style: AppText.kanit(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.all(14),
              color: Theme.of(context).cardColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ส่งแล้ว $_submittedCount/$_totalCount',
                        style: AppText.kanit(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: scheme.onSurface),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: _totalCount == 0 ? 0 : _submittedCount / _totalCount,
                    backgroundColor: scheme.surfaceContainerHighest
                        .withValues(alpha: isDark ? 0.3 : 0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (final row in _rows)
              TeacherGradeRow(
                row: row,
                onMidtermChanged: (v) {
                  setState(() => row.midterm = v);
                },
                onFinalChanged: (v) {
                  setState(() => row.finalExam = v);
                },
                onCourseworkChanged: (v) {
                  setState(() => row.coursework = v);
                },
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: GhostButton(
                    text: 'บันทึกร่าง',
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('บันทึกร่างแล้ว 💾')),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PrimaryButton(
                    text: 'ส่งเข้าระบบทะเบียน',
                    onPressed: _submitGrades,
                    backgroundColor: kGold,
                    foregroundColor: scheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'เฉพาะอาจารย์ • ส่งแล้วล็อกการแก้ไข ต้องติดต่อทะเบียนเพื่อปลดล็อก',
              style: AppText.kanit(fontSize: 10, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentRoute: '/courses',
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

class GhostButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const GhostButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: scheme.primary),
        foregroundColor: scheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(vertical: 10),
      ),
      child: Text(text),
    );
  }
}
