import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rmutp_campus_app/providers/theme_provider.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  });

  group('ThemeProvider', () {
    test('ค่าเริ่มต้นเป็น ThemeMode.system', () async {
      final provider = ThemeProvider();
      await provider.loadTheme();
      expect(provider.mode, ThemeMode.system);
    });

    test('เปลี่ยนเป็น dark แล้วค่าต้องเป็น dark', () async {
      final provider = ThemeProvider();
      await provider.loadTheme();
      await provider.setTheme(ThemeMode.dark);
      expect(provider.mode, ThemeMode.dark);
    });

    test('เปลี่ยนเป็น light แล้วค่าต้องเป็น light', () async {
      final provider = ThemeProvider();
      await provider.loadTheme();
      await provider.setTheme(ThemeMode.light);
      expect(provider.mode, ThemeMode.light);
    });

    test('เปลี่ยนกลับเป็น system แล้วค่าต้องเป็น system', () async {
      final provider = ThemeProvider();
      await provider.loadTheme();
      await provider.setTheme(ThemeMode.dark);
      await provider.setTheme(ThemeMode.system);
      expect(provider.mode, ThemeMode.system);
    });

    test('บันทึกค่าลง SharedPreferences เมื่อ setTheme', () async {
      final provider = ThemeProvider();
      await provider.loadTheme();
      await provider.setTheme(ThemeMode.dark);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_theme_mode'), 'dark');
    });

    test('โหลดค่าที่บันทึกไว้จาก SharedPreferences', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_theme_mode', 'light');

      final provider = ThemeProvider();
      await provider.loadTheme();
      expect(provider.mode, ThemeMode.light);
    });

    test('แจ้ง listener เมื่อธีมเปลี่ยน', () async {
      final provider = ThemeProvider();
      await provider.loadTheme();
      bool notified = false;
      provider.addListener(() => notified = true);

      await provider.setTheme(ThemeMode.dark);
      expect(notified, isTrue);
    });

    test('ไม่แจ้ง listener ถ้าตั้งค่าเดิมซ้ำ', () async {
      final provider = ThemeProvider();
      await provider.loadTheme();
      bool notified = false;
      provider.addListener(() => notified = true);

      await provider.setTheme(ThemeMode.system);
      expect(notified, isFalse);
    });
  });
}
