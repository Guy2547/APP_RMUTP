import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rmutp_campus_app/providers/app_database_provider.dart';
import 'package:rmutp_campus_app/providers/role_provider.dart';
import 'package:rmutp_campus_app/providers/theme_provider.dart';
import 'package:rmutp_campus_app/screens/about_screen.dart';
import 'package:rmutp_campus_app/screens/appearance_screen.dart';
import 'package:rmutp_campus_app/screens/attendance_screen.dart';
import 'package:rmutp_campus_app/screens/change_password_screen.dart';
import 'package:rmutp_campus_app/screens/course_detail_screen.dart';
import 'package:rmutp_campus_app/screens/courses_screen.dart';
import 'package:rmutp_campus_app/screens/exam_schedule_screen.dart';
import 'package:rmutp_campus_app/screens/forgot_password_screen.dart';
import 'package:rmutp_campus_app/screens/grade_submit_screen.dart';
import 'package:rmutp_campus_app/screens/grades_screen.dart';
import 'package:rmutp_campus_app/screens/help_screen.dart';
import 'package:rmutp_campus_app/screens/home_screen.dart';
import 'package:rmutp_campus_app/screens/language_screen.dart';
import 'package:rmutp_campus_app/screens/login_screen.dart';
import 'package:rmutp_campus_app/screens/news_detail_screen.dart';
import 'package:rmutp_campus_app/screens/news_screen.dart';
import 'package:rmutp_campus_app/screens/notif_screen.dart';
import 'package:rmutp_campus_app/screens/privacy_screen.dart';
import 'package:rmutp_campus_app/screens/profile_screen.dart';
import 'package:rmutp_campus_app/screens/requests_screen.dart';
import 'package:rmutp_campus_app/screens/settings_screen.dart';
import 'package:rmutp_campus_app/screens/timetable_screen.dart';
import 'package:rmutp_campus_app/screens/transcript_screen.dart';
import 'package:rmutp_campus_app/widgets/app_theme.dart';

Widget _pumpScreen(Widget screen, {ThemeMode mode = ThemeMode.dark}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => RoleProvider()),
      ChangeNotifierProvider(create: (_) => AppDatabaseProvider()),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ],
    child: MaterialApp(
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: mode,
      home: screen,
    ),
  );
}

bool _isDark(Color color) => color.computeLuminance() < 0.05;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final screens = <String, Widget>{
    'login': const LoginScreen(),
    'forgot-password': const ForgotPasswordScreen(),
    'home': const HomeScreen(),
    'timetable': const TimetableScreen(),
    'exam-schedule': const ExamScheduleScreen(),
    'grades': const GradesScreen(),
    'transcript': const TranscriptScreen(),
    'attendance': const AttendanceScreen(),
    'notif': const NotifScreen(),
    'help': const HelpScreen(),
    'privacy': const PrivacyScreen(),
    'about': const AboutScreen(),
    'settings': const SettingsScreen(),
    'change-password': const ChangePasswordScreen(),
    'language': const LanguageScreen(),
    'appearance': const AppearanceScreen(),
    'profile': const ProfileScreen(),
    'courses': const CoursesScreen(),
    'course-detail': const CourseDetailScreen(),
    'grade-submit': const GradeSubmitScreen(),
    'news': const NewsScreen(),
    'news-detail': const NewsDetailScreen(),
    'requests': const RequestsScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} — พื้นหลังและ AppBar เป็นสีมืดในโหมด dark', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_pumpScreen(entry.value));
      await tester.pump();

      final scaffoldFinder = find.byType(Scaffold).first;
      final scaffold = tester.widget<Scaffold>(scaffoldFinder);
      final scaffoldContext = tester.element(scaffoldFinder);
      final background =
          scaffold.backgroundColor ?? Theme.of(scaffoldContext).scaffoldBackgroundColor;

      expect(
        _isDark(background),
        isTrue,
        reason: '${entry.key} มีพื้นหลังสีสว่าง $background',
      );

      final appBarFinder = find.byType(AppBar);
      if (appBarFinder.evaluate().isNotEmpty) {
        final appBar = tester.widget<AppBar>(appBarFinder.first);
        if (appBar.backgroundColor != null) {
          expect(
            _isDark(appBar.backgroundColor!),
            isTrue,
            reason: '${entry.key} มี AppBar สีสว่าง ${appBar.backgroundColor}',
          );
        }
      }
    });
  }

  testWidgets('สลับโหมดมืดแล้ว Theme ของแอปเปลี่ยนจริง', (
    WidgetTester tester,
  ) async {
    final themeProvider = ThemeProvider()..loadTheme();

    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider(create: (_) => themeProvider)],
        child: Consumer<ThemeProvider>(
          builder: (context, provider, _) {
            return MaterialApp(
              theme: AppThemes.lightTheme,
              darkTheme: AppThemes.darkTheme,
              themeMode: provider.mode,
              home: Builder(
                builder: (innerContext) => Scaffold(
                  body: Text(
                    Theme.of(innerContext).brightness == Brightness.dark
                        ? 'DARK'
                        : 'LIGHT',
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LIGHT'), findsOneWidget);

    await themeProvider.setTheme(ThemeMode.dark);
    await tester.pumpAndSettle();

    expect(find.text('DARK'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
      const Color(0xFF000000),
    );
  });
}
