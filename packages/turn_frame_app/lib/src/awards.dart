import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../l10n/frame_localizations.dart';
import 'result.dart';

/// Of everything that was achieved.
const awardGold = Color(0xFFD69A1E);

/// Something a player can be proud of, and how far they have come.
class Award {
  const Award({
    required this.title,
    required this.hint,
    required int progress,
    this.goal = 1,
  }) : progress = progress < goal ? progress : goal;

  final String title;

  /// What has to be done for it.
  final String hint;

  /// Never more than [goal].
  final int progress;
  final int goal;

  bool get isReached => progress == goal;
}

/// Awards that belong together.
typedef AwardGroup = ({String title, List<Award> awards});

int _reached(Iterable<AwardGroup> groups) =>
    groups.expand((g) => g.awards).where((a) => a.isReached).length;
int _all(Iterable<AwardGroup> groups) =>
    groups.fold(0, (sum, g) => sum + g.awards.length);

/// What all finished games add up to.
class CareerNumbers {
  const CareerNumbers({
    required this.won,
    required this.lost,
    this.groups = const [],
  });

  final int won, lost;

  /// More in detail. For won and lost games there is
  /// [FrameLocalizations.careerScore].
  final List<StatsGroup> groups;
}

/// The awards, and beside them the numbers of all finished games.
class CareerPage extends StatelessWidget {
  const CareerPage({
    super.key,
    required this.awards,
    required this.numbers,
    this.note,
    this.showNumbers = false,
  });

  final List<AwardGroup> awards;
  final CareerNumbers numbers;

  /// What counts and what does not.
  final String? note;

  /// Whether to begin with the numbers instead of the awards.
  final bool showNumbers;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final count = numbers.won + numbers.lost;
    return DefaultTabController(
      length: 2,
      initialIndex: showNumbers ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.careerTitle),
          bottom: TabBar(
            tabs: [
              for (final name in [l.awards, l.career])
                // Smaller rather than cut off with large type.
                Tab(
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
                ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _page(text, [
              Text(
                l.awardsCount(_reached(awards), _all(awards)),
                style: text.headlineSmall,
              ),
              for (final group in awards) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 4),
                  child: Semantics(
                    header: true,
                    child: Text(group.title, style: text.titleMedium),
                  ),
                ),
                for (final a in group.awards) _AwardTile(a),
              ],
            ]),
            _page(text, [
              if (count == 0)
                Text(l.careerEmpty)
              else ...[
                Text(
                  l.careerTotal(numbers.won, numbers.lost),
                  style: text.headlineSmall,
                ),
                const SizedBox(height: 8),
                ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: numbers.won / count,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                StatsLines(numbers.groups),
              ],
            ]),
          ],
        ),
      ),
    );
  }

  Widget _page(TextTheme text, List<Widget> children) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            ...children,
            if (note case final note?)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(note, style: text.bodySmall),
              ),
          ],
        ),
      ),
    ),
  );
}

class _AwardTile extends StatelessWidget {
  const _AwardTile(this.award);
  final Award award;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        award.isReached ? Icons.military_tech : Icons.lock_outline,
        size: 32,
        color: award.isReached
            ? awardGold
            : Theme.of(context).colorScheme.outline,
        semanticLabel: award.isReached ? l.awardReached : l.awardOpen,
      ),
      title: Text(award.title),
      subtitle: Text(award.hint),
      trailing: award.goal > 1 && !award.isReached
          ? Text('${award.progress}/${award.goal}')
          : null,
    );
  }
}

/// A medal for each award on the start page, those reached in gold.
class AwardStrip extends StatelessWidget {
  const AwardStrip(this.groups, {super.key, required this.onTap});

  final List<AwardGroup> groups;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Wrap(
                      spacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l.awards, style: theme.textTheme.titleMedium),
                        Text(
                          l.awardsCount(_reached(groups), _all(groups)),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    ExcludeSemantics(
                      child: Wrap(
                        children: [
                          for (final a in groups.expand((g) => g.awards))
                            Icon(
                              a.isReached
                                  ? Icons.military_tech
                                  : Icons.military_tech_outlined,
                              size: 23,
                              color: a.isReached
                                  ? awardGold
                                  : theme.colorScheme.outline.withValues(
                                      alpha: 0.45,
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// Says at the end of a game which awards it has brought.
class NewAwards extends StatelessWidget {
  const NewAwards(this.awards, {super.key});
  final List<Award> awards;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.newAwards(max(1, awards.length)), style: text.titleSmall),
        for (final a in awards)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              spacing: 8,
              children: [
                const Icon(Icons.military_tech, color: awardGold),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.title),
                      Text(a.hint, style: text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
