import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/timetable_screen.dart';
import 'screens/exam_schedule_screen.dart';
import 'screens/grades_screen.dart';
import 'screens/transcript_screen.dart';
import 'screens/attendance_screen.dart';
import 'screens/notif_screen.dart';
import 'screens/help_screen.dart';
import 'screens/privacy_screen.dart';
import 'screens/about_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/language_screen.dart';
import 'screens/appearance_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/courses_screen.dart';
import 'screens/course_detail_screen.dart';
import 'screens/grade_submit_screen.dart';
import 'screens/news_screen.dart';
import 'screens/news_detail_screen.dart';
import 'screens/requests_screen.dart';
import 'providers/role_provider.dart';
import 'providers/app_database_provider.dart';
import 'providers/theme_provider.dart';
import 'widgets/app_theme.dart';

final Set<String> _protectedRoutes = {
  '/home',
  '/timetable',
  '/exam-schedule',
  '/grades',
  '/transcript',
  '/attendance',
  '/notif',
  '/privacy',
  '/about',
  '/settings',
  '/change-password',
  '/language',
  '/appearance',
  '/profile',
  '/courses',
  '/course-detail',
  '/grade-submit',
  '/news',
  '/news-detail',
  '/requests',
};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RoleProvider()),
        ChangeNotifierProvider(create: (_) => AppDatabaseProvider()),
        ChangeNotifierProvider(create: (_) => themeProvider),
      ],
      child: const RMUTPApp(),
    ),
  );
}

class RMUTPApp extends StatelessWidget {
  const RMUTPApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'RMUTP Campus App',
      debugShowCheckedModeBanner: false,
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: themeProvider.mode,
      initialRoute: '/login',
      onGenerateRoute: (settings) {
        final db = context.read<AppDatabaseProvider>();
        final isLoggedIn = db.currentUser != null;

        // เส้นทางที่ต้องล็อกอินก่อน ถ้ายังไม่ได้ล็อกอินให้ส่งไปหน้า login
        if (_protectedRoutes.contains(settings.name) && !isLoggedIn) {
          return MaterialPageRoute(
            builder: (_) => const LoginScreen(),
            settings: settings,
          );
        }

        final builder = _routeBuilders[settings.name];
        if (builder == null) return null;
        return MaterialPageRoute(builder: builder, settings: settings);
      },
    );
  }

  static final Map<String, WidgetBuilder> _routeBuilders = {
    '/login': (context) => const LoginScreen(),
    '/forgot-password': (context) => const ForgotPasswordScreen(),
    '/home': (context) => const HomeScreen(),
    '/timetable': (context) => const TimetableScreen(),
    '/exam-schedule': (context) => const ExamScheduleScreen(),
    '/grades': (context) => const GradesScreen(),
    '/transcript': (context) => const TranscriptScreen(),
    '/attendance': (context) => const AttendanceScreen(),
    '/notif': (context) => const NotifScreen(),
    '/help': (context) => const HelpScreen(),
    '/privacy': (context) => const PrivacyScreen(),
    '/about': (context) => const AboutScreen(),
    '/settings': (context) => const SettingsScreen(),
    '/change-password': (context) => const ChangePasswordScreen(),
    '/language': (context) => const LanguageScreen(),
    '/appearance': (context) => const AppearanceScreen(),
    '/profile': (context) => const ProfileScreen(),
    '/courses': (context) => const CoursesScreen(),
    '/course-detail': (context) => const CourseDetailScreen(),
    '/grade-submit': (context) => const GradeSubmitScreen(),
    '/news': (context) => const NewsScreen(),
    '/news-detail': (context) => const NewsDetailScreen(),
    '/requests': (context) => const RequestsScreen(),
  };
}
