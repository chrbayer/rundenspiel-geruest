import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'frame_localizations_de.dart';
import 'frame_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of FrameLocalizations
/// returned by `FrameLocalizations.of(context)`.
///
/// Applications need to include `FrameLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/frame_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: FrameLocalizations.localizationsDelegates,
///   supportedLocales: FrameLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the FrameLocalizations.supportedLocales
/// property.
abstract class FrameLocalizations {
  FrameLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static FrameLocalizations of(BuildContext context) {
    return Localizations.of<FrameLocalizations>(context, FrameLocalizations)!;
  }

  static const LocalizationsDelegate<FrameLocalizations> delegate =
      _FrameLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @ticketWarning.
  ///
  /// In en, this message translates to:
  /// **'Whoever has this link plays this place. Only give it to the person it belongs to.'**
  String get ticketWarning;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal notice and privacy'**
  String get legal;

  /// No description provided for @legalNone.
  ///
  /// In en, this message translates to:
  /// **'This server does not name an operator.'**
  String get legalNone;

  /// No description provided for @legalServer.
  ///
  /// In en, this message translates to:
  /// **'As stated by {host}'**
  String legalServer(String host);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @unreachable.
  ///
  /// In en, this message translates to:
  /// **'The server cannot be reached.'**
  String get unreachable;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get server;

  /// No description provided for @serverHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. games.example.org or 192.168.1.10:8080'**
  String get serverHint;

  /// No description provided for @serverInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter the address of a server.'**
  String get serverInvalid;

  /// No description provided for @serverPublic.
  ///
  /// In en, this message translates to:
  /// **'Public server'**
  String get serverPublic;

  /// No description provided for @serverChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get serverChange;

  /// No description provided for @serverOwnHint.
  ///
  /// In en, this message translates to:
  /// **'You can also run a server of your own and enter it here.'**
  String get serverOwnHint;

  /// No description provided for @serverUsual.
  ///
  /// In en, this message translates to:
  /// **'Back to the usual server'**
  String get serverUsual;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @nameMissing.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get nameMissing;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @resumeGame.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get resumeGame;

  /// No description provided for @savedGames.
  ///
  /// In en, this message translates to:
  /// **'Saved games'**
  String get savedGames;

  /// No description provided for @noSavedGames.
  ///
  /// In en, this message translates to:
  /// **'No games yet.'**
  String get noSavedGames;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteGame.
  ///
  /// In en, this message translates to:
  /// **'Delete game'**
  String get deleteGame;

  /// No description provided for @deleteGameQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this game for good?'**
  String get deleteGameQuestion;

  /// No description provided for @playOnline.
  ///
  /// In en, this message translates to:
  /// **'Play online'**
  String get playOnline;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @removeGame.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get removeGame;

  /// No description provided for @removeGameQuestion.
  ///
  /// In en, this message translates to:
  /// **'Without the link to your place you cannot return to this game.'**
  String get removeGameQuestion;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting …'**
  String get connecting;

  /// No description provided for @statusGone.
  ///
  /// In en, this message translates to:
  /// **'No longer on the server'**
  String get statusGone;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @backUp.
  ///
  /// In en, this message translates to:
  /// **'Back up games'**
  String get backUp;

  /// No description provided for @backUpWarning.
  ///
  /// In en, this message translates to:
  /// **'The file contains your saved games and your places in online games. Whoever has it can play instead of you. Do not share it.'**
  String get backUpWarning;

  /// No description provided for @backUpDone.
  ///
  /// In en, this message translates to:
  /// **'Backed up'**
  String get backUpDone;

