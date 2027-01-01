// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'frame_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class FrameLocalizationsEn extends FrameLocalizations {
  FrameLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get copyLink => 'Copy link';

  @override
  String get share => 'Share';

  @override
  String get copied => 'Copied';

  @override
  String get ticketWarning =>
      'Whoever has this link plays this place. Only give it to the person it belongs to.';

  @override
  String get legal => 'Legal notice and privacy';

  @override
  String get legalNone => 'This server does not name an operator.';

  @override
  String legalServer(String host) {
    return 'As stated by $host';
  }

  @override
  String get retry => 'Try again';

  @override
  String get unreachable => 'The server cannot be reached.';

  @override
  String get server => 'Server';

  @override
  String get serverHint => 'e.g. games.example.org or 192.168.1.10:8080';

  @override
  String get serverInvalid => 'Please enter the address of a server.';

  @override
  String get serverPublic => 'Public server';

  @override
  String get serverChange => 'Change';

  @override
  String get serverOwnHint =>
      'You can also run a server of your own and enter it here.';

  @override
  String get serverUsual => 'Back to the usual server';

  @override
  String get yourName => 'Your name';

  @override
  String get nameMissing => 'Please enter a name.';

  @override
  String get newGame => 'New game';

  @override
  String get resumeGame => 'Continue';

  @override
  String get savedGames => 'Saved games';

  @override
  String get noSavedGames => 'No games yet.';

  @override
  String get delete => 'Delete';

  @override
  String get deleteGame => 'Delete game';

  @override
  String get deleteGameQuestion => 'Delete this game for good?';

  @override
  String get playOnline => 'Play online';

  @override
  String get online => 'Online';

  @override
  String get refresh => 'Refresh';

  @override
  String get removeGame => 'Remove from list';

  @override
  String get removeGameQuestion =>
      'Without the link to your place you cannot return to this game.';

  @override
  String get remove => 'Remove';

  @override
  String get connecting => 'Connecting …';

  @override
  String get statusGone => 'No longer on the server';

  @override
  String get manual => 'Manual';

  @override
  String get settings => 'Settings';

  @override
  String get licenses => 'Licenses';

  @override
  String get backUp => 'Back up games';

  @override
  String get backUpWarning =>
      'The file contains your saved games and your places in online games. Whoever has it can play instead of you. Do not share it.';

  @override
  String get backUpDone => 'Backed up';

  @override
  String get backUpFailed => 'The backup could not be saved.';

  @override
  String get restore => 'Restore backup';

  @override
  String restored(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n games taken over.',
      one: '1 game taken over.',
      zero: 'Everything was here already.',
    );
    return '$_temp0';
  }

  @override
  String get restoreFailed => 'This is not a readable backup.';

  @override
  String get awards => 'Awards';

  @override
  String awardsCount(int n, int all) {
    return '$n of $all reached';
  }

  @override
  String get awardReached => 'Reached';

  @override
  String get awardOpen => 'Still open';

  @override
  String newAwards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'New awards',
      one: 'New award',
    );
    return '$_temp0';
  }

  @override
  String get missions => 'Missions';

  @override
  String get missionsNew => 'New here? The exercises show you the game.';

  @override
  String get exercises => 'Exercises';

  @override
  String get campaigns => 'Campaigns';

  @override
  String missionsDone(int n, int all) {
    return '$n of $all completed';
  }

  @override
  String get missionDone => 'Done';

  @override
  String missionRunning(String state) {
    return 'Begun: $state';
  }

  @override
  String missionStars(int n, int all) {
    return '$n of $all stars';
  }

  @override
  String get missionLevel => 'Difficulty';

  @override
  String get begin => 'Begin';

  @override
  String get beginAgain => 'Start again';

  @override
  String get beginAgainQuestion =>
      'What you have played here so far will be lost.';

  @override
  String get gotIt => 'Got it';

  @override
  String get soundOn => 'Sound on';

  @override
  String get soundOff => 'Sound off';

  @override
  String get musicOn => 'Music on';

  @override
  String get musicOff => 'Music off';

  @override
  String get statistics => 'Statistics';

  @override
  String get alerts => 'Notify me about online games';

  @override
  String get alertsWhat =>
      'When it is your turn, somebody joins your game or it starts.';

  @override
  String get alertsBlocked => 'Blocked for this app in the Android settings.';

  @override
  String get alertsPolling =>
      'Checks about every 15 minutes, less often while the device is idle. An app like ntfy makes it immediate.';

  @override
  String alertsPush(String app) {
    return 'Immediately through $app.';
  }

  @override
  String get look => 'Appearance';

  @override
  String get lookSystem => 'System';

  @override
  String get lookLight => 'Light';

  @override
  String get lookDark => 'Dark';

  @override
  String get finished => 'Finished';

  @override
  String get career => 'Career';

  @override
  String get careerTitle => 'Your achievements';

  @override
  String get careerEmpty =>
      'No game has ended yet. As soon as one does, it shows up here.';

  @override
  String careerTotal(int won, int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      won,
      locale: localeName,
      other: '$won victories',
      one: '1 victory',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '$lost defeats',
      one: '1 defeat',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String careerScore(int won, int lost) {
    return '$won won, $lost lost';
  }

  @override
  String get scan => 'Scan QR code';

  @override
  String get scanDenied =>
      'Without the camera, use the code or link. You can allow it in the Android settings.';
}
