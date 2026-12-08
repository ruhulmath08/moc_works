import 'package:material_ui/material_ui.dart';

enum AppSnackBarType { error, success }

abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String? message, {
    AppSnackBarType type = AppSnackBarType.error,
  }) {
    if (message == null) return;

    final colors = Theme.of(context).colorScheme;
    final backgroundColor = switch (type) {
      AppSnackBarType.error => colors.error,
      AppSnackBarType.success => colors.primary,
    };
    final foregroundColor = switch (type) {
      AppSnackBarType.error => colors.onError,
      AppSnackBarType.success => colors.onPrimary,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: backgroundColor,
          content: Text(
            message,
            style: TextStyle(color: foregroundColor),
          ),
        ),
      );
  }

  static void error(BuildContext context, String? message) {
    show(context, message, type: AppSnackBarType.error);
  }

  static void success(BuildContext context, String? message) {
    show(context, message, type: AppSnackBarType.success);
  }
}
