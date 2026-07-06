import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ==========================================================
/// ProfileService
/// مسؤول عن: اختيار وحفظ صورة البروفايل محليًا، وتحديث اسم
/// المستخدم في Firebase Authentication
/// ==========================================================
class ProfileService {
  final ImagePicker _picker = ImagePicker();

  /// يفتح معرض الصور، يحفظ الصورة المختارة داخل مجلد التطبيق
  /// الخاص، ويخزّن مسارها في SharedPreferences عشان نرجّعها
  /// تاني بعد إغلاق التطبيق
  Future<String?> pickAndSaveProfileImage() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile == null) return null; // المستخدم لغى الاختيار

    final appDir = await getApplicationDocumentsDirectory();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'user';
    final fileName = 'profile_$uid.jpg';
    final savedImage = await File(pickedFile.path).copy('${appDir.path}/$fileName');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path_$uid', savedImage.path);

    return savedImage.path;
  }

  /// استرجاع مسار الصورة المحفوظة سابقًا (لو موجودة)
  Future<String?> getSavedImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'user';
    return prefs.getString('profile_image_path_$uid');
  }

  /// تحديث اسم المستخدم في Firebase Authentication
  Future<String?> updateDisplayName(String newName) async {
    try {
      await FirebaseAuth.instance.currentUser?.updateDisplayName(newName.trim());
      await FirebaseAuth.instance.currentUser?.reload();
      return null; // نجاح
    } catch (e) {
      return 'حدث خطأ أثناء تحديث الاسم، حاولي مرة أخرى';
    }
  }
}