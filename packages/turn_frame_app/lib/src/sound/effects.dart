import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/frame_localizations.dart';
import '../settings.dart';

/// Short sounds: the files `assets/sounds/<name>.wav` of the game. Silent
/// until [start] was called, so tests need no sound card.
class SoundEffects {
  SoundEffects(this.settings, {required this.on, required this.level});

  final Settings settings;

  /// The switch for everything that can be heard.
  final Toggle on;
  final Level level;

  /// What actually plays, with a volume up to 1; null for silence.
  void Function(String name, double volume)? output;
  final Map<String, AudioPlayer> _players = {};

  Future<void> start() async {
    output = (name, volume) => unawaited(_play(name, volume));
    try {
      // Music of other apps goes on.
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
    } on Object catch (e) {
      debugPrint('Sound setup failed: $e');
    }
  }

  /// With less [loudness], it is softer than the player has chosen.
  void play(String name, {double loudness = 1}) {
    if (!settings[on]) return;
    // Ears judge in ratios, so half way down is much less than half.
    final chosen = settings.level(level);
    output?.call(name, chosen * chosen * loudness);
  }

  /// Ends a sound early if it still plays, such as the tune for a victory.
  void stop(String name) => unawaited(
    _players[name]?.stop().catchError(
      (Object e) => debugPrint('Sound $name does not stop: $e'),
    ),
  );

  /// A device without working sound must never disturb the game.
  Future<void> _play(String name, double volume) async {
    try {
      var player = _players[name];
      if (player == null) {
        player = _players[name] = AudioPlayer();
        await player.setPlayerMode(PlayerMode.lowLatency);
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSource(AssetSource('sounds/$name.wav'));
      } else {
        await player.stop();
      }
      await player.setVolume(volume);
      await player.resume();
    } on Object catch (e) {
      debugPrint('Sound $name failed: $e');
    }
  }
}

/// Switches all sounds off and on with one tap, and below that only the music.
class SoundButton extends StatelessWidget {
  const SoundButton(
    this.settings,
    this.on, {
    super.key,
    this.music,
    this.color,
  });

  final Settings settings;

  /// The switch for everything that can be heard.
  final Toggle on;

  /// The switch for the music; without it there is only one button.
  final Toggle? music;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) {
      final l = FrameLocalizations.of(context);
      final sound = settings[on];
      final all = IconButton(
        icon: Icon(sound ? Icons.volume_up : Icons.volume_off),
        color: color,
        tooltip: sound ? l.soundOff : l.soundOn,
        onPressed: () => settings.toggle(on),
      );
      final music = this.music;
      if (music == null) return all;
      final plays = sound && settings[music];
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          all,
          IconButton(
            icon: Icon(plays ? Icons.music_note : Icons.music_off),
            color: color,
            disabledColor: color?.withValues(alpha: 0.4),
            tooltip: plays ? l.musicOff : l.musicOn,
            // Without any sound it would change nothing that can be heard.
            onPressed: sound ? () => settings.toggle(music) : null,
          ),
        ],
      );
    },
  );
}
