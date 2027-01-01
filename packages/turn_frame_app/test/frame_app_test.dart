import 'package:flutter/services.dart';

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:turn_frame/client.dart';
import 'package:turn_frame_app/turn_frame_app.dart';

final public = Uri.parse('https://play.example.org/');

/// What the server answers, by action.
Map<String, Object? Function()> answers = {};

Future<BuildContext> open(
  WidgetTester tester,
  Widget home, {
  String language = 'de',
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      supportedLocales: FrameLocalizations.supportedLocales,
      localizationsDelegates: FrameLocalizations.localizationsDelegates,
      builder: (_, child) => Frame(
        openApi: (server) => FrameApi(
          server,
          version: 1,
          client: MockClient((r) async {
            final answer = answers[r.url.pathSegments.last]?.call();
            return http.Response.bytes(utf8.encode(jsonEncode(answer)), 200);
          }),
        ),
        refusal: (reason) => 'refused: $reason',
        publicServer: public,
        child: child!,
      ),
      home: Scaffold(body: home),
    ),
  );
  await tester.pumpAndSettle();
  return tester.element(find.byWidget(home));
}

void main() {
  setUp(() => answers = {});

  testWidgets('a question has an answer, also if it is left', (tester) async {
    final context = await open(tester, const SizedBox());
    for (final (button, answer) in [
      ('Abbrechen', Answer.cancel),
      ('Anders', Answer.other),
      ('Los', Answer.action),
      (null, Answer.cancel),
    ]) {
      if (!context.mounted) fail('The page is gone');
      final given = ask(
        context,
        title: 'Wirklich?',
        action: 'Los',
        other: 'Anders',
      );
      await tester.pumpAndSettle();
      if (button == null) {
        await tester.tapAt(const Offset(5, 5));
      } else {
        await tester.tap(find.text(button));
      }
      await tester.pumpAndSettle();
      expect(await given, answer);
    }
  });

  testWidgets('a failed request is explained', (tester) async {
    final context = await open(tester, const SizedBox());
    String? told;
    Future<Object?> start() => request<bool, FrameApi>(
      context,
      public,
      (api) => api.start('t').then((_) => true),
      onRefused: (reason) => told = reason,
    );
    answers['start'] = () => {'error': 'tooLate'};
    expect(await start(), isNull);
    await tester.pumpAndSettle();
    expect(told, 'tooLate');
    expect(find.text('refused: tooLate'), findsOneWidget);
    answers['start'] = () => null;
    expect(await start(), isNull);
    await tester.pumpAndSettle();
    // The new message takes the place of the old one.
    expect(find.text('Der Server ist nicht erreichbar.'), findsOneWidget);
    expect(find.text('refused: tooLate'), findsNothing);
    answers['start'] = () => <String, Object>{};
    expect(await start(), isTrue);
  });

  testWidgets('the legal pages are shown, or why not', (tester) async {
    answers['legal'] = () => {'error': 'badRequest'};
    await open(tester, LegalScreen(public));
    expect(find.text('Dieser Server nennt keinen Betreiber.'), findsOneWidget);
    answers['legal'] = () => {
      'pages': [
        const LegalPage('Impressum', [(title: 'Wer', text: 'Ich')]).toJson(),
      ],
    };
    await tester.tap(find.text('Noch einmal versuchen'));
    await tester.pumpAndSettle();
    expect(find.text('Ich'), findsOneWidget);
    expect(find.text('Angaben von play.example.org'), findsOneWidget);
  });

  testWidgets('a server can be changed and set back', (tester) async {
    final server = TextEditingController(text: '$public');
    addTearDown(server.dispose);
    await open(tester, ServerField(server), language: 'en');
    expect(find.text('Public server'), findsOneWidget);
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'nas');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back to the usual server'));
    await tester.pumpAndSettle();
    expect(server.text, '$public');
    // Without one, it is asked for.
    await open(
      tester,
      ServerField(server..text = '', isMissing: true),
      language: 'en',
    );
    expect(find.text('Please enter the address of a server.'), findsOneWidget);
  });

  testWidgets('a ticket is shown as a picture and a link', (tester) async {
    final context = await open(tester, const SizedBox());
    shareTicket(context, 'Anna', GameLink.ticket(public, 'x' * 32)).ignore();
    await tester.pumpAndSettle();
    expect(find.byType(QrView), findsOneWidget);
    expect(find.text('Link kopieren'), findsOneWidget);
  });

  testWidgets('a text is passed on to another app', (tester) async {
    final shared = <String>[];
    final before = shareText;
    shareText = (text) async => shared.add(text);
    addTearDown(() => shareText = before);
    await open(tester, const Scaffold(body: ShareButton('Komm: link')));
    await tester.tap(find.text('Teilen'));
    expect(shared, ['Komm: link']);
  });

  testWidgets('the navigation bar fits what is behind it', (tester) async {
    Future<Brightness?> icons(Brightness theme, [Color? background]) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: ThemeData(brightness: theme),
          builder: (_, child) => SystemBar(child: child!),
          home: background == null
              ? const Scaffold()
              : SystemBar(background: background, child: const Scaffold()),
        ),
      );
      await tester.pumpAndSettle();
      return SystemChrome.latestStyle?.systemNavigationBarIconBrightness;
    }

    expect(await icons(Brightness.dark), Brightness.light);
    expect(await icons(Brightness.light), Brightness.dark);
    expect(await icons(Brightness.light, Colors.black), Brightness.light);
    // The bar at the top still goes by the theme.
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });
}
