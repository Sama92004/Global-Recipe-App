import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/profile_service.dart';

/// ==========================================================
/// ProfileProvider
/// بيدير حالة شاشة البروفايل: الصورة المحلية، الاسم، وحالة
/// التحميل والأخطاء وقت التعديل
/// ==========================================================
class ProfileProvider extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();

  String? _localImagePath;
  bool _isLoading = false;
  String? _errorMessage;

  String? get localImagePath => _localImagePath;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  User? get currentUser => FirebaseAuth.instance.currentUser;
  String get displayName => currentUser?.displayName ?? 'مستخدم';
  String get email => currentUser?.email ?? '';

  /// تحميل مسار الصورة المحفوظة عند فتح شاشة البروفايل
  Future<void> loadProfileImage() async {
    _localImagePath = await _profileService.getSavedImagePath();
    notifyListeners();
  }

  /// فتح معرض الصور واختيار صورة جديدة للبروفايل
  Future<void> pickNewProfileImage() async {
    _isLoading = true;
    notifyListeners();
    final path = await _profileService.pickAndSaveProfileImage();
    if (path != null) {
      _localImagePath = path;
    }
    _isLoading = false;
    notifyListeners();
  }

  /// حفظ الاسم الجديد بعد التعديل
  Future<bool> updateName(String newName) async {
    if (newName.trim().isEmpty) {
      _errorMessage = 'الاسم لا يمكن أن يكون فارغًا';
      notifyListeners();
      return false;
    }
    _isLoading = true;
    notifyListeners();
    final error = await _profileService.updateDisplayName(newName);
    _isLoading = false;

    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    notifyListeners(); // عشان الاسم الجديد يظهر فورًا
    return true;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}