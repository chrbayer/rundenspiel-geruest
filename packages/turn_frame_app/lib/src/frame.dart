import 'package:flutter/widgets.dart';
import 'package:turn_frame/client.dart';

import 'alerts.dart';
import 'system_bar.dart';

/// What the shared pages have to know about the game. Belongs above the
/// navigator, so into the `builder` of the app.
class Frame extends InheritedWidget {
  Frame({
    super.key,
    required this.openApi,
    required this.refusal,
    required this.publicServer,
    Uri? usualServer,
    this.alerts,
    required Widget child,
  }) : usualServer = usualServer ?? publicServer,
       super(child: SystemBar(child: child));

  /// How servers are reached.
  final FrameApi Function(Uri server) openApi;

  /// The text for the reason of a [ServerException].
  final String Function(String reason) refusal;

  /// The one for everybody.
  final Uri publicServer;

  /// Suggested to those who have never chosen one. In the browser that is
  /// mostly the server the app comes from.
  final Uri usualServer;

  /// Null where there are no notifications.
  final TurnAlerts? alerts;

  static Frame of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Frame>()!;

  @override
  bool updateShouldNotify(Frame old) => false;
}
