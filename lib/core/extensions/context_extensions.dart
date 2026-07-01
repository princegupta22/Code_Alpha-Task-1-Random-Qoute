import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  EdgeInsets get padding => MediaQuery.of(this).padding;

  Color get backgroundColor => isDark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get cardColor => isDark ? AppColors.darkCard : AppColors.lightCard;
  Color get primaryColor => isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
  Color get accentColor => isDark ? AppColors.darkAccent : AppColors.lightAccent;
  Color get textColor => isDark ? AppColors.darkText : AppColors.lightText;
  Color get subtextColor => isDark ? AppColors.darkSubtext : AppColors.lightSubtext;
  Color get borderColor => isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get chipBgColor => isDark ? AppColors.chipBackgroundDark : AppColors.chipBackground;

  void showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.heartRed : null,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
