import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/frame_localizations.dart';
import 'awards.dart';
import 'dialogs.dart';
import 'online_games.dart';

/// The first page of a game: a picture with the name, and everything else
/// below it in one column. The order is the same in all games.
class StartPage extends StatelessWidget {
  const StartPage({
    super.key,
    required this.banner,
    required this.play,
    this.awards,
    required this.saved,
    required this.links,
  });

  /// Mostly a [TitleBanner].
  final Widget banner;

  /// All ways into a game: an [OnlineGames] with the [PlayMenu].
  final Widget play;

  /// Mostly an [AwardStrip].
  final Widget? awards;
  final SavedGames saved;
  final PageLinks links;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      children: [
        banner,
        SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    play,
                    if (awards case final awards?) ...[
                      const SizedBox(height: 16),
                      awards,
                    ],
                    const SizedBox(height: 24),
                    saved,
                    const SizedBox(height: 16),
                    links,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The name and version of the game on a picture over the whole width.
class TitleBanner extends StatelessWidget {
  const TitleBanner({
    super.key,
    required this.title,
    required this.style,
    required this.version,
    required this.picture,
    this.color = Colors.white,
    this.leading,
    this.action,
  });

  final String title, version;
  final TextStyle? style;

  /// Fills the banner and also reaches below the status bar.
  final Widget picture;

  /// Of the version, which has to be readable on the picture.
  final Color color;

  /// In the corners at the top.
  final Widget? leading, action;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final height = (MediaQuery.sizeOf(context).height * 0.36).clamp(
      170.0,
      360.0,
    );
    // The status bar lies on the picture beside the title, whatever the rest
    // looks like.
    final light =
        ThemeData.estimateBrightnessForColor(style?.color ?? color) ==
        Brightness.light;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: light ? Brightness.light : Brightness.dark,
        statusBarBrightness: light ? Brightness.dark : Brightness.light,
      ),
      child: SizedBox(
        height: height + top,
        child: Stack(
          children: [
            Positioned.fill(child: picture),
            Padding(
              padding: EdgeInsets.only(top: top),
              child: Stack(
                children: [
                  Align(
                    alignment: const Alignment(0, -0.85),
                    // Beside the buttons, also on small phones.
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: leading == null && action == null ? 20 : 52,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(title.toUpperCase(), style: style),
                      ),
                    ),
                  ),
                  if (leading != null)
                    Positioned(top: 4, left: 4, child: leading!),
                  if (action != null)
                    Positioned(top: 4, right: 4, child: action!),
                  Positioned(
                    right: 12,
                    bottom: 6,
                    child: Text(
                      version,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: color.withValues(alpha: 0.75)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A new game, and before that the last one if it can go on.
class PlayButtons extends StatelessWidget {
  const PlayButtons({super.key, required this.onNew, this.last});

  final VoidCallback onNew;

  /// The one played last that can go on; null if there is none.
  final SavedGame? last;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final theme = Theme.of(context);
    final last = this.last;
    if (last == null) {
      return FilledButton.icon(
        onPressed: onNew,
        icon: const Icon(Icons.add),
        label: Text(l.newGame),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: last.onOpen,
          icon: const Icon(Icons.play_arrow),
          label: Column(
            children: [
              Text(l.resumeGame),
              Text(
                '${last.title} · ${last.progress}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ],
          ),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
        ),
        const SizedBox(height: 12),
        MenuButton(icon: Icons.add, label: l.newGame, onPressed: onNew),
      ],
    );
  }
}

/// The ways into a game on this device. Which buttons there are, and in which
/// order, is the same in all games; a game only tells where they lead.
class PlayMenu extends StatelessWidget {
  const PlayMenu({
    super.key,
    required this.onNew,
    this.last,
    required this.onMissions,
    this.isNew = false,
    this.others = const [],
  });

  final VoidCallback onNew;

  /// The one played last that can go on; null if there is none.
  final SavedGame? last;

  /// Shows the [MissionsHome].
  final VoidCallback onMissions;

  /// Whether the player has never played, and is shown the exercises.
  final bool isNew;

  /// Other kinds of games with rules of their own.
  final List<(IconData icon, String label, VoidCallback onPressed)> others;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        PlayButtons(onNew: onNew, last: last),
        MenuButton(
          icon: Icons.flag_outlined,
          label: l.missions,
          invitation: isNew ? l.missionsNew : null,
          onPressed: onMissions,
        ),
        for (final (icon, label, onPressed) in others)
          MenuButton(icon: icon, label: label, onPressed: onPressed),
      ],
    );
  }
}

/// One of the ways from the start page into a game.
class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
    required this.icon,
    required this.label,
    this.invitation,
    required this.onPressed,
  });

  final IconData icon;
  final String label;

  /// For those who have never played: stands below the button, which catches
  /// the eye then.
  final String? invitation;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final invitation = this.invitation;
    if (invitation == null) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        ),
        const SizedBox(height: 4),
        Text(
          invitation,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// A game in the list of [SavedGames].
class SavedGame {
  const SavedGame({
    required this.title,
    this.details = const [],
    required this.progress,
    this.isOver = false,
    required this.savedAt,
    required this.onOpen,
    required this.onDelete,
  });

  /// Who plays, or the name of a mission.
  final String title;

  /// What kind of game it is, such as its rules.
  final List<String> details;

  /// How far it is, such as "Round 5". Not shown if it [isOver].
  final String progress;
  final bool isOver;
  final DateTime savedAt;
  final VoidCallback onOpen;

  /// The player has confirmed it.
  final VoidCallback onDelete;
}

class SavedGames extends StatelessWidget {
  const SavedGames(this.games, {super.key});

  /// Null until they are known.
  final List<SavedGame>? games;

  Future<void> _delete(BuildContext context, SavedGame game) async {
    final l = FrameLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l.deleteGameQuestion,
      text: game.title,
      action: l.delete,
    );
    if (sure) game.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.savedGames, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (games?.isEmpty ?? false) Text(l.noSavedGames),
        for (final game in games ?? const <SavedGame>[])
          Card(
            child: ListTile(
              title: Text(game.title),
              subtitle: Text(
                [
                  ...game.details,
                  game.isOver ? l.finished : game.progress,
                  MaterialLocalizations.of(context)
                      .formatShortDate(game.savedAt),
                ].join(' · '),
              ),
              onTap: game.onOpen,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: l.deleteGame,
                onPressed: () => _delete(context, game),
              ),
            ),
          ),
      ],
    );
  }
}

/// The small links at the end of the start page.
class PageLinks extends StatelessWidget {
  const PageLinks(this.links, {super.key});
  final List<(IconData icon, String label, VoidCallback onPressed)> links;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final (icon, label, onPressed) in links)
        TextButton.icon(
          icon: Icon(icon),
          label: Text(label),
          onPressed: onPressed,
        ),
    ],
  );
}
