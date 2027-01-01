import 'package:material_ui/material_ui.dart';

import '../l10n/frame_localizations.dart';
import 'awards.dart';
import 'dialogs.dart';

/// Of the stars of a mission, to be seen on light pages too.
const missionStarColor = Color(0xFFC58A12);

/// What has to be done in a mission, or what can be done besides.
typedef MissionTask = ({String text, bool isDone});

/// How hard a mission is played, and how much time there is, if it is limited.
typedef MissionLevel = ({String name, String? limit});

/// Something with a goal to play, as [MissionCard] and [MissionSheet] show it.
class MissionEntry {
  const MissionEntry({
    required this.title,
    required this.tasks,
    required this.onStart,
    required this.onResume,
    this.picture,
    this.number,
    this.about,
    this.note,
    this.story,
    this.hasStars = false,
    this.running,
    this.locked,
    this.levels = const [],
    this.level = 0,
    this.remark,
    String? sheetTitle,
    String? sheetNote,
  }) : sheetTitle = sheetTitle ?? title,
       sheetNote = sheetNote ?? note;

  /// In the list, and before it begins.
  final String title, sheetTitle;

  /// The goal first, then what can be done besides.
  final List<MissionTask> tasks;

  /// From the beginning, with the index of one of the [levels].
  final ValueChanged<int> onStart;
  final VoidCallback onResume;

  /// Fills any room it gets.
  final Widget? picture;

  final int? number;

  /// What it is about, in the list.
  final String? about;

  /// Such as the rules, in the list and before it begins.
  final String? note, sheetNote;

  /// What has happened, before it begins.
  final String? story;

  /// Whether each task is worth a star. Otherwise it is only done or not.
  final bool hasStars;

  /// How far it has come, such as "Round 5", if it was begun and can go on.
  final String? running;

  /// Why it cannot be played yet. Null if it can.
  final String? locked;

  /// To choose from, if there is more than one.
  final List<MissionLevel> levels;

  /// The one that is selected at first.
  final int level;

  /// Said below the tasks, such as how it was won before.
  final String? remark;

  bool get isDone => tasks.firstOrNull?.isDone ?? false;
}

/// Missions that belong together.
class MissionGroup {
  const MissionGroup({this.title, this.about, required this.missions});
  final String? title, about;
  final List<MissionEntry> missions;
}

/// A card with a picture on top. Without [onTap] it is pale, as something
/// that is still to come.
class PictureCard extends StatelessWidget {
  const PictureCard({
    super.key,
    required this.picture,
    required this.child,
    required this.onTap,
    this.height = 112,
  });

  final Widget? picture;
  final Widget child;
  final VoidCallback? onTap;

  /// Of the picture.
  final double height;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.symmetric(vertical: 6),
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (picture case final picture?)
            SizedBox(
              height: height,
              child: ExcludeSemantics(
                child: onTap != null
                    ? picture
                    : Opacity(
                        opacity: 0.45,
                        child: ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            Color(0xFF8A8F92),
                            BlendMode.saturation,
                          ),
                          child: picture,
                        ),
                      ),
              ),
            ),
          child,
        ],
      ),
    ),
  );
}

/// A mission in a list, and what was reached there. Opens its [MissionSheet].
class MissionCard extends StatelessWidget {
  const MissionCard(this.mission, {super.key});
  final MissionEntry mission;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final isOpen = mission.locked == null;
    return PictureCard(
      picture: mission.picture,
      onTap: isOpen ? () => MissionSheet.open(context, mission) : null,
      child: ListTile(
        enabled: isOpen,
        leading: switch (mission.number) {
          final number? => CircleAvatar(
            child: isOpen ? Text('$number') : const Icon(Icons.lock),
          ),
          null => null,
        },
        title: Text(mission.title),
        subtitle: isOpen
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mission.about case final about?) Text(about),
                  if (mission.note case final note?) Text(note),
                  if (mission.running case final running?)
                    Text(
                      l.missionRunning(running),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  if (mission.hasStars) MissionStars(mission.tasks),
                ],
              )
            : Text(mission.locked!),
        trailing: !isOpen
            ? null
            : mission.isDone && !mission.hasStars
            ? Icon(
                Icons.check_circle,
                color: awardGold,
                semanticLabel: l.missionDone,
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}

/// A star for each task, those that were earned filled.
class MissionStars extends StatelessWidget {
  const MissionStars(this.tasks, {super.key, this.size = 20});
  final List<MissionTask> tasks;
  final double size;

  @override
  Widget build(BuildContext context) {
    final earned = tasks.where((t) => t.isDone).length;
    return Semantics(
      label: FrameLocalizations.of(context).missionStars(earned, tasks.length),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < tasks.length; i++)
            Icon(
              i < earned ? Icons.star : Icons.star_border,
              size: size,
              color: missionStarColor,
            ),
        ],
      ),
    );
  }
}

