import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  bool _isEditingName = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileProvider = context.read<ProfileProvider>();
      profileProvider.loadProfileImage();
      _nameController.text = profileProvider.displayName;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final provider = context.read<ProfileProvider>();
    final success = await provider.updateName(_nameController.text);
    if (!mounted) return;

    if (success) {
      setState(() => _isEditingName = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.get(context, 'success_update')), backgroundColor: AppColors.success),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? AppStrings.get(context, 'error_occurred')), backgroundColor: AppColors.error),
      );
      provider.clearError();
    }
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final languageProvider = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.get(context, 'profile'), style: const TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: AppColors.divider,
                    backgroundImage: profileProvider.localImagePath != null
                        ? FileImage(File(profileProvider.localImagePath!))
                        : null,
                    child: profileProvider.localImagePath == null
                        ? const Icon(Icons.person_rounded, size: 60, color: AppColors.textSecondary)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: profileProvider.isLoading
                          ? null
                          : () => profileProvider.pickNewProfileImage(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: profileProvider.isLoading
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                            : const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (!_isEditingName) ...[
                Text(
                  profileProvider.displayName.isEmpty ? AppStrings.get(context, 'no_name') : profileProvider.displayName,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(profileProvider.email, style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () => setState(() => _isEditingName = true),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: Text(AppStrings.get(context, 'edit_name')),
                ),
              ] else ...[
                CustomTextField(
                  controller: _nameController,
                  label: AppStrings.get(context, 'full_name'),
                  prefixIcon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: AppStrings.get(context, 'save'),
                        isLoading: profileProvider.isLoading,
                        onPressed: _saveName,
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: () => setState(() => _isEditingName = false),
                      child: Text(AppStrings.get(context, 'cancel')),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),
              
              // ---------------- تغيير اللغة ----------------
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.language_rounded, color: AppColors.primary),
                title: Text(AppStrings.get(context, 'language')),
                trailing: DropdownButton<String>(
                  value: languageProvider.locale.languageCode,
                  underline: const SizedBox(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      languageProvider.changeLanguage(newValue);
                    }
                  },
                  items: [
                    DropdownMenuItem(
                      value: 'ar',
                      child: Text(AppStrings.get(context, 'arabic')),
                    ),
                    DropdownMenuItem(
                      value: 'en',
                      child: Text(AppStrings.get(context, 'english')),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
              CustomButton(
                text: AppStrings.get(context, 'logout'),
                backgroundColor: AppColors.error,
                onPressed: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
