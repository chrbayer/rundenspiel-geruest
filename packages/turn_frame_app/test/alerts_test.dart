import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:turn_frame_app/testing.dart';
import 'package:turn_frame_app/turn_frame_app.dart';

void main() {
  const channel = MethodChannel('turn_frame/alerts');
  final server = Uri.parse('http://127.0.0.1:1/');
  final ticket = OnlineTicket(server, 'a' * 32, names: const ['Anna', 'Ben']);
  final calls = <MethodCall>[];
  var enabled = false, decided = false, permitted = true;
  String? service;

  Map<String, Object?> state() => {
    'decided': decided,
    'enabled': enabled,
    'permitted': permitted,
    'service': service,
  };

  /// Stands for the Android part.
  TicketStore open(WidgetTester tester) {
    calls.clear();
    enabled = decided = false;
    permitted = true;
    service = null;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      switch (call.method) {
        case 'enable' || 'disable':
          decided = true;
          enabled = call.method == 'enable' && permitted;
          return state();
        case 'state':
          return state();
      }
      return null;
    });
    return TicketStore(
      MemoryStorage(),
      usualServer: server,
      alerts: TurnAlerts(version: 3, scheme: 'game'),
    );
  }

  int count(String method) => calls.where((c) => c.method == method).length;

  testWidgets('permission is asked for with the first game only', (
    tester,
  ) async {
    final store = open(tester);
    await tester.pumpAndSettle();
    expect(count('enable'), 0);
    await store.add(ticket);
    await tester.pumpAndSettle();
    expect(count('enable'), 1);
    expect(calls.lastWhere((c) => c.method == 'games').arguments, {
      'version': 3,
      'games': [
        {
          'server': '$server',
          'ticket': ticket.ticket,
          'link':
              'game://open/ticket/${ticket.ticket}'
              '?server=http%3A%2F%2F127.0.0.1%3A1%2F',
        },
      ],
    });
    await store.alerts!.disable();
    await store.add(OnlineTicket(server, 'b' * 32));
    await tester.pumpAndSettle();
    expect(count('enable'), 1);
  });

  testWidgets('the switch says how fast it is', (tester) async {
    final store = open(tester);
    await store.add(ticket);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: FrameLocalizations.localizationsDelegates,
        supportedLocales: FrameLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: Scaffold(body: AlertSwitch(store.alerts!)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('etwa alle 15 Minuten'), findsOneWidget);
    service = 'ntfy';
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall('changed', state())),
      (_) {},
    );
    await tester.pump();
    expect(find.textContaining('Sofort über ntfy'), findsOneWidget);
    permitted = false;
    await store.alerts!.refresh();
    await tester.pump();
    expect(find.textContaining('gesperrt'), findsOneWidget);
    permitted = true;
    await store.alerts!.refresh();
    await tester.pump();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(enabled, isFalse);
    expect(find.textContaining('Sofort über'), findsNothing);
  });

  testWidgets('a round is reported as seen only once', (tester) async {
    final alerts = open(tester).alerts!
      ..seen('a', 4)
      ..seen('a', 4)
      ..seen('a', 5);
    await tester.pumpAndSettle();
    expect(count('seen'), 2);
    expect(await alerts.earlyLink(), isNull);
  });
}
