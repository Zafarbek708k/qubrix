import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final primary = dark ? const Color(0xffbba4ff) : const Color(0xff643be6);
    final background = dark ? const Color(0xff121119) : const Color(0xfff5f5fc);
    final surface = dark ? const Color(0xff211f2c) : Colors.white;
    final onPrimary = dark ? const Color(0xff221447) : Colors.white;
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      surface: surface,
      onPrimary: onPrimary,
      onSurface: dark ? const Color(0xfff8f7ff) : const Color(0xff19182a),
      onSurfaceVariant: dark
          ? const Color(0xffb1aec2)
          : const Color(0xff6c6b80),
      outlineVariant: dark ? const Color(0xff383644) : const Color(0xffe6e5ef),
      surfaceContainer: dark
          ? const Color(0xff302e3d)
          : const Color(0xfff1f1f7),
      brightness: brightness,
    );
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 14),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -.35,
        ),
      ),
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      splashFactory: NoSplash.splashFactory,
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: buttonStyle.copyWith(
          backgroundColor: WidgetStatePropertyAll(surface),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
        ),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(iconSize: WidgetStatePropertyAll(21.0)),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: primary,
        primaryContrastingColor: onPrimary,
        barBackgroundColor: surface,
        scaffoldBackgroundColor: background,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

extension AppColors on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  bool get dark => colors.brightness == Brightness.dark;
  List<BoxShadow> get shadow => [
    BoxShadow(
      color: const Color(0xff262052).withValues(alpha: dark ? .18 : .055),
      blurRadius: 20,
      offset: const Offset(0, 5),
    ),
  ];
}
