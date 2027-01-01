import 'package:material_ui/material_ui.dart';

/// The shapes of a game, by default the same in all of them: [corners] says how
/// round buttons and cards are, and [buttons] gives buttons a shape of their
/// own. Colours and letters are up to the game, which can change more with
/// [ThemeData.copyWith].
ThemeData frameTheme(
  ColorScheme colors, {
  double corners = 10,
  OutlinedBorder? buttons,
}) {
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(corners),
  );
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: buttons ?? shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: buttons ?? shape),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surfaceContainer,
      shape: shape,
    ),
  );
}
