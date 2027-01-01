import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:turn_frame_app/testing.dart';
import 'package:turn_frame_app/turn_frame_app.dart';

const all = Toggle('sound'), musicOn = Toggle('music'), mapOn = Toggle('map');
const musicLevel = Level('music.level'), mapLevel = Level('map.level');
const title = Track('title', on: musicOn, level: musicLevel);
const sea = Track('sea', on: mapOn, level: mapLevel);
const land = Track('land', on: mapOn, level: mapLevel);

class _Output implements MusicOutput {
  final log = <String>[];
  final volumes = <Track, double>{};
  bool others = false, fails = false;

  @override
  Future<void> play(Track track) async {
    if (fails) throw StateError('no sound card');
    log.add('play ${track.name}');
  }

  @override
  Future<void> stop(Track track) async {
    log.add('stop ${track.name} ${volumes.remove(track)}');
  }

  @override
  Future<void> setVolume(Track track, double volume) async =>
      volumes[track] = volume;
  @override
  Future<void> pause() async => log.add('pause');
  @override
  Future<void> resume() async => log.add('resume');
  @override
  Future<bool> othersPlay() async => others;
}

void main() {
  late Settings settings;
  late Music music;
  late _Output out;
  setUp(() {
    settings = Settings(
      MemoryStorage(),
      const [all, musicOn, mapOn],
      levels: const [musicLevel, mapLevel],
    );
    music = Music(
      settings,
      on: all,
      tracks: const [title, sea, land],
      title: title,
    );
    out = _Output();
  });
  tearDown(() => music.dispose());

  Future<void> fade(WidgetTester t) async {
    for (var i = 0; i < 80; i++) {
      await t.pump(const Duration(milliseconds: 40));
    }
  }

  testWidgets('the title gives way to the map as loud as before', (t) async {
    await music.start(out);
    await t.pump(const Duration(milliseconds: 80));
    expect(out.volumes[title], lessThan(0.3));
    await fade(t);
    expect(out.volumes, {title: 1});
    music.enterMap(1);
    await fade(t);
    expect(out.volumes, {title: 1});
    music.showScene(1, {sea: 0.5, land: 0.5});
    for (var i = 0; i < 70; i++) {
      await t.pump(const Duration(milliseconds: 40));
      expect(
        out.volumes.values.fold(0.0, (sum, v) => sum + v * v),
        closeTo(1, 1e-6),
      );
    }
    expect(out.volumes.keys, {sea, land});
    final before = out.log.length;
    music.showScene(1, {sea: 0.49, land: 0.51});
    await fade(t);
    expect(out.log, hasLength(before));
    music.showScene(1, const {});
    await fade(t);
    expect(out.volumes, isEmpty);
    music.leaveMap(1);
    await fade(t);
    expect(out.volumes, {title: 1});
  });

  testWidgets('a game without a title is silent outside the map', (t) async {
    final other = Music(settings, on: all, tracks: const [sea], title: title);
    addTearDown(other.dispose);
    expect(other.has(title), isFalse);
    await other.start(out);
    await fade(t);
    expect(out.log, isEmpty);
    other
      ..enterMap(1)
      ..showScene(1, {sea: 1, land: 1});
    await fade(t);
    expect(out.volumes, {sea: 1});
  });

  testWidgets('is softer while somebody reads', (t) async {
    await music.start(out);
    await fade(t);
    music.beginReading();
    await fade(t);
    expect(out.volumes[title], closeTo(0.5, 0.01));
    music.endReading();
    await fade(t);
    expect(out.log, ['play title']);
  });

  testWidgets('follows switches and sliders at once', (t) async {
    await music.start(out);
    await fade(t);
    settings.setLevel(musicLevel, 0.5);
    await t.pump();
    expect(out.volumes, {title: 0.25});
    settings.setLevel(musicLevel, 1);
    await t.pump();
    settings.toggle(musicOn);
    await t.pump();
    expect(out.log.last, 'stop title 1.0');
    settings.toggle(musicOn);
    await fade(t);
    music
      ..enterMap(1)
      ..showScene(1, {land: 1});
    await fade(t);
    settings.toggle(mapOn);
    await fade(t);
    expect(out.volumes, isEmpty);
    settings
      ..toggle(mapOn)
      ..toggle(all);
    await fade(t);
    expect(out.volumes, isEmpty);
    settings.toggle(all);
    await fade(t);
    expect(out.volumes, {land: 1});
  });

  testWidgets('pauses in the background', (t) async {
    await music.start(out);
    await fade(t);
    music.didChangeAppLifecycleState(AppLifecycleState.hidden);
    await fade(t);
    music.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await fade(t);
    expect(out.log, ['play title', 'pause', 'resume']);
  });

  testWidgets('other apps and broken devices are left alone', (t) async {
    out.others = true;
    await music.start(out);
    await fade(t);
    await t.pump(const Duration(seconds: 4));
    expect(out.log, isEmpty);
    out
      ..others = false
      ..fails = true;
    music.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await fade(t);
    expect(out.log, isEmpty);
    expect(t.takeException(), isNull);
  });

  test('effects are as loud as wanted', () async {
    final heard = <(String, double)>[];
    final effects = SoundEffects(settings, on: all, level: mapLevel)
      ..play('silent')
      ..output = (name, volume) => heard.add((name, volume));
    settings.setLevel(mapLevel, 0.5);
    effects.play('shot', loudness: 0.5);
    settings.toggle(all);
    effects.play('shot');
    expect(heard, [('shot', 0.125)]);
  });

  test('levels are kept, and nonsense is not', () async {
    final storage = MemoryStorage()..values[musicLevel.key] = 'NaN';
    Settings open() =>
        Settings(storage, const [], levels: const [musicLevel, mapLevel]);
    final first = open();
    await first.ready;
    expect(first.level(musicLevel), 1);
    first.setLevel(mapLevel, 0.3);
    final second = open();
    await second.ready;
    expect(second.level(mapLevel), 0.3);
  });

  testWidgets('the music has a button of its own', (t) async {
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: FrameLocalizations.localizationsDelegates,
        home: Scaffold(body: SoundButton(settings, all, music: musicOn)),
      ),
    );
    await t.tap(find.byIcon(Icons.music_note));
    await t.pump();
    expect((settings[all], settings[musicOn]), (true, false));
    await t.tap(find.byIcon(Icons.music_off));
    await t.pump();
    expect(settings[musicOn], true);
    // Without sound it can't be used, but what was chosen stays.
    await t.tap(find.byIcon(Icons.volume_up));
    await t.pump();
    await t.tap(find.byIcon(Icons.music_off));
    await t.pump();
    expect((settings[all], settings[musicOn]), (false, true));
  });

  for (final size in const [Size(360, 640), Size(800, 360), Size(1280, 720)]) {
    testWidgets('the end and its numbers fit on $size', (t) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(t.view.reset);
      Widget app(Widget home) => MaterialApp(
        localizationsDelegates: FrameLocalizations.localizationsDelegates,
        locale: const Locale('de'),
        supportedLocales: FrameLocalizations.supportedLocales,
        home: home,
      );
      const curves = [
        Graph('Anna', Colors.blue, [1, 2, 5]),
        Graph('Ben', Colors.red, [1, 0]),
        Graph('Cleo', Colors.green, []),
      ];
      var again = 0;
      await t.pumpWidget(
        app(
          ResultPage(
            picture: const ColoredBox(color: Colors.black),
            title: 'Sieg',
            text: 'Gewonnen',
            actions: [(Icons.replay, 'Noch einmal', () => again++)],
            links: [('Karte', () {})],
            children: const [CurveChart(curves, label: 'Sterne', mark: 2)],
          ),
        ),
      );
      await t.ensureVisible(find.text('Noch einmal'));
      await t.tap(find.text('Noch einmal'));
      expect(again, 1);
      await t.pumpWidget(
        app(
          const StatsPage(
            charts: [('Sterne', curves), ('Schiffe', curves)],
            players: [
              (
                name: 'Anna',
                color: Colors.blue,
                groups: [
                  (title: 'Sterne', lines: [('Erobert', '12')]),
                ],
              ),
              (
                name: 'Ben',
                color: Colors.red,
                groups: [
                  (title: 'Sterne', lines: [('Erobert', '7')]),
                ],
              ),
            ],
          ),
        ),
      );
      await t.tap(find.text('Schiffe'));
      await t.pump();
      await t.scrollUntilVisible(
        find.text('12'),
        50,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(find.widgetWithText(ChoiceChip, 'Ben'));
      await t.tap(find.widgetWithText(ChoiceChip, 'Ben'));
      await t.pump();
      await t.scrollUntilVisible(
        find.text('7'),
        50,
        scrollable: find.byType(Scrollable).first,
      );
    });
  }
}
