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
  String get share => 'Teilen';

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

  @override
  String get newGame => 'Neues Spiel';

  @override
  String get resumeGame => 'Weiterspielen';

  @override
  String get savedGames => 'Gespeicherte Spiele';

  @override
  String get noSavedGames => 'Noch keine Spiele.';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteGame => 'Spiel löschen';

  @override
  String get deleteGameQuestion => 'Dieses Spiel endgültig löschen?';

  @override
  String get playOnline => 'Online spielen';

  @override
  String get online => 'Online';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get removeGame => 'Aus der Liste entfernen';

  @override
  String get removeGameQuestion =>
      'Ohne den Link zu deinem Platz kommst du nicht mehr in dieses Spiel.';

  @override
  String get remove => 'Entfernen';

  @override
  String get connecting => 'Verbinde …';

  @override
  String get statusGone => 'Nicht mehr auf dem Server';

  @override
  String get manual => 'Anleitung';

  @override
  String get settings => 'Einstellungen';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get backUp => 'Spiele sichern';

  @override
  String get backUpWarning =>
      'Die Datei enthält deine gespeicherten Spiele und die Plätze deiner Online-Spiele. Wer sie hat, kann an deiner Stelle spielen. Gib sie nicht weiter.';

  @override
  String get backUpDone => 'Gesichert';

  @override
  String get backUpFailed => 'Die Sicherung konnte nicht gespeichert werden.';

  @override
  String get restore => 'Sicherung einlesen';

  @override
  String restored(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Spiele übernommen.',
      one: '1 Spiel übernommen.',
      zero: 'Alles war schon da.',
    );
    return '$_temp0';
  }

  @override
  String get restoreFailed => 'Das ist keine lesbare Sicherung.';

  @override
  String get awards => 'Erfolge';

  @override
  String awardsCount(int n, int all) {
    return '$n von $all erreicht';
  }

  @override
  String get awardReached => 'Erreicht';

  @override
  String get awardOpen => 'Noch offen';

  @override
  String newAwards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Neue Erfolge',
      one: 'Neuer Erfolg',
    );
    return '$_temp0';
  }

  @override
  String get missions => 'Missionen';

  @override
  String get missionsNew => 'Neu hier? Die Übungen zeigen dir das Spiel.';

  @override
  String get exercises => 'Übungen';

  @override
  String get campaigns => 'Kampagnen';

  @override
  String missionsDone(int n, int all) {
    return '$n von $all geschafft';
  }

  @override
  String get missionDone => 'Geschafft';

  @override
  String missionRunning(String state) {
    return 'Begonnen: $state';
  }

  @override
  String missionStars(int n, int all) {
    return '$n von $all Sternen';
  }

  @override
  String get missionLevel => 'Schwierigkeit';

  @override
  String get begin => 'Beginnen';

  @override
  String get beginAgain => 'Neu beginnen';

  @override
  String get beginAgainQuestion =>
      'Was du hier schon gespielt hast, geht dabei verloren.';

  @override
  String get gotIt => 'Verstanden';

  @override
  String get soundOn => 'Ton einschalten';

  @override
  String get soundOff => 'Ton ausschalten';

  @override
  String get musicOn => 'Musik einschalten';

  @override
  String get musicOff => 'Musik ausschalten';

  @override
  String get statistics => 'Statistik';

  @override
  String get alerts => 'Über Online-Spiele benachrichtigen';

  @override
  String get alertsWhat =>
      'Wenn du dran bist, jemand deinem Spiel beitritt oder es beginnt.';

  @override
  String get alertsBlocked =>
      'In den Android-Einstellungen für diese App gesperrt.';

  @override
  String get alertsPolling =>
      'Prüft etwa alle 15 Minuten, bei ruhendem Gerät seltener. Sofort geht es mit einer App wie ntfy.';

  @override
  String alertsPush(String app) {
    return 'Sofort über $app.';
  }

  @override
  String get look => 'Aussehen';

  @override
  String get lookSystem => 'System';

  @override
  String get lookLight => 'Hell';

  @override
  String get lookDark => 'Dunkel';

  @override
  String get finished => 'Beendet';

  @override
  String get career => 'Bilanz';

  @override
  String get careerTitle => 'Deine Erfolge';

  @override
  String get careerEmpty =>
      'Noch ist kein Spiel beendet. Sobald eines zu Ende ist, steht es hier.';

  @override
  String careerTotal(int won, int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      won,
      locale: localeName,
      other: '$won Siege',
      one: '1 Sieg',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '$lost Niederlagen',
      one: '1 Niederlage',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String careerScore(int won, int lost) {
    return '$won gewonnen, $lost verloren';
  }

  @override
  String get scan => 'QR-Code scannen';

  @override
  String get scanDenied =>
      'Ohne Kamera geht es mit Code oder Link. Erlauben kannst du sie in den Android-Einstellungen.';
}
