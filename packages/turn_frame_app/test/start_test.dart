import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:turn_frame/client.dart';
import 'package:turn_frame_app/testing.dart';
import 'package:turn_frame_app/turn_frame_app.dart';

final public = Uri.parse('https://play.example.org/');

Future<BuildContext> open(
  WidgetTester tester,
  Widget home, {
  Map<String, Object?>? status,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      supportedLocales: FrameLocalizations.supportedLocales,
      localizationsDelegates: FrameLocalizations.localizationsDelegates,
      builder: (_, child) => Frame(
        openApi: (server) => FrameApi(
          server,
          version: 1,
          client: MockClient((r) async {
            final tickets = (jsonDecode(r.body) as Map)['tickets'] as List;
            return status == null
                ? http.Response('', 502)
                : http.Response(
                    jsonEncode({
                      'games': [for (final t in tickets) status[t]],
                    }),
                    200,
                  );
          }),
        ),
        refusal: (reason) => reason,
        publicServer: public,
        child: child!,
      ),
      home: Scaffold(body: home),
    ),
  );
  await tester.pumpAndSettle();
  return tester.element(find.byWidget(home));
}

/// Does not answer at first.
class SlowStorage extends MemoryStorage {
  final ready = Completer<void>();
  @override
  Future<String?> read(String key) async {
    await ready.future;
    return super.read(key);
  }
}

class BrokenStorage extends MemoryStorage {
  bool isBroken = false;
  @override
  Future<String?> read(String key) async =>
      isBroken ? throw StateError('broken') : super.read(key);
}

