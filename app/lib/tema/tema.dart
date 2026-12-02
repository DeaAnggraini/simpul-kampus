import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import '../umum/warna.dart';

ThemeData buatTema(Brightness b) {
  final gelap = b == Brightness.dark;
  final skema = ColorScheme.fromSeed(seedColor: Palet.biruTua, brightness: b);
  final kartu = gelap ? const Color(0xFF172231) : Colors.white;
  final bar = gelap ? const Color(0xFF0B4F8A) : Palet.biruTua;

  WidgetStateProperty<T> navGaya<T>(T Function(bool terpilih) f) =>
      WidgetStateProperty.resolveWith((s) => f(s.contains(WidgetState.selected)));

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor:
        gelap ? const Color(0xFF0E1621) : const Color(0xFFEAF2FF),
    appBarTheme: AppBarTheme(
      backgroundColor: bar,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: const TextStyle(
          fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: kartu,
      elevation: 3,
      shadowColor: Palet.biruTua.withValues(alpha: 0.25),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kartu,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: skema.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: skema.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: bar,
      indicatorColor: Colors.white.withValues(alpha: 0.22),
      iconTheme: navGaya((t) =>
          IconThemeData(color: Colors.white.withValues(alpha: t ? 1 : 0.7))),
      labelTextStyle: navGaya((t) => TextStyle(
            fontSize: 12,
            fontWeight: t ? FontWeight.w600 : FontWeight.w400,
            color: Colors.white.withValues(alpha: t ? 1 : 0.7),
          )),
    ),
  );
}