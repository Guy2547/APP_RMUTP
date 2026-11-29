import 'package:flutter/material.dart';
import '../widgets/app_theme.dart';
import '../widgets/app_palette.dart';
import '../models/grade.dart';

class GradeRow extends StatelessWidget {
  final String subject;
  final String grade;
  final Color gradeColor;

  const GradeRow({
    super.key,
    required this.subject,
    required this.grade,
    this.gradeColor = Colors.green,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(subject, style: AppText.kanit(fontSize: 13, color: context.ink)),
        Text(
          grade,
          style: AppText.kanit(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: gradeColor,
          ),
        ),
      ],
    );
  }
}

class TeacherGradeRow extends StatelessWidget {
  final StudentRow row;
  final ValueChanged<int> onMidtermChanged;
  final ValueChanged<int> onFinalChanged;
  final ValueChanged<int> onCourseworkChanged;

  const TeacherGradeRow({
    super.key,
    required this.row,
    required this.onMidtermChanged,
    required this.onFinalChanged,
    required this.onCourseworkChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${row.id} ${row.name}',
                style: AppText.kanit(fontSize: 14, fontWeight: FontWeight.w600, color: context.ink),
              ),
              Text(
                'รวม ${row.total}/100',
                style: AppText.kanit(fontSize: 12, color: context.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _inputField(context, 'กลางภาค/30', row.midterm, onMidtermChanged, 30),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _inputField(context, 'ปลายภาค/40', row.finalExam, onFinalChanged, 40),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _inputField(context, 'เก็บ/30', row.coursework, onCourseworkChanged, 30),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'เกรด ${row.gradeLetter}',
                style: AppText.kanit(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: row.isGreen ? Colors.green : row.isAmber ? Colors.amber : Colors.red,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: row.status == 'ส่งแล้ว'
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  row.status,
                  style: AppText.kanit(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: row.status == 'ส่งแล้ว' ? Colors.green : Colors.amber,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _inputField(
    BuildContext context,
    String label,
    int value,
    ValueChanged<int> onChanged,
    int max,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.kanit(fontSize: 10, color: context.muted),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 32,
          child: TextField(
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 2,
            decoration: InputDecoration(
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              fillColor: context.cardBg,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: context.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: context.brand, width: 2),
              ),
            ),
            cursorColor: context.brand,
            style: AppText.kanit(
                fontSize: 12, fontWeight: FontWeight.w600, color: context.ink),
            onChanged: (val) {
              final parsed = int.tryParse(val) ?? 0;
              onChanged(parsed.clamp(0, max));
            },
            controller: TextEditingController(text: value.toString()),
          ),
        ),
      ],
    );
  }
}
