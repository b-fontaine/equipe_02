import 'package:material_ui/material_ui.dart';

abstract final class ThemeLunaire {
  static const fondProfond = Color(0xff090b12);
  static const surface = Color(0xff111522);
  static const surfaceElevee = Color(0xff171d2f);
  static const texte = Color(0xffeef2f9);
  static const texteAttenue = Color(0xffaebbd2);
  static const orLunaire = Color(0xffe6c67c);
  static const sarcelle = Color(0xff5eead4);
  static const cramoisi = Color(0xfff87171);
  static const ambre = Color(0xfffbbf24);
  static const surTexteOr = fondProfond;
  static const policeTitre = 'Cinzel';

  static ThemeData sombre() {
    const couleurs = ColorScheme.dark(
      primary: orLunaire,
      onPrimary: surTexteOr,
      secondary: sarcelle,
      error: cramoisi,
      surface: surface,
      onSurface: texte,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: couleurs,
      scaffoldBackgroundColor: fondProfond,
    );
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontFamily: policeTitre,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontFamily: policeTitre,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontFamily: policeTitre,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: fondProfond,
        foregroundColor: texte,
      ),
      cardTheme: CardThemeData(
        color: surfaceElevee,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: Color(0x33e6c67c),
      ),
    );
  }
}
