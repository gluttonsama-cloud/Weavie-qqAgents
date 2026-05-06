import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  const fontFallback = [
    '-apple-system',
    'BlinkMacSystemFont',
    'PingFang SC',
    'Helvetica Neue',
    'Microsoft YaHei',
    'Noto Sans CJK SC',
    'Source Han Sans SC',
    'Segoe UI',
    'sans-serif',
  ];

  return ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF0099FF),
    scaffoldBackgroundColor: const Color(0xFFF5F6F8),
    fontFamilyFallback: fontFallback,
    textTheme: Typography.material2021().black.apply(
      fontFamilyFallback: fontFallback,
      bodyColor: const Color(0xFF111827),
      displayColor: const Color(0xFF071D55),
    ),
    primaryTextTheme: Typography.material2021().black.apply(
      fontFamilyFallback: fontFallback,
      bodyColor: const Color(0xFF111827),
      displayColor: const Color(0xFF071D55),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    ),
    useMaterial3: true,
  );
}
