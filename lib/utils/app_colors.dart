import 'package:flutter/material.dart';

/// ==========================================================
/// AppColors
/// ملف مركزي لكل الألوان المستخدمة في التطبيق
/// (بدل ما نكرر كود اللون في كل شاشة، بنستخدمه من هنا عشان
/// لو حبينا نغيّر الهوية البصرية للتطبيق نغيّرها من مكان واحد)
/// ==========================================================
class AppColors {
  AppColors._(); // منع إنشاء Instance من الكلاس دي (Static class فقط)

  static const Color primary = Color(0xFFFF6B35); // برتقالي دافئ يناسب تطبيق أكل
  static const Color primaryDark = Color(0xFFE85A2A);
  static const Color secondary = Color(0xFF2EC4B6);
  static const Color background = Color(0xFFF8F9FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1D1D1D);
  static const Color textSecondary = Color(0xFF757575);
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF43A047);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color shadow = Color(0x1A000000);
}