/// The goal, what can be done besides, and the time there is.
class MissionTasks extends StatelessWidget {
  const MissionTasks(
    this.tasks, {
    super.key,
    this.hasStars = false,
    this.limit,
  });

  final List<MissionTask> tasks;
  final bool hasStars;

  /// Null if there is no hurry.
  final String? limit;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final (i, task) in tasks.indexed)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Icon(
                switch ((hasStars, task.isDone)) {
                  (true, true) => Icons.star,
                  (true, false) => Icons.star_border,
                  (false, true) => Icons.check_circle,
                  (false, false) => Icons.flag_outlined,
                },
                color: hasStars
                    ? missionStarColor
                    : task.isDone
                    ? awardGold
                    : null,
                semanticLabel: task.isDone ? l.missionDone : null,
              ),
              Expanded(
                child: Text(
                  task.text,
                  style: i == 0
                      ? const TextStyle(fontWeight: FontWeight.bold)
                      : null,
                ),
              ),
            ],
          ),
        if (limit case final limit?)
          Row(
            spacing: 12,
            children: [
              const Icon(Icons.hourglass_bottom),
              Expanded(child: Text(limit)),
            ],
          ),
      ],
    );
  }
}

/// All there is to know before a mission, and the ways to begin it.
class MissionSheet extends StatefulWidget {
  const MissionSheet(this.mission, {super.key});
  final MissionEntry mission;

  /// Shows it and does what was chosen there.
  static Future<void> open(BuildContext context, MissionEntry mission) async {
    final l = FrameLocalizations.of(context);
    final choice = await showModalBottomSheet<_Choice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => MissionSheet(mission),
    );
    if (choice == null || !context.mounted) return;
    final level = choice.level;
    if (level == null) return mission.onResume();
    if (mission.running != null &&
        !await confirm(
          context,
          title: l.beginAgain,
          text: l.beginAgainQuestion,
          action: l.beginAgain,
        )) {
      return;
    }
    if (context.mounted) mission.onStart(level);
  }

  @override
  State<MissionSheet> createState() => _MissionSheetState();
}

/// No level means to go on with what was begun.
typedef _Choice = ({int? level});

class _MissionSheetState extends State<MissionSheet> {
  late int _level = widget.mission.level;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final mission = widget.mission;
    void begin() => Navigator.pop<_Choice>(context, (level: _level));
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          if (mission.picture case final picture?)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: (MediaQuery.sizeOf(context).height * 0.24).clamp(
                    90,
                    200,
                  ),
                  child: ExcludeSemantics(child: picture),
                ),
              ),
            ),
          Semantics(
            header: true,
            child: Text(mission.sheetTitle, style: text.headlineSmall),
          ),
          if (mission.sheetNote case final note?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(note, style: text.bodySmall),
            ),
          if (mission.story case final story?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(story),
            ),
          const SizedBox(height: 20),
          MissionTasks(
            mission.tasks,
            hasStars: mission.hasStars,
            limit: mission.levels.elementAtOrNull(_level)?.limit,
          ),
          if (mission.remark case final remark?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(remark, style: text.bodySmall),
            ),
          const SizedBox(height: 20),
          if (mission.running case final running?)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: FilledButton.icon(
                onPressed: () => Navigator.pop<_Choice>(context, (level: null)),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: const Icon(Icons.play_arrow),
                label: Text('${l.resumeGame} · $running'),
              ),
            ),
          if (mission.levels.length > 1) ...[
            Text(l.missionLevel, style: text.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final (i, level) in mission.levels.indexed)
                  ButtonSegment(value: i, label: Text(level.name)),
              ],
              selected: {_level},
              onSelectionChanged: (s) => setState(() => _level = s.single),
            ),
            const SizedBox(height: 16),
          ],
          if (mission.running == null)
            FilledButton(
              onPressed: begin,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              child: Text(l.begin),
            )
          else
            OutlinedButton(
              onPressed: begin,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(l.beginAgain),
            ),
        ],
      ),
    );
  }
}

/// The missions of a group below its title.
class MissionGroupView extends StatelessWidget {
  const MissionGroupView(this.group, {super.key});
  final MissionGroup group;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (group.title != null || group.about != null)
        const SizedBox(height: 16),
      if (group.title case final title?)
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      if (group.about case final about?)
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 6),
          child: Text(about),
        ),
      for (final m in group.missions) MissionCard(m),
    ],
  );
}

