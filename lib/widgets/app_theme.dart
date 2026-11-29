import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_palette.dart';

const Color kDark = Color(0xFF420671);
const Color kMain = Color(0xFF4D287B);
const Color kMid = Color(0xFF652D91);
const Color kLight = Color(0xFF7632AB);
const Color kGold = Color(0xFFF6DC04);
const Color kCream = Color(0xFFF7E7BB);
const Color kBg = Color(0xFFF5F3FA);
const Color kBorderLight = Color(0xFFCBB9E6);

// ---------- สีสำหรับธีมมืด (ดำสนิทแบบ Facebook Marketplace) ----------
const Color kDarkBg = Color(0xFF000000);      // พื้นจอธีมมืด — ดำสนิท
const Color kDarkSurface = Color(0xFF121212); // พื้นผิว (card, sheet) ธีมมืด — ดำเทาเข้ม
const Color kDarkInk = Color(0xFFFFFFFF);     // ข้อความหลักบนพื้นมืด — ขาวสนิท
const Color kDarkMuted = Color(0xFFB0B0B0);   // ข้อความรองบนพื้นมืด — เทาอ่อน
const Color kDarkBorder = Color(0xFF333333);  // เส้นขอบธีมมืด — ดำเทา

class AppColors {
  static const dark = kDark;
  static const main = kMain;
  static const mid = kMid;
  static const light = kLight;
  static const gold = kGold;
  static const cream = kCream;
  static const bg = kBg;
  static const borderLight = kBorderLight;
}

class AppText {
  static TextStyle kanit({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
  }) {
    return GoogleFonts.kanit(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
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
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? context.scheme.primary,
        foregroundColor: foregroundColor ?? context.onBrand,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
        textStyle: AppText.kanit(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      child: Text(text),
    );
  }
}

class GhostButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? borderColor;
  final Color? textColor;

  const GhostButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.borderColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = textColor ?? context.brand;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: borderColor ?? color),
        foregroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
        textStyle: AppText.kanit(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      child: Text(text),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Border? border;
  final EdgeInsetsGeometry padding;
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.border,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.cardBg,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: context.isDark
            ? null
            : [
              BoxShadow(
                color: kDark.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
            ],
      ),
      child: child,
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
    final bg = backgroundColor ?? context.cardBg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: backgroundColor == null ? Border.all(color: context.line) : null,
      ),
      child: Text(
        label,
        style: AppText.kanit(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? context.ink,
        ),
      ),
    );
  }
}

class BottomNavItem {
  final String route;
  final String label;
  final IconData icon;

  BottomNavItem({required this.route, required this.label, required this.icon});
}

/// รวบรวม ThemeData ทั้งสองโหมดสำหรับส่งให้ MaterialApp
class AppThemes {
  /// ธีมสว่าง (เริ่มต้นของแอป)
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: kDark,
        primary: kDark,
        secondary: kMain,
        surface: kBg,
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.kanitTextTheme(),
      scaffoldBackgroundColor: kBg,
      cardColor: Colors.white,
      dividerColor: kBorderLight,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 13),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: kBorderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kMid, width: 2),
        ),
        labelStyle: const TextStyle(color: kDark, fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }

  /// ธีมมืด
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: kDark,
        // ปล่อยให้ Material สร้างโทนสีม่วงที่สว่างพออ่านบนพื้นดำ
        surface: kDarkSurface,
        brightness: Brightness.dark,
      ),
      textTheme: GoogleFonts.kanitTextTheme().apply(
        bodyColor: kDarkInk,
        displayColor: kDarkInk,
      ),
      scaffoldBackgroundColor: kDarkBg,
      cardColor: kDarkSurface,
      dividerColor: kDarkBorder,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 13),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kDarkSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: kDarkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kMid, width: 2),
        ),
        labelStyle: TextStyle(color: kDarkInk, fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }
}

class AppToast extends StatelessWidget {
  final String message;
  final bool visible;

  const AppToast({
    super.key,
    required this.message,
    required this.visible,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Positioned(
      left: 0,
      right: 0,
      bottom: 110,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: context.isDark ? kDarkSurface : const Color(0xFF1C0530),
            borderRadius: BorderRadius.circular(24),
            border: context.isDark ? Border.all(color: context.line) : null,
          ),
          child: Text(
            message,
            style: AppText.kanit(fontSize: 13, color: context.ink),
          ),
        ),
      ),
    );
  }
}
