import 'package:firebase_auth/firebase_auth.dart';

/// ==========================================================
/// AuthService
/// طبقة الـ Services مسؤولة عن التواصل المباشر مع Firebase فقط
/// (من غير أي منطق UI جوّاها) - عشان لو غيرنا مزود المصادقة بكرة
/// (مثلاً Supabase أو Backend خاص) نغيّر هنا بس من غير ما نلمس الشاشات
/// ==========================================================
class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  /// Stream بيبعت المستخدم الحالي أول ما تتغير حالة تسجيل الدخول
  /// (نستخدمه في Splash Screen للتحقق التلقائي من حالة المستخدم)
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// المستخدم الحالي (لو مسجل دخول بالفعل)
  User? get currentUser => _firebaseAuth.currentUser;

  /// -------- تسجيل الدخول (Login) --------
  /// بترجع رسالة خطأ واضحة بالعربي لو حصل استثناء، أو null لو نجحت العملية
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null; // null يعني نجاح
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseError(e.code);
    } catch (e) {
      return 'حدث خطأ غير متوقع، حاول مرة أخرى';
    }
  }

  /// -------- إنشاء حساب جديد (Register) --------
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // نحدّث اسم المستخدم في بروفايل Firebase مباشرة بعد التسجيل
      await credential.user?.updateDisplayName(name.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseError(e.code);
    } catch (e) {
      return 'حدث خطأ غير متوقع، حاول مرة أخرى';
    }
  }

  /// -------- تسجيل الخروج (Logout) --------
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// تحويل أكواد أخطاء Firebase لرسائل مفهومة بالعربي للمستخدم
  /// (ده جزء من متطلبات "Validation & Error Handling" في المواصفات)
  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'لا يوجد حساب بهذا البريد الإلكتروني';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مستخدم بالفعل';
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'network-request-failed':
        return 'تحقق من اتصالك بالإنترنت';
      case 'invalid-credential':
        return 'بيانات الدخول غير صحيحة';
      case 'too-many-requests':
        return 'محاولات كثيرة جداً، حاول لاحقاً';
      default:
        return 'حدث خطأ: $code';
    }
  }
}
