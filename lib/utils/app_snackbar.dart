import 'package:flutter/material.dart';

/// Simpan file ini di: lib/utils/app_snackbar.dart
///
/// WAJIB: Tambahkan ke MaterialApp di main.dart:
///   scaffoldMessengerKey: AppSnackbar.messengerKey,
class AppSnackbar {
  AppSnackbar._();

  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void _show(
    String message, {
    required Color backgroundColor,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          duration: duration,
        ),
      );
  }

  static void show(String message) =>
      _show(message, backgroundColor: const Color(0xFF6C63FF));

  static void showSuccess(String message) => _show(
        message,
        backgroundColor: const Color(0xFF4CAF50),
        icon: Icons.check_circle_outline,
      );

  static void showError(String message) => _show(
        message,
        backgroundColor: const Color(0xFFE53935),
        icon: Icons.error_outline,
        duration: const Duration(seconds: 4),
      );

  static void showInfo(String message) => _show(
        message,
        backgroundColor: const Color(0xFF1E88E5),
        icon: Icons.info_outline,
      );
}