import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/frame_localizations.dart';

/// How a game has ended and what comes next: a card on a picture that fills
/// the screen, or below a part of it on a phone.
class ResultPage extends StatelessWidget {
  const ResultPage({
    super.key,
    required this.picture,
    required this.title,
    required this.text,
    this.children = const [],
    required this.actions,
    this.links = const [],
  });

  /// Fills any size.
  final Widget picture;
  final String title, text;

  /// What there is to tell, between the text and the buttons.
  final List<Widget> children;

  /// What to do next, the most likely first.
  final List<(IconData? icon, String label, VoidCallback onPressed)> actions;
  final List<(String label, VoidCallback onPressed)> links;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final small = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: picture),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(small ? 12 : 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Here the card hides nearly all of the picture.
                          if (small) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(height: 180, child: picture),
                            ),
                            const SizedBox(height: 20),
                          ],
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: theme.displaySmall,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(text, textAlign: TextAlign.center),
                          for (final child in children) ...[
                            const SizedBox(height: 20),
                            child,
                          ],
                          const SizedBox(height: 24),
                          for (final (i, (icon, label, onPressed))
                              in actions.indexed) ...[
                            if (i > 0) const SizedBox(height: 12),
                            if (i == 0)
                              FilledButton.icon(
                                onPressed: onPressed,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(56),
                                ),
                                icon: icon == null ? null : Icon(icon),
                                label: Text(label),
                              )
                            else
                              OutlinedButton.icon(
                                onPressed: onPressed,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                icon: icon == null ? null : Icon(icon),
                                label: Text(label),
                              ),
                          ],
                          if (links.isNotEmpty) const SizedBox(height: 12),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            children: [
                              for (final (label, onPressed) in links)
                                TextButton(
                                  onPressed: onPressed,
                                  child: Text(label),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Something that has changed from round to round.
class Graph {
  const Graph(this.name, this.color, this.values);
  final String name;
  final Color color;

  /// From the first round on. May end before those of others.
  final List<int> values;
}

/// Several [Graph]s in one picture, with their names below.
class CurveChart extends StatelessWidget {
  const CurveChart(
    this.curves, {
    super.key,
    required this.label,
    this.mark,
    this.height = 120,
  });

  final List<Graph> curves;

  /// What is shown, for everybody who cannot see it.
  final String label;

  /// A round worth looking at, counted from 1.
  final int? mark;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          label: [
            label,
            for (final c in curves)
              if (c.values.isNotEmpty) '${c.name}: ${c.values.last}',
          ].join(', '),
          child: CustomPaint(
            size: Size.fromHeight(height + scaler.scale(18)),
            painter: _CurvePainter(
              curves,
              mark,
              theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              theme.colorScheme.outlineVariant,
              scaler,
            ),
          ),
        ),
        ExcludeSemantics(
          child: Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final c in curves)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Icon(Icons.circle, size: 12, color: c.color),
                    Flexible(child: Text(c.name)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.curves, this.mark, this.style, this.line, this.scaler);

  final List<Graph> curves;
  final int? mark;
  final TextStyle style;
  final Color line;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    TextPainter text(String s) => TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final rounds = curves.fold(0, (n, c) => math.max(n, c.values.length));
    if (rounds == 0) return;
    final most = math.max(
      1,
      curves.fold(0, (n, c) => math.max(n, c.values.fold(0, math.max))),
    );
    final top = text('$most'), zero = text('0'), last = text('$rounds');
    final left = math.max(top.width, zero.width) + 6;
    final area = Rect.fromLTRB(
      left,
      top.height / 2,
      size.width - 4,
      size.height - last.height - 4,
    );
    Offset at(int round, num value) => Offset(
      area.left + (rounds < 2 ? 0 : area.width * (round - 1) / (rounds - 1)),
      area.bottom - area.height * value / most,
    );
    final grid = Paint()
      ..color = line
      ..strokeWidth = 1;
    canvas
      ..drawLine(area.topLeft, area.topRight, grid)
      ..drawLine(area.bottomLeft, area.bottomRight, grid);
    top.paint(canvas, Offset(left - 6 - top.width, 0));
    zero.paint(
      canvas,
      Offset(left - 6 - zero.width, area.bottom - zero.height / 2),
    );
    text('1').paint(canvas, Offset(area.left, area.bottom + 4));
    last.paint(canvas, Offset(area.right - last.width, area.bottom + 4));
    if (mark case final mark? when mark >= 1 && mark <= rounds) {
      canvas.drawLine(
        at(mark, 0),
        at(mark, most),
        Paint()
          ..color = style.color!
          ..strokeWidth = 1.5,
      );
    }
    for (final c in curves) {
      if (c.values.isEmpty) continue;
      final paint = Paint()
        ..color = c.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      canvas
        ..drawPath(
          Path()..addPolygon([
            for (final (i, v) in c.values.indexed) at(i + 1, v),
          ], false),
          paint,
        )
        ..drawCircle(
          at(c.values.length, c.values.last),
          3,
          Paint()..color = c.color,
        );
    }
    for (final t in [top, zero, last]) {
      t.dispose();
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.curves != curves || old.mark != mark || old.style != style;
}

/// What one player has done, below a title each.
typedef StatsGroup = ({String title, List<(String label, String value)> lines});

/// Numbers below each other, in groups.
class StatsLines extends StatelessWidget {
  const StatsLines(this.groups, {super.key});
  final List<StatsGroup> groups;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final group in groups) ...[
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          child: Semantics(
            header: true,
            child: Text(
              group.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        for (final (label, value) in group.lines)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(label),
                  Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
      ],
    ],
  );
}

/// Everything that was counted in a game, for one player at a time.
class StatsPage extends StatefulWidget {
  const StatsPage({
    super.key,
    required this.charts,
    required this.players,
    this.first = 0,
    this.note,
  });

  /// By what they show. Left out if there are none.
  final List<(String label, List<Graph> curves)> charts;
  final List<({String name, Color color, List<StatsGroup> groups})> players;

  /// Who is shown at the beginning, as a place in [players].
  final int first;
  final String? note;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  late int _player = widget.first;
  int _chart = 0;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    Widget row(List<Widget> chips) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(spacing: 8, children: chips),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.statistics)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.charts.isNotEmpty) ...[
                  row([
                    for (final (i, (label, _)) in widget.charts.indexed)
                      ChoiceChip(
                        label: Text(label),
                        selected: i == _chart,
                        onSelected: (_) => setState(() => _chart = i),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  CurveChart(
                    widget.charts[_chart].$2,
                    label: widget.charts[_chart].$1,
                    height: 180,
                  ),
                  const SizedBox(height: 24),
                ],
                if (widget.players.length > 1)
                  row([
                    for (final (i, p) in widget.players.indexed)
                      ChoiceChip(
                        avatar: Icon(Icons.circle, size: 14, color: p.color),
                        showCheckmark: false,
                        label: Text(p.name),
                        selected: i == _player,
                        onSelected: (_) => setState(() => _player = i),
                      ),
                  ]),
                StatsLines(widget.players[_player].groups),
                if (widget.note case final note?)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Text(note, style: text.bodySmall),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
