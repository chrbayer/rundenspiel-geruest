import 'package:material_ui/material_ui.dart';

import '../l10n/frame_localizations.dart';
import 'awards.dart';
import 'dialogs.dart';

/// Something with a goal to play, as the [MissionsPage] shows it.
class MissionEntry {
  const MissionEntry({
    required this.title,
    required this.about,
    required this.task,
    required this.isDone,
    required this.isRunning,
    required this.onStart,
    required this.onResume,
  });

  final String title;

  /// What it is about, in the list.
  final String about;

  /// What has to be done, before it begins.
  final String task;
  final bool isDone;

  /// Whether it was begun and can go on.
  final bool isRunning;

  /// From the beginning.
  final VoidCallback onStart;
  final VoidCallback onResume;
}

/// Missions that belong together.
typedef MissionGroup = ({String title, List<MissionEntry> missions});

/// A list of missions that can be played in any order.
class MissionsPage extends StatelessWidget {
  const MissionsPage({
    super.key,
    required this.title,
    required this.intro,
    required this.groups,
  });

  final String title, intro;

  /// Null until they are known.
  final List<MissionGroup>? groups;

  Future<void> _open(BuildContext context, MissionEntry mission) async {
    final l = FrameLocalizations.of(context);
    final answer = await ask(
      context,
      title: mission.title,
      text: mission.task,
      action: mission.isRunning ? l.resumeGame : l.begin,
      other: mission.isRunning ? l.beginAgain : null,
    );
    switch (answer) {
      case Answer.cancel:
        return;
      case Answer.action when mission.isRunning:
        mission.onResume();
      case Answer.action || Answer.other:
        mission.onStart();
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final groups = this.groups;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: groups == null
                ? const CircularProgressIndicator()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      Text(intro),
                      for (final group in groups) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 20, bottom: 8),
                          child: Semantics(
                            header: true,
                            child: Text(group.title, style: text.titleMedium),
                          ),
                        ),
                        for (final (i, m) in group.missions.indexed)
                          _tile(context, i + 1, m),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, int number, MissionEntry mission) {
    final l = FrameLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text('$number')),
        title: Text(mission.title),
        subtitle: Text(
          [mission.about, if (mission.isRunning) l.missionRunning].join('\n'),
        ),
        trailing: mission.isDone
            ? Icon(
                Icons.check_circle,
                color: awardGold,
                semanticLabel: l.missionDone,
              )
            : null,
        onTap: () => _open(context, mission),
      ),
    );
  }
}

/// A hint for the moment. Keeps the height it is given, longer texts scroll.
class HintCard extends StatelessWidget {
  const HintCard(
    this.text, {
    super.key,
    this.icon = Icons.lightbulb_outline,
    this.onDone,
  });

  final String text;
  final IconData icon;

  /// The player has read it. Null if it stays anyway.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Row(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Icon(icon),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Semantics(liveRegion: true, child: Text(text)),
          ),
        ),
        if (onDone != null)
          IconButton(
            tooltip: FrameLocalizations.of(context).gotIt,
            onPressed: onDone,
            icon: const Icon(Icons.check),
          )
        else
          const SizedBox(width: 12),
      ],
    ),
  );
}
