import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../l10n/frame_localizations.dart';
import 'dialogs.dart';
import 'files.dart';

/// Something that belongs into a backup.
class BackupPart {
  const BackupPart(this.key, {required this.export, required this.import});

  /// Its name in the file, which must never change.
  final String key;
  final Future<Object?> Function() export;

  /// Adds what is not here yet and returns the number of games that were
  /// taken over. The data may have been changed by anybody.
  final Future<int> Function(Object? data) import;
}

/// Everything of this device as one text.
class Backup {
  const Backup({required this.game, this.version = 1, required this.parts});

  /// Tells backups of different games apart. In small letters, as it is also
  /// part of the file name.
  final String game;
  final int version;

  /// Taken over in this order.
  final List<BackupPart> parts;

  Future<String> write() async => jsonEncode({
    game: version,
    for (final part in parts) part.key: await part.export(),
  });

  /// Adds the contents to what is here. Returns the number of games that were
  /// taken over. Throws a [FormatException] if [text] is no such backup.
  Future<int> read(String text) async {
    final Object? data = jsonDecode(text);
    if (data is! Map<String, dynamic> || data[game] != version) {
      throw const FormatException('Not a backup');
    }
    var count = 0;
    for (final part in parts) {
      if (data[part.key] case final content?) {
        count += await part.import(content);
      }
    }
    return count;
  }

  /// Lets the player save it, after a warning if it [isSecret].
  Future<void> save(BuildContext context, {required bool isSecret}) async {
    final l = FrameLocalizations.of(context);
    if (isSecret) {
      final sure = await confirm(
        context,
        title: l.backUp,
        text: l.backUpWarning,
        action: l.backUp,
      );
      if (!sure) return;
    }
    try {
      final text = await write();
      final day = DateTime.now().toIso8601String().substring(0, 10);
      final saved = await saveTextFile('$game-$day.json', text);
      if (saved && context.mounted) showMessage(context, l.backUpDone);
    } on Object catch (e) {
      debugPrint('Backup: $e');
      if (context.mounted) showMessage(context, l.backUpFailed);
    }
  }

  /// Lets the player choose a file and reads it.
  Future<void> restore(BuildContext context) async {
    final l = FrameLocalizations.of(context);
    try {
      final text = await openTextFile();
      if (text == null) return;
      final count = await read(text);
      if (context.mounted) showMessage(context, l.restored(count));
    } on Object catch (e) {
      debugPrint('Backup: $e');
      if (context.mounted) showMessage(context, l.restoreFailed);
    }
  }
}

/// The objects in a list from a backup. Everything else is left out.
List<Map<String, dynamic>> objectsIn(Object? data) => switch (data) {
  final List<dynamic> l => l.whereType<Map<String, dynamic>>().toList(),
  _ => const [],
};
