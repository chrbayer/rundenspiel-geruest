// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'frame_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class FrameLocalizationsDe extends FrameLocalizations {
  FrameLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get copyLink => 'Link kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get ticketWarning =>
      'Wer diesen Link hat, spielt diesen Platz. Gib ihn nur an die Person weiter, der er gehört.';

  @override
  String get legal => 'Impressum und Datenschutz';

  @override
  String get legalNone => 'Dieser Server nennt keinen Betreiber.';

  @override
  String legalServer(String host) {
    return 'Angaben von $host';
  }

  @override
  String get retry => 'Noch einmal versuchen';

  @override
  String get unreachable => 'Der Server ist nicht erreichbar.';

  @override
  String get server => 'Server';

  @override
  String get serverHint => 'z. B. spiele.example.org oder 192.168.1.10:8080';

  @override
  String get serverInvalid => 'Bitte die Adresse eines Servers eingeben.';

  @override
  String get serverPublic => 'Öffentlicher Server';

  @override
  String get serverChange => 'Ändern';

  @override
  String get serverOwnHint =>
      'Du kannst auch einen eigenen Server betreiben und hier eintragen.';

  @override
  String get serverUsual => 'Zurück zum üblichen Server';

  @override
  String get yourName => 'Dein Name';

  @override
  String get nameMissing => 'Bitte einen Namen eingeben.';
}
