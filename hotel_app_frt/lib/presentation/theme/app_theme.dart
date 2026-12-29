import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  // Palette
  static const Color or = Color(0xFFD4AF37);
  static const Color orClair = Color(0xFFE9CD6B);
  static const Color fond = Color(0xFF14110F);
  static const Color carte = Color(0xFF211C17);
  static const Color contour = Color(0xFF3A332B);
  static const Color texte = Color(0xFFF5EFE6);
  static const Color texteDoux = Color(0xFFB8AFA3);
  static const Color surOr = Color(0xFF3B2A06); // texte posé sur de l'or

  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: or,
      onPrimary: surOr,
      secondary: orClair,
      onSecondary: surOr,
      surface: carte,
      onSurface: texte,
      primaryContainer: Color(0xFF3A2F1A),
      onPrimaryContainer: or,
      error: Color(0xFFEF5350),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: fond,
      cardTheme: const CardThemeData(color: carte, elevation: 0),
      iconTheme: const IconThemeData(color: or),
      dividerTheme: const DividerThemeData(color: contour),

      // Barre du haut
      appBarTheme: const AppBarThemeData(
        backgroundColor: fond,
        foregroundColor: texte,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: or),
        actionsIconTheme: IconThemeData(color: or),
        titleTextStyle: TextStyle(
          color: texte,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: 'serif',
          letterSpacing: 0.5,
        ),
      ),

      // Bouton principal (doré)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: or,
          foregroundColor: surOr,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),

      // Bouton contour
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: or,
          side: const BorderSide(color: or),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),

      // Bouton texte (Mot de passe oublié, OK...)
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: or),
      ),

      // Champs de texte
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: carte,
        labelStyle: const TextStyle(color: texteDoux),
        floatingLabelStyle: const TextStyle(color: or),
        prefixIconColor: texteDoux,
        suffixIconColor: texteDoux,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: contour),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: or, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF5350)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF5350), width: 2),
        ),
      ),

      // Menu ⋯
      popupMenuTheme: const PopupMenuThemeData(
        color: carte,
        textStyle: TextStyle(color: texte),
      ),

      // Messages en bas d'écran
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFF2E271F),
        contentTextStyle: TextStyle(color: texte),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
