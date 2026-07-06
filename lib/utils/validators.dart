import 'package:flutter/material.dart';
import 'app_strings.dart';

class Validators {
  Validators._();

  static String? validateEmail(String? value, BuildContext context) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.get(context, 'enter_email');
    }
    final emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return AppStrings.get(context, 'invalid_email');
    }
    return null;
  }

  static String? validatePassword(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.get(context, 'password_required'); // Need to add this key
    }
    if (value.length < 6) {
      return AppStrings.get(context, 'short_password');
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.get(context, 'confirm_password_required'); // Need to add this key
    }
    if (value != password) {
      return AppStrings.get(context, 'passwords_dont_match'); // Need to add this key
    }
    return null;
  }

  static String? validateName(String? value, BuildContext context) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.get(context, 'enter_full_name'); // Need to add this key
    }
    if (value.trim().length < 3) {
      return AppStrings.get(context, 'short_name'); // Need to add this key
    }
    return null;
  }
}