  /// No description provided for @backUpFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be saved.'**
  String get backUpFailed;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restore;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Everything was here already.} =1{1 game taken over.} other{{n} games taken over.}}'**
  String restored(int n);

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'This is not a readable backup.'**
  String get restoreFailed;

  /// No description provided for @awards.
  ///
  /// In en, this message translates to:
  /// **'Awards'**
  String get awards;

  /// No description provided for @awardsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} reached'**
  String awardsCount(int n, int all);

  /// No description provided for @awardReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get awardReached;

  /// No description provided for @awardOpen.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get awardOpen;

  /// No description provided for @newAwards.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{New award} other{New awards}}'**
  String newAwards(int n);

  /// No description provided for @missions.
  ///
  /// In en, this message translates to:
  /// **'Missions'**
  String get missions;

  /// No description provided for @missionsNew.
  ///
  /// In en, this message translates to:
  /// **'New here? The exercises show you the game.'**
  String get missionsNew;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @campaigns.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get campaigns;

  /// No description provided for @missionsDone.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} completed'**
  String missionsDone(int n, int all);

  /// No description provided for @missionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get missionDone;

  /// No description provided for @missionRunning.
  ///
  /// In en, this message translates to:
  /// **'Begun: {state}'**
  String missionRunning(String state);

  /// No description provided for @missionStars.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} stars'**
  String missionStars(int n, int all);

  /// No description provided for @missionLevel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get missionLevel;

  /// No description provided for @begin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get begin;

  /// No description provided for @beginAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get beginAgain;

  /// No description provided for @beginAgainQuestion.
  ///
  /// In en, this message translates to:
  /// **'What you have played here so far will be lost.'**
  String get beginAgainQuestion;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @soundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound on'**
  String get soundOn;

  /// No description provided for @soundOff.
  ///
  /// In en, this message translates to:
  /// **'Sound off'**
  String get soundOff;

  /// No description provided for @musicOn.
  ///
  /// In en, this message translates to:
  /// **'Music on'**
  String get musicOn;

  /// No description provided for @musicOff.
  ///
  /// In en, this message translates to:
  /// **'Music off'**
  String get musicOff;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Notify me about online games'**
  String get alerts;

  /// No description provided for @alertsWhat.
  ///
  /// In en, this message translates to:
  /// **'When it is your turn, somebody joins your game or it starts.'**
  String get alertsWhat;

  /// No description provided for @alertsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked for this app in the Android settings.'**
  String get alertsBlocked;

  /// No description provided for @alertsPolling.
  ///
  /// In en, this message translates to:
  /// **'Checks about every 15 minutes, less often while the device is idle. An app like ntfy makes it immediate.'**
  String get alertsPolling;

  /// No description provided for @alertsPush.
  ///
  /// In en, this message translates to:
  /// **'Immediately through {app}.'**
  String alertsPush(String app);

  /// No description provided for @look.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get look;

  /// No description provided for @lookSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get lookSystem;

  /// No description provided for @lookLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lookLight;

  /// No description provided for @lookDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get lookDark;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @career.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get career;

  /// No description provided for @careerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your achievements'**
  String get careerTitle;

  /// No description provided for @careerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No game has ended yet. As soon as one does, it shows up here.'**
  String get careerEmpty;

  /// No description provided for @careerTotal.
  ///
  /// In en, this message translates to:
  /// **'{won, plural, =1{1 victory} other{{won} victories}}, {lost, plural, =1{1 defeat} other{{lost} defeats}}'**
  String careerTotal(int won, int lost);

  /// No description provided for @careerScore.
  ///
  /// In en, this message translates to:
  /// **'{won} won, {lost} lost'**
  String careerScore(int won, int lost);

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scan;

  /// No description provided for @scanDenied.
  ///
  /// In en, this message translates to:
  /// **'Without the camera, use the code or link. You can allow it in the Android settings.'**
  String get scanDenied;
}

class _FrameLocalizationsDelegate
    extends LocalizationsDelegate<FrameLocalizations> {
  const _FrameLocalizationsDelegate();

  @override
  Future<FrameLocalizations> load(Locale locale) {
    return SynchronousFuture<FrameLocalizations>(
      lookupFrameLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_FrameLocalizationsDelegate old) => false;
}

FrameLocalizations lookupFrameLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return FrameLocalizationsDe();
    case 'en':
      return FrameLocalizationsEn();
  }

  throw FlutterError(
    'FrameLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
