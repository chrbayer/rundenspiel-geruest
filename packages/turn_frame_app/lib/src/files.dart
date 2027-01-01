import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('turn_frame/files');
const _types = [
  XTypeGroup(
    label: 'JSON',
    extensions: ['json'],
    mimeTypes: ['application/json', 'application/octet-stream', 'text/plain'],
  ),
];

/// Lets the player choose where to keep [text]. False if they go back.
/// Tests replace these.
Future<bool> Function(String name, String text) saveTextFile = _save;

/// Lets the player choose a file, null if they go back.
Future<String?> Function() openTextFile = _open;

Future<bool> _save(String name, String text) async {
  final data = utf8.encode(text);
  // There, `file_selector` can only open files.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return await _channel.invokeMethod<bool>('save', {
          'name': name,
          'data': data,
        }) ??
        false;
  }
  final file = XFile.fromData(data, mimeType: 'application/json', name: name);
  // Browsers put it where all downloads go.
  if (kIsWeb) {
    await file.saveTo(name);
    return true;
  }
  final place = await getSaveLocation(
    suggestedName: name,
    acceptedTypeGroups: _types,
  );
  if (place == null) return false;
  await file.saveTo(place.path);
  return true;
}

Future<String?> _open() async {
  final file = await openFile(acceptedTypeGroups: _types);
  if (file == null) return null;
  // Far more than any backup; a video would only fill the memory.
  if (await file.length() > 100 << 20) throw const FormatException('Too large');
  return utf8.decode(await file.readAsBytes());
}
