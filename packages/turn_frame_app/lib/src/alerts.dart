import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:turn_frame/turn_frame.dart';

import '../l10n/frame_localizations.dart';
import 'frame.dart';
import 'settings.dart';
import 'tickets.dart';

/// Notifications for when the player is wanted and the app is closed.
///
/// All the work is done by the Android part of the app; this only passes on
/// the games and the wishes of the player.
class TurnAlerts extends ChangeNotifier {
  TurnAlerts({required this.version, required this.scheme}) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') _read(call.arguments);
    });
  }

  /// Null where there are no such notifications.
  static TurnAlerts? forThisDevice({
    required int version,
    required String scheme,
  }) => !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? TurnAlerts(version: version, scheme: scheme)
      : null;

  static const _channel = MethodChannel('turn_frame/alerts');

  /// Of the messages to the servers.
  final int version;

  /// Of the links that open a game, see [GameLink.appUri]. The game has to
  /// understand them as routes, and to declare the scheme in an intent filter
  /// of its main activity. Flutter ignores them otherwise, though only in
  /// release builds and before Android 14.
  final String scheme;

  /// Whether the player wants them.
  bool enabled = false;

  /// Whether Android lets the app show them.
  bool permitted = true;

  /// The app that wakes this one at once, if there is any. Without it, the
  /// servers are only asked from time to time.
  String? service;
  bool _decided = true;
  final Map<String, int> _seen = {};

  bool get active => enabled && permitted;

  void _read(Object? answer) {
    if (answer is! Map) return;
    _decided = answer['decided'] as bool;
    enabled = answer['enabled'] as bool;
    permitted = answer['permitted'] as bool;
    service = answer['service'] as String?;
    notifyListeners();
  }

  Future<void> _call(String method, [Object? arguments]) async {
    try {
      _read(await _channel.invokeMethod<Object?>(method, arguments));
    } on PlatformException catch (e) {
      debugPrint('Notifications: $e');
    }
  }

  Future<void> refresh() => _call('state');
  Future<void> enable() => _call('enable');
  Future<void> disable() => _call('disable');

  /// Asks for permission along with the first game; later the player decides.
  Future<void> setGames(List<OnlineTicket> tickets) async {
    await _call('games', {
      'version': version,
      'games': [
        for (final t in tickets)
          {
            'server': '${t.server}',
            'ticket': t.ticket,
            'link': '${GameLink.ticket(t.server, t.ticket).appUri(scheme)}',
          },
      ],
    });
    await refresh();
    if (tickets.isNotEmpty && !_decided) {
      _decided = true;
      await enable();
    }
  }

  /// A link that came before the app was ready for it. Only to be asked once,
  /// at the start: later ones arrive as routes.
  Future<String?> earlyLink() async {
    try {
      return await _channel.invokeMethod<String>('link');
    } on PlatformException {
      return null;
    }
  }

  /// The player is looking at this round, so they need not be told any more.
  void seen(String ticket, int round) {
    if (_seen[ticket] == round) return;
    _seen[ticket] = round;
    unawaited(_call('seen', {'ticket': ticket, 'round': round}));
  }
}

/// Turns [TurnAlerts] on and off, and says how fast they are.
class AlertSwitch extends StatefulWidget {
  const AlertSwitch(this.alerts, {super.key, this.padding = EdgeInsets.zero});
  final TurnAlerts alerts;

  /// Null for the usual one of a list.
  final EdgeInsetsGeometry? padding;

  /// For the settings, where it can be found before the first game. Empty
  /// where there are no notifications.
  static List<SettingsSection> section(BuildContext context) => [
    if (Frame.of(context).alerts case final alerts?)
      SettingsSection(FrameLocalizations.of(context).online, [
        AlertSwitch(alerts, padding: null),
      ]),
  ];

  @override
  State<AlertSwitch> createState() => _AlertSwitchState();
}

class _AlertSwitchState extends State<AlertSwitch> {
  @override
  void initState() {
    super.initState();
    // May have been changed in Android, or never been asked for.
    unawaited(widget.alerts.refresh());
  }

  @override
  Widget build(BuildContext context) {
    final alerts = widget.alerts;
    final l = FrameLocalizations.of(context);
    return ListenableBuilder(
      listenable: alerts,
      builder: (_, _) => SwitchListTile(
        contentPadding: widget.padding,
        title: Text(l.alerts),
        subtitle: Text(
          [
            l.alertsWhat,
            if (alerts.enabled)
              !alerts.permitted
                  ? l.alertsBlocked
                  : alerts.service == null
                  ? l.alertsPolling
                  : l.alertsPush(alerts.service!),
          ].join(' '),
        ),
        value: alerts.active,
        onChanged: (on) => on ? alerts.enable() : alerts.disable(),
      ),
    );
  }
}
