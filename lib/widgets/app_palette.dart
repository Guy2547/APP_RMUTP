import 'package:flutter/material.dart';

/// สีที่อ่านมาจาก Theme ของ MaterialApp โดยตรง
/// ใช้แทน const color เดิม เพื่อให้ทุกหน้าเปลี่ยนตามโหมดสว่าง/มืด
extension AppPalette on BuildContext {
  ColorScheme get scheme => Theme.of(this).colorScheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// พื้นหลังหน้าจอ (ดำสนิทในโหมดมืด)
  Color get appBg => Theme.of(this).scaffoldBackgroundColor;

  /// พื้นผิวการ์ด / แผ่น / ช่องกรอก
  Color get cardBg => Theme.of(this).cardColor;

  /// ข้อความหลัก
  Color get ink => scheme.onSurface;

  /// ข้อความรอง
  Color get muted => scheme.onSurfaceVariant;

  /// เส้นขอบแบบจาง ๆ เหมาะกับทั้งสองโหมด
  Color get line => scheme.outline.withValues(alpha: isDark ? 0.35 : 0.25);

  /// พื้นผิวรอง (chip / tab / icon tile)
  Color get softSurface =>
      scheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.18 : 1.0);

  /// สีแบรนด์ (สว่างขึ้นในโหมดมืดเพื่อให้อ่านบนพื้นดำได้)
  Color get brand => scheme.primary;

  /// สีข้อความ/ไอคอนบนพื้นสีแบรนด์
  Color get onBrand => isDark ? const Color(0xFF1A0B26) : Colors.white;
}
