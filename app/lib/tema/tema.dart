import 'package:material_ui/material_ui.dart';

class Jarak {
  static const xs = 4.0, s = 8.0, m = 16.0, l = 24.0, xl = 32.0; // kelipatan 4/8
}

ThemeData buatTema(Brightness b) {
  final skema = ColorScheme.fromSeed(
    seedColor: const Color(0xFF00796B), // teal Anda dari Fase 6
    brightness: b,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: skema.surface,
    cardTheme: CardThemeData(
      elevation: 0,
      color: skema.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52), // target sentuh besar
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
  );
}