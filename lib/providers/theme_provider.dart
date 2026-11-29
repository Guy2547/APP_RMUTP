import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ผู้จัดการธีมแอป — รองรับ สว่าง / มืด / ตามระบบ
/// บันทึกตัวเลือกผู้ใช้ลง SharedPreferences เพื่อจำไว้ครั้งถัดไปที่เปิดแอป
class ThemeProvider extends ChangeNotifier {
  static const String _prefKey = 'app_theme_mode';

  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  /// อ่านค่าธีมที่เคยเลือกไว้จาก SharedPreferences (เรียกครั้งเดียวตอนแอปเปิด)
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString(_prefKey);
    _mode = _parse(saved);
    notifyListeners();
  }

  /// เปลี่ยนโหมดธีมและบันทึกลงทันที
  Future<void> setTheme(ThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, _serialize(mode));
    notifyListeners();
  }

  ThemeMode _parse(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  String _serialize(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
