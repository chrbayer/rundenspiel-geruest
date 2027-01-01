import 'package:material_ui/material_ui.dart';

/// The shapes that all games have in common. Colours and letters are up to the
/// game, which can change more with [ThemeData.copyWith].
ThemeData frameTheme(ColorScheme colors) {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: shape),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surfaceContainer,
      shape: shape,
    ),
  );
}
