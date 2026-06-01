// services/notification_service.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationService {
  // Show success notification (TOP position)
  static void showSuccess(String message, {Duration duration = const Duration(seconds: 2)}) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      '✅ Success',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: duration,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      shouldIconPulse: false,
    );
  }

  // Show error notification (TOP position)
  static void showError(String message, {Duration duration = const Duration(seconds: 3)}) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      '❌ Error',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: duration,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.error, color: Colors.white),
      shouldIconPulse: false,
    );
  }

  // Show info notification (TOP position)
  static void showInfo(String message, {Duration duration = const Duration(seconds: 2)}) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      'ℹ️ Info',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: duration,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.info, color: Colors.white),
      shouldIconPulse: false,
    );
  }

  // Show warning notification (TOP position)
  static void showWarning(String message, {Duration duration = const Duration(seconds: 2)}) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      '⚠️ Warning',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      duration: duration,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.warning, color: Colors.white),
      shouldIconPulse: false,
    );
  }
}