import '../l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

class Validators {
  static String? validateEmail(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.emailRequired;
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return AppLocalizations.of(context)!.emailInvalid;
    }
    return null;
  }

  static String? validatePassword(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.passwordRequired;
    }
    if (value.length < 6) {
      return AppLocalizations.of(context)!.passwordTooShort;
    }
    return null;
  }

  static String? validateRequired(BuildContext context, String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.fieldRequired(fieldName); // Assuming you add this parameterized string or use a generic one
    }
    return null;
  }
  
  // Generic required validator
  static String? required(BuildContext context, String? value) {
     if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.fillAllFields; 
    }
    return null;
  }
}
