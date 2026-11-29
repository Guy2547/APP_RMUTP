import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rmutp_campus_app/providers/theme_provider.dart';
import 'package:rmutp_campus_app/screens/appearance_screen.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  });

  testWidgets('แสดงตัวเลือก 3 โหมดและเลือกมืดแล้วธีมเปลี่ยนเป็น dark', (
    WidgetTester tester,
  ) async {
    final themeProvider = ThemeProvider()..loadTheme();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => themeProvider),
        ],
        child: const MaterialApp(home: AppearanceScreen()),
      ),
    );

    // พบตัวเลือกทั้ง 3
    expect(find.text('ตามระบบ'), findsOneWidget);
    expect(find.text('สว่าง'), findsOneWidget);
    expect(find.text('มืด'), findsOneWidget);

    // กดเลือก "มืด"
    await tester.tap(find.text('มืด').last);
    await tester.pump();

    // provider ควรมี mode เป็น dark
    expect(themeProvider.mode, ThemeMode.dark);
  });

  testWidgets('เลือกสว่างแล้วธีมเปลี่ยนเป็น light', (WidgetTester tester) async {
    final themeProvider = ThemeProvider()..loadTheme();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => themeProvider),
        ],
        child: const MaterialApp(home: AppearanceScreen()),
      ),
    );

    await tester.tap(find.text('สว่าง').last);
    await tester.pump();

    expect(themeProvider.mode, ThemeMode.light);
  });

  testWidgets('เลือกตามระบบแล้วธีมเป็น system', (WidgetTester tester) async {
    final themeProvider = ThemeProvider()..loadTheme();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => themeProvider),
        ],
        child: const MaterialApp(home: AppearanceScreen()),
      ),
    );

    await tester.tap(find.text('ตามระบบ').last);
    await tester.pump();

    expect(themeProvider.mode, ThemeMode.system);
  });
}
