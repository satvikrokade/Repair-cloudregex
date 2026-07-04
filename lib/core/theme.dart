import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static bool get isDark => AppTheme.themeNotifier.value == ThemeMode.dark;

  // ── Content area backgrounds ──────────────────────────────────────────────
  static Color get background          => isDark ? const Color(0xFF0F172A) : const Color(0xFFF8F8F8);
  static Color get cardBackground      => isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
  static Color get cardBackgroundHover => isDark ? const Color(0xFF1F2937) : const Color(0xFFF0F0F0);
  static Color get inputBackground     => isDark ? const Color(0xFF1E2836) : const Color(0xFFFFFFFF);

  // ── Sidebar – Cream in light mode, Dark in dark mode ─────────────────────
  static Color get sidebarBg            => isDark ? const Color(0xFF0F172A) : const Color(0xFFF3ECE3);
  static Color get sidebarTextPrimary   => isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1E1A15);
  static Color get sidebarTextSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B5E51);
  static Color get sidebarTextMuted     => isDark ? const Color(0xFF64748B) : const Color(0xFF9C8F80);
  static Color get sidebarBorderColor   => isDark ? const Color(0xFF1E293B) : const Color(0xFFE6DFD5);
  // Accent color for sidebar elements (e.g. selected text/icon)
  static Color get sidebarAccent        => isDark ? const Color(0xFF38BDF8) : const Color(0xFF1E1A15);

  // ── Content borders ───────────────────────────────────────────────────────
  static Color get border      => isDark ? const Color(0xFF1E293B) : const Color(0xFFDDDDDD);
  static Color get borderLight => isDark ? const Color(0xFF1F2937) : const Color(0xFFEEEEEE);

  // ── Brand / interactive ───────────────────────────────────────────────────
  // In light mode: charcoal-black for a true B&W feel
  static Color get primary      => isDark ? const Color(0xFF0EA5E9) : const Color(0xFF111111);
  static Color get primaryLight => isDark ? const Color(0xFF38BDF8) : const Color(0xFF111111);
  static Color get red          => const Color(0xFFEF4444);
  static Color get yellow       => const Color(0xFFF59E0B);
  static Color get cyan         => isDark ? const Color(0xFF0EA5E9) : const Color(0xFF555555);

  // Chart / status accent colors – greyscale in light mode
  static Color get blue         => isDark ? const Color(0xFF0EA5E9) : const Color(0xFF666666);
  static Color get green        => isDark ? const Color(0xFF10B981) : const Color(0xFF333333);
  static Color get orange       => isDark ? const Color(0xFF6B5B47) : const Color(0xFF999999); // Pending
  static Color get purple       => isDark ? const Color(0xFF0284C7) : const Color(0xFF1A1A1A); // Dispatched

  // Line-chart accent – green in dark, near-black in light
  static Color get chartAccent  => isDark ? const Color(0xFF10B981) : const Color(0xFF222222);

  // ── Content text ─────────────────────────────────────────────────────────
  static Color get textPrimary   => isDark ? const Color(0xFFF8FAFC) : const Color(0xFF111111);
  static Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF555555);
  static Color get textMuted     => isDark ? const Color(0xFF64748B) : const Color(0xFF888888);

  // ── Status badge backgrounds ──────────────────────────────────────────────
  static Color get pendingBg    => isDark ? const Color(0xFF1E1B18) : const Color(0xFFF5F5F5);
  static Color get workingBg    => isDark ? const Color(0xFF0C1E2F) : const Color(0xFFEEEEEE);
  static Color get completedBg  => isDark ? const Color(0xFF0B1F19) : const Color(0xFFE5E5E5);
  static Color get dispatchedBg => isDark ? const Color(0xFF0A1B2F) : const Color(0xFFF0F0F0);
}

class AppTheme {
  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

  static ThemeData get darkTheme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0F172A),
    primaryColor: const Color(0xFF0EA5E9),
    dividerColor: const Color(0xFF1E293B),
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFF8FAFC),
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFF8FAFC),
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        color: const Color(0xFFF8FAFC),
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
    ),
    cardTheme: CardTheme(
      color: const Color(0xFF111827),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF1E293B)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0EA5E9),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  );

  static ThemeData get lightTheme => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFFAF6F0),
    primaryColor: const Color(0xFF0EA5E9),
    dividerColor: const Color(0xFFE6DFD5),
    textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
      displayLarge: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF1E1A15),
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1E1A15),
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        color: const Color(0xFF1E1A15),
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 13,
        color: const Color(0xFF6B5E51),
      ),
    ),
    cardTheme: CardTheme(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE6DFD5)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0EA5E9),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  );
}