/// Everything with a goal, behind one button of the start page: first the
/// exercises, then the campaigns, then what else a game has.
class MissionsHome extends StatelessWidget {
  const MissionsHome({
    super.key,
    required this.exercises,
    required this.campaigns,
    this.others = const [],
    required this.exercisesDone,
    required this.hasWonMission,
    this.start,
    this.actions = const [],
  });

  /// Mostly a [MissionsArea] each. Null until they are known.
  final Widget? exercises, campaigns;
  final List<(String name, Widget page)> others;

  /// The exercises are shown first until all of them are done or a mission of
  /// a campaign is won, and the campaigns from then on.
  final bool exercisesDone, hasWonMission;

  /// The area shown first if it is another one, counted from 0.
  final int? start;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final exercises = this.exercises, campaigns = this.campaigns;
    if (exercises == null || campaigns == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.missions), actions: actions),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final areas = [
      (l.exercises, exercises),
      (l.campaigns, campaigns),
      ...others,
    ];
    final color =
        Theme.of(context).appBarTheme.foregroundColor ??
        Theme.of(context).colorScheme.onSurface;
    return DefaultTabController(
      length: areas.length,
      initialIndex: start ?? (exercisesDone || hasWonMission ? 1 : 0),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.missions),
          actions: actions,
          bottom: TabBar(
            labelColor: color,
            unselectedLabelColor: color.withValues(alpha: 0.7),
            indicatorColor: color,
            dividerColor: Colors.transparent,
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            tabs: [
              for (final (name, _) in areas)
                Tab(child: FittedBox(child: Text(name))),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(children: [for (final (_, page) in areas) page]),
        ),
      ),
    );
  }
}

/// One area of the [MissionsHome]: some [CampaignCard]s, [MissionCard]s or
/// [MissionGroupView]s.
class MissionsArea extends StatelessWidget {
  const MissionsArea({
    super.key,
    required this.about,
    this.header = const [],
    required this.children,
    this.ifEmpty,
  });

  final String about;

  /// Above [about], such as a filter.
  final List<Widget> header;
  final List<Widget> children;

  /// Said if there are no [children].
  final String? ifEmpty;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ListView(
        // Remembers how far it was scrolled, each on its own.
        key: PageStorageKey(about),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          ...header,
          if (header.isNotEmpty) const SizedBox(height: 8),
          Text(about),
          const SizedBox(height: 4),
          ...children,
          if (ifEmpty case final text? when children.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(text, textAlign: TextAlign.center),
            ),
        ],
      ),
    ),
  );
}

/// A campaign, or several exercises that belong together. Leads to a
/// [MissionsPage].
class CampaignCard extends StatelessWidget {
  const CampaignCard({
    super.key,
    required this.picture,
    required this.title,
    this.rules,
    required this.about,
    required this.done,
    required this.all,
    this.hasStars = false,
    this.invitation,
    required this.onTap,
  });

  final Widget picture;
  final String title, about;

  /// Which rules it is played with.
  final String? rules;

  /// How many missions, or stars if it [hasStars].
  final int done, all;
  final bool hasStars;

  /// For those who have never played, in place of how far they are.
  final String? invitation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return PictureCard(
      height: 150,
      picture: picture,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.titleLarge),
            const SizedBox(height: 4),
            if (rules case final rules?) ...[
              RulesLine(rules),
              const SizedBox(height: 4),
            ],
            Text(about),
            const SizedBox(height: 8),
            if (invitation case final invitation?)
              Text(invitation, style: text.titleSmall)
            else
              Row(
                spacing: 6,
                children: [
                  if (hasStars)
                    const Icon(Icons.star, size: 20, color: missionStarColor)
                  else
                    Icon(
                      done == all ? Icons.check_circle : Icons.flag_outlined,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  Flexible(
                    child: Text(
                      hasStars
                          ? l.missionStars(done, all)
                          : l.missionsDone(done, all),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Which rules something is played with.
class RulesLine extends StatelessWidget {
  const RulesLine(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      spacing: 6,
      children: [
        Icon(Icons.rule, size: 18, color: color),
        Flexible(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}

/// A list of missions.
class MissionsPage extends StatelessWidget {
  const MissionsPage({
    super.key,
    required this.title,
    required this.groups,
    this.intro,
    this.actions = const [],
    this.header = const [],
    this.footer,
  });

  final String title;

  /// Null until they are known.
  final List<MissionGroup>? groups;

  final List<Widget> actions;

  /// Above the [intro].
  final List<Widget> header;
  final String? intro;

  /// In small letters below the missions.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final groups = this.groups;
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: groups == null
                ? const CircularProgressIndicator()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      ...header,
                      if (intro case final intro?) Text(intro),
                      for (final group in groups) MissionGroupView(group),
                      if (footer case final footer?)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(footer, style: text.bodySmall),
                        ),
                    ],
                  ),
          ),
        ),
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
