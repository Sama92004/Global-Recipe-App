import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_strings.dart';
import 'login_screen.dart';
import 'home_screen.dart';

/// ==========================================================
/// SplashScreen
/// شاشة الترحيب الأولى اللي تظهر عند بدء تشغيل التطبيق
/// مهمتها: عرض الشعار + التحقق التلقائي من حالة تسجيل دخول
/// المستخدم عن طريق AuthProvider، ثم التنقل للشاشة المناسبة
/// ==========================================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // بنستنى شوية عشان نعرض الـ Splash (تجربة مستخدم أفضل من التنقل الفوري)
    await Future.delayed(AppConstants.splashDuration);

    if (!mounted) return;

    // نقرأ حالة المصادقة الحالية من AuthProvider (Provider State Management)
    final authProvider = context.read<AuthProvider>();

    // لو الـ Firebase لسه بيحدد الحالة (unknown)، بنستنى Stream يستقر
    await for (final _ in Stream.periodic(const Duration(milliseconds: 200))) {
      if (authProvider.status != AuthStatus.unknown || !mounted) break;
    }

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => authProvider.isLoggedIn
            ? const HomeScreen()
            : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ---------- الشعار (اللوجو) ----------
            Container(
              width: 110,
              height: 110,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.restaurant_menu_rounded,
                size: 56,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppStrings.get(context, 'app_name'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.get(context, 'app_tagline'),
              style: TextStyle(color: Colors.white.withOpacity(0.85)),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