void main() {
  late MemoryStorage storage;
  late TicketStore store;

  /// Has to happen inside of a test, as its clock is not the real one.
  void begin() {
    storage = MemoryStorage();
    store = TicketStore(storage, usualServer: public);
  }

  group('settings', () {
    const sound = Toggle('a.sound'),
        signs = Toggle('a.signs', initially: false);

    test('are kept under the key of the game', () async {
      begin();
      final first = Settings(storage, const [sound, signs]);
      expect((first[sound], first[signs]), (true, false));
      first
        ..toggle(sound)
        ..toggle(signs);
      await pumpEventQueue();
      expect(storage.values, {'a.sound': 'off', 'a.signs': 'on'});
      final second = Settings(storage, const [sound, signs]);
      await pumpEventQueue();
      expect((second[sound], second[signs]), (false, true));
    });

    test('the look is kept, and nonsense is ignored', () async {
      begin();
      const look = LookChoice('a.look');
      Settings open() => Settings(storage, const [], choices: const [look]);
      final first = open();
      expect(look.modeIn(first), ThemeMode.system);
      first.choose(look, LookChoice.light);
      final second = open();
      await second.ready;
      expect(look.modeIn(second), ThemeMode.light);
      storage.values['a.look'] = 'pink';
      final third = open();
      await third.ready;
      expect(look.modeIn(third), ThemeMode.system);
    });

    test('what is switched early is not taken back', () async {
      begin();
      final slow = SlowStorage()..values['a.sound'] = 'on';
      final settings = Settings(slow, const [sound])..toggle(sound);
      slow.ready.complete();
      await pumpEventQueue();
      expect(settings[sound], isFalse);
    });

    testWidgets('are switched in the sheet', (tester) async {
      begin();
      final context = await open(tester, const SizedBox());
      final settings = Settings(storage, const [sound]);
      SettingsSheet.open(
        context,
        changes: settings,
        sections: (_) => [
          SettingsSection('Ton', [
            SettingSwitch(settings, sound, title: 'Musik', hint: 'Leise'),
          ]),
        ],
      ).ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Musik'));
      await tester.pumpAndSettle();
      expect(settings[sound], isFalse);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    });
  });

  group('records', () {
    Records records(MemoryStorage storage) =>
        Records(storage, 'done.', isValid: (e) => e['n'] is int);

    test('are kept as they were first, and bad ones are left out', () async {
      begin();
      final r = records(storage);
      expect(await r.add('a', {'n': 1}), isTrue);
      expect(await r.add('a', {'n': 2}), isFalse);
      storage.values
        ..['done.b'] = 'broken'
        ..['done.c'] = '{"n": "x"}'
        ..['other.d'] = '{"n": 4}';
      expect(await r.all(), {
        'a': {'n': 1},
      });
    });

    test('come back from a backup without replacing any', () async {
      begin();
      await records(storage).add('a', {'n': 1});
      final part = records(storage).backupPart('done');
      final data =
          jsonDecode(jsonEncode(await part.export())) as Map<String, dynamic>;
      begin();
      await records(storage).add('b', {'n': 2});
      final next = records(storage).backupPart('done');
      await next.import({
        ...data,
        'b': {'n': 3},
        'c': 'broken',
      });
      await next.import('broken');
      expect(await records(storage).all(), {
        'a': {'n': 1},
        'b': {'n': 2},
      });
    });
  });

  testWidgets('awards show how far the player has come', (tester) async {
    begin();
    var taps = 0;
    final groups = <AwardGroup>[
      (
        title: 'Partien',
        awards: const [
          Award(title: 'Eins', hint: 'Eine', progress: 3),
          Award(title: 'Zehn', hint: 'Zehn davon', progress: 3, goal: 10),
        ],
      ),
    ];
    await open(tester, AwardStrip(groups, onTap: () => taps++));
    expect(find.text('1 von 2 erreicht'), findsOneWidget);
    await tester.tap(find.byType(AwardStrip));
    expect(taps, 1);
    Widget career(CareerNumbers numbers, {bool showNumbers = false}) =>
        CareerPage(
          key: UniqueKey(),
          awards: groups,
          numbers: numbers,
          note: 'Nur beendete',
          showNumbers: showNumbers,
        );
    await open(tester, career(const CareerNumbers(won: 0, lost: 0)));
    expect(find.text('3/10'), findsOneWidget);
    expect(find.text('Nur beendete'), findsOneWidget);
    await tester.tap(find.text('Bilanz'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Noch ist kein Spiel beendet'), findsOneWidget);
    await open(
      tester,
      career(
        const CareerNumbers(
          won: 1,
          lost: 3,
          groups: [
            (title: 'Regeln', lines: [('Basis', '1 gewonnen, 3 verloren')]),
          ],
        ),
        showNumbers: true,
      ),
    );
    expect(find.text('1 Sieg, 3 Niederlagen'), findsOneWidget);
    expect(find.text('1 gewonnen, 3 verloren'), findsOneWidget);
    await open(tester, NewAwards(groups.single.awards));
    expect(find.text('Neue Erfolge'), findsOneWidget);
  });

  MissionEntry mission(
    String name,
    List<String> calls, {
    String? running,
    String? locked,
    bool isDone = false,
    bool hasStars = false,
    List<MissionLevel> levels = const [],
  }) => MissionEntry(
    title: name,
    sheetTitle: 'Mission $name',
    picture: const Placeholder(),
    number: 1,
    about: 'Worum es geht',
    story: 'Was geschah',
    tasks: [
      (text: 'Auftrag $name', isDone: isDone),
      if (hasStars) (text: 'Nebenbei $name', isDone: false),
    ],
    hasStars: hasStars,
    running: running,
    locked: locked,
    levels: levels,
    onStart: (level) => calls.add('start $name $level'),
    onResume: () => calls.add('resume $name'),
  );

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  testWidgets('the start page leads to all missions by one button', (
    tester,
  ) async {
    begin();
    var opened = 0;
    await open(
      tester,
      PlayMenu(
        onNew: () {},
        onMissions: () => opened++,
        isNew: true,
        others: [(Icons.bolt, 'Gefecht', () {})],
      ),
    );
    expect(find.textContaining('Neu hier?'), findsOneWidget);
    final tops = [
      for (final label in ['Neues Spiel', 'Missionen', 'Gefecht'])
        tester.getTopLeft(find.text(label)).dy,
    ];
    expect(tops, [...tops]..sort());
    await tap(tester, find.text('Missionen'));
    expect(opened, 1);
  });

  Widget missionsHome({
    bool exercisesDone = false,
    bool hasWonMission = true,
    int? start,
    bool isKnown = true,
  }) => MissionsHome(
    exercisesDone: exercisesDone,
    hasWonMission: hasWonMission,
    start: start,
    exercises: isKnown
        ? MissionsArea(
            about: 'Zum Lernen',
            children: [
              MissionGroupView(
                MissionGroup(title: 'Basis', missions: [mission('A', [])]),
              ),
            ],
          )
        : null,
    campaigns: MissionsArea(
      about: 'Geschichten',
      children: [
        CampaignCard(
          picture: const SizedBox(),
          title: 'Die erste',
          rules: 'Regeln: Basis',
          about: 'Worum es geht',
          done: 2,
          all: 7,
          onTap: () {},
        ),
        CampaignCard(
          picture: const SizedBox(),
          title: 'Die zweite',
          about: 'Worum es geht',
          done: 2,
          all: 9,
          hasStars: true,
          onTap: () {},
        ),
      ],
    ),
    others: const [
      (
        'Eigene',
        MissionsArea(about: 'Gebautes', ifEmpty: 'Nichts', children: []),
      ),
    ],
  );

  testWidgets('exercises come before campaigns and the rest', (tester) async {
    begin();
    final context = await open(tester, const SizedBox());
    unawaited(
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => missionsHome(isKnown: false)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    if (context.mounted) Navigator.pop(context);
    await tester.pump(const Duration(seconds: 1));
    await open(tester, missionsHome());
    await tester.pumpAndSettle();
    final lefts = [
      for (final name in ['Übungen', 'Kampagnen', 'Eigene'])
        tester.getTopLeft(find.text(name)).dx,
    ];
    expect(lefts, [...lefts]..sort());
    // Whoever has won a mission goes on with the story.
    expect(find.text('Geschichten'), findsOneWidget);
    expect(find.text('Regeln: Basis'), findsOneWidget);
    expect(find.text('2 von 7 geschafft'), findsOneWidget);
    expect(find.text('2 von 9 Sternen'), findsOneWidget);
    await tap(tester, find.text('Eigene'));
    expect(find.text('Nichts'), findsOneWidget);
  });

  for (final (exercisesDone, hasWonMission, start, about) in const [
    (false, false, null, 'Zum Lernen'),
    (true, false, null, 'Geschichten'),
    (false, true, null, 'Geschichten'),
    (false, false, 2, 'Gebautes'),
  ]) {
    testWidgets('the missions begin with "$about" '
        '($exercisesDone, $hasWonMission)', (tester) async {
      begin();
      await open(
        tester,
        missionsHome(
          exercisesDone: exercisesDone,
          hasWonMission: hasWonMission,
          start: start,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(about), findsOneWidget);
    });
  }

  testWidgets('a mission is begun, resumed or begun again', (tester) async {
    begin();
    final calls = <String>[];
    await open(
      tester,
      MissionsPage(
        title: 'Übungen',
        intro: 'Los',
        groups: [
          MissionGroup(
            title: 'Basis',
            about: 'Zum Anfang',
            missions: [
              mission('A', calls, isDone: true),
              mission('B', calls, running: 'Runde 5'),
            ],
          ),
        ],
      ),
    );
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('Begonnen: Runde 5'), findsOneWidget);
    await tap(tester, find.text('A'));
    expect(find.text('Mission A'), findsOneWidget);
    expect(find.text('Auftrag A'), findsOneWidget);
    expect(find.text('Was geschah'), findsOneWidget);
    expect(find.text('Schwierigkeit'), findsNothing);
    await tap(tester, find.text('Beginnen'));
    await tap(tester, find.text('B'));
    await tap(tester, find.text('Weiterspielen · Runde 5'));
    // What was begun is not lost by mistake.
    for (final answer in ['Abbrechen', 'Neu beginnen']) {
      await tap(tester, find.text('B'));
      await tap(tester, find.text('Neu beginnen'));
      await tap(tester, find.text(answer).last);
    }
    expect(calls, ['start A 0', 'resume B', 'start B 0']);
  });

  testWidgets('missions can have stars, levels and a lock', (tester) async {
    begin();
    final calls = <String>[];
    await open(
      tester,
      MissionsPage(
        title: 'Feldzug',
        header: const [Text('Karte')],
        footer: 'Hinweis',
        groups: [
          MissionGroup(
            missions: [
              mission(
                'A',
                calls,
                isDone: true,
                hasStars: true,
                levels: const [
                  (name: 'Leicht', limit: null),
                  (name: 'Schwer', limit: 'In 9 Runden'),
                ],
              ),
              mission('B', calls, locked: 'Erst A gewinnen'),
            ],
          ),
        ],
      ),
    );
    expect(find.text('Karte'), findsOneWidget);
    expect(find.text('Hinweis'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('1 von 2 Sternen')), findsOneWidget);
    await tap(tester, find.text('B'));
    expect(find.byType(MissionSheet), findsNothing);
    await tap(tester, find.text('A'));
    expect(find.text('In 9 Runden'), findsNothing);
    await tap(tester, find.text('Schwer'));
    expect(find.text('In 9 Runden'), findsOneWidget);
    await tap(tester, find.text('Beginnen'));
    expect(calls, ['start A 1']);
  });

  testWidgets('a long hint fits into its place', (tester) async {
    begin();
    var read = false;
    await open(
      tester,
      SizedBox(
        height: 90,
        child: HintCard('Wort ' * 200, onDone: () => read = true),
      ),
    );
    await tester.tap(find.byTooltip('Verstanden'));
    expect(read, isTrue);
  });

  group('tickets', () {
    test('are kept, newest first and only once', () async {
      begin();
      await store.add(OnlineTicket(public, 'a', names: const ['Anna']));
      await store.add(OnlineTicket(public, 'b'));
      await store.add(OnlineTicket(public, 'a', names: const ['Anna', 'Ben']));
      await store.rename('b', ['Cleo']);
      final tickets = await TicketStore(storage, usualServer: public).tickets();
      expect(
        [for (final t in tickets) (t.ticket, t.names.join())],
        [('a', 'AnnaBen'), ('b', 'Cleo')],
      );
      await store.remove('a');
      expect((await store.tickets()).single.ticket, 'b');
    });

    test('are not replaced if they could not be read', () async {
      begin();
      final broken = BrokenStorage();
      final store = TicketStore(broken, usualServer: public);
      await store.add(OnlineTicket(public, 'a'));
      final before = {...broken.values};
      broken.isBroken = true;
      await expectLater(store.add(OnlineTicket(public, 'b')), throwsStateError);
      expect(broken.values, before);
      // And the next one works again.
      broken.isBroken = false;
      await store.add(OnlineTicket(public, 'c'));
      expect(await store.tickets(), hasLength(2));
    });
  });

  group('a backup', () {
    Backup of(TicketStore store) =>
        Backup(game: 'test', parts: store.backupParts);

    test('adds only what is missing', () async {
      begin();
      await store.add(OnlineTicket(public, 'a', names: const ['Anna']));
      await store.remember(public, 'Anna');
      final text = await of(store).write();
      expect(jsonDecode(text), containsPair('test', 1));
      expect(await of(store).read(text), 0);

      final other = TicketStore(MemoryStorage(), usualServer: public);
      await other.add(OnlineTicket(public, 'b'));
      expect(await of(other).read(text), 1);
      expect([for (final t in await other.tickets()) t.ticket], ['b', 'a']);
      expect(await other.lastName(), 'Anna');
    });

    test('of another game or with nonsense does no harm', () async {
      begin();
      for (final text in ['', '[]', '{}', '{"other":1}', '{"test":2}']) {
        expect(of(store).read(text), throwsFormatException, reason: text);
      }
      final count = await of(store).read(
        jsonEncode({
          'test': 1,
          'name': 7,
          'tickets': [
            1,
            {'ticket': 'x'},
            {'server': 'javascript:x', 'ticket': 'x', 'names': <String>[]},
            {
              'server': '$public',
              'ticket': 'x',
              'names': [1],
            },
          ],
        }),
      );
      expect(count, 0);
      expect(await store.tickets(), isEmpty);
    });

    testWidgets('is saved after a warning and read again', (tester) async {
      begin();
      final save = saveTextFile, openFile = openTextFile;
      addTearDown(() {
        saveTextFile = save;
        openTextFile = openFile;
      });
      String? name, file;
      saveTextFile = (called, text) async {
        name = called;
        file = text;
        return true;
      };
      final context = await open(tester, const SizedBox());
      await store.add(OnlineTicket(public, 'a'));
      of(store).save(context, isSecret: true).ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect(file, isNull);
      if (!context.mounted) fail('The page is gone');
      of(store).save(context, isSecret: true).ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Spiele sichern'));
      await tester.pumpAndSettle();
      expect(find.text('Gesichert'), findsOneWidget);
      expect(name, matches(r'^test-\d{4}-\d\d-\d\d\.json$'));

      await store.remove('a');
      openTextFile = () async => file;
      if (!context.mounted) fail('The page is gone');
      await of(store).restore(context);
      await tester.pumpAndSettle();
      expect(find.text('1 Spiel übernommen.'), findsOneWidget);
      openTextFile = () async => 'nonsense';
      if (!context.mounted) fail('The page is gone');
      await of(store).restore(context);
      await tester.pumpAndSettle();
      expect(find.text('Das ist keine lesbare Sicherung.'), findsOneWidget);
    });
  });

  group('the start page', () {
    PlayMenu menu() => PlayMenu(onNew: () {}, onMissions: () {});

    Widget games() => SingleChildScrollView(
      child: OnlineGames<Map<String, dynamic>, FrameApi>(
        store: store,
        ask: (api, tickets) async => [
          for (final g
              in (await api.post('status', {'tickets': tickets}))['games']
                  as List)
            g as Map<String, dynamic>?,
        ],
        describe: (_, info) => OnlineEntry(
          names: [info['name'] as String],
          status: 'läuft',
          needsMe: info['mine'] == true,
          isOver: info['over'] == true,
        ),
        game: (t) =>
            Scaffold(appBar: AppBar(title: Text('Partie ${t.ticket}'))),
        ways: (_) => OnlineWays(
          store: store,
          ways: [
            OnlineWay(
              Icons.add,
              'Erstellen',
              'Neu',
              (show) => show(
                Builder(
                  builder: (context) => TextButton(
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      await store.add(OnlineTicket(public, 'new'));
                      navigator.pop();
                    },
                    child: const Text('Fertig'),
                  ),
                ),
              ),
            ),
          ],
        ),
        menu: menu(),
      ),
    );

    testWidgets('shows first who waits for the player', (tester) async {
      begin();
      await store.add(OnlineTicket(public, 'mine'));
      await store.add(OnlineTicket(public, 'other'));
      await store.add(OnlineTicket(public, 'gone', names: const ['Alt']));
      await open(
        tester,
        games(),
        status: {
          'mine': {'name': 'Anna', 'mine': true},
          'other': {'name': 'Ben'},
        },
      );
      double y(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(y('Anna'), lessThan(y('Missionen')));
      expect(y('Missionen'), lessThan(y('Ben')));
      expect(find.text('Nicht mehr auf dem Server'), findsOneWidget);

      // Only a game that could go on is asked about.
      Finder bin(String name) => find.descendant(
        of: find.widgetWithText(Card, name),
        matching: find.byIcon(Icons.delete_outline),
      );
      await tester.tap(bin('Alt'));
      await tester.pumpAndSettle();
      expect(find.text('Alt'), findsNothing);
      await tester.tap(bin('Ben'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect(await store.tickets(), hasLength(2));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('says if a server does not answer', (tester) async {
      begin();
      await store.add(OnlineTicket(public, 'a', names: const ['Anna']));
      await open(tester, games());
      expect(find.text('Der Server ist nicht erreichbar.'), findsOneWidget);
      expect(find.text('Anna'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('is where a new online game leads back to', (tester) async {
      begin();
      await open(tester, games(), status: const {});
      await tester.tap(find.text('Online spielen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Erstellen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fertig'));
      await tester.pumpAndSettle();
      expect(find.text('Erstellen'), findsNothing);
      expect(find.text('Online spielen'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('asks before a saved game is deleted', (tester) async {
      begin();
      var deleted = 0;
      await open(
        tester,
        SavedGames([
          SavedGame(
            title: 'Eins',
            details: const ['Basis'],
            progress: 'Runde 3',
            savedAt: DateTime(2027),
            onOpen: () {},
            onDelete: () => deleted++,
          ),
        ]),
      );
      for (final answer in ['Abbrechen', 'Löschen']) {
        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pumpAndSettle();
        await tester.tap(find.text(answer));
        await tester.pumpAndSettle();
      }
      expect(deleted, 1);
    });

    testWidgets('fits on small phones', (tester) async {
      begin();
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 480);
      addTearDown(tester.view.reset);
      await open(
        tester,
        StartPage(
          banner: const TitleBanner(
            title: 'Ein sehr langer Name',
            style: TextStyle(fontSize: 60),
            version: '1.2.3',
            picture: ColoredBox(color: Colors.black),
            leading: Icon(Icons.menu_book),
          ),
          play: PlayMenu(
            onNew: () {},
            last: SavedGame(
              title: 'Anna, Computer mit einem ziemlich langen Namen',
              progress: 'Runde 5',
              savedAt: DateTime(2027),
              onOpen: () {},
              onDelete: () {},
            ),
            onMissions: () {},
            isNew: true,
            others: [(Icons.bolt, 'Noch eine Spielart', () {})],
          ),
          awards: AwardStrip(const [], onTap: () {}),
          saved: const SavedGames([]),
          links: PageLinks([(Icons.settings, 'Einstellungen', () {})]),
        ),
      );
      expect(find.text('EIN SEHR LANGER NAME'), findsOneWidget);
      expect(find.text('Weiterspielen'), findsOneWidget);
      // The same order in all games.
      final tops = [
        for (final part in [PlayButtons, MenuButton, AwardStrip, SavedGames])
          tester.getTopLeft(find.byType(part, skipOffstage: false).first).dy,
      ];
      expect(tops, [...tops]..sort());
    });
  });

  testWidgets('the manual begins with the chapter asked for', (tester) async {
    begin();
    await open(
      tester,
      ManualPage(
        children: [
          for (var i = 0; i < 40; i++)
            ManualChapter(
              icon: Icons.flag,
              title: 'Kapitel $i',
              text: 'Text $i',
              startsHere: i == 30,
            ),
        ],
      ),
    );
    expect(find.text('Text 30').hitTestable(), findsOneWidget);
    expect(find.text('Text 29'), findsNothing);
  });
}
