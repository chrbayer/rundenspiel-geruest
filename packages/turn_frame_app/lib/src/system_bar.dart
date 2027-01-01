import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Makes the navigation bar of Android fit the page. Otherwise it follows the
/// device, and is bright below a dark game. The status bar follows the theme
/// wherever no picture or app bar lies below it.
///
/// The frame does so for all pages by their theme. A page with another colour
/// at the bottom puts one of its own around itself.
class SystemBar extends StatelessWidget {
  const SystemBar({super.key, this.background, required this.child});

  /// What lies behind the bar; by default the page colour of the theme.
  /// Since Android 15 only whether it is dark counts, as pages reach below the
  /// bar there.
  final Color? background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = background ?? theme.scaffoldBackgroundColor;
    final dark = ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: theme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarColor: color,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: child,
    );
  }
}
