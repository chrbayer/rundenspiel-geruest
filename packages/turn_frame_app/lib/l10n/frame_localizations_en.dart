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
}
