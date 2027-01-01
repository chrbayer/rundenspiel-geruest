import 'package:material_ui/material_ui.dart';

import '../l10n/frame_localizations.dart';

/// Everything worth knowing about the game, by chapter.
class ManualPage extends StatelessWidget {
  const ManualPage({super.key, required this.children});

  /// Mostly [ManualChapter]s, with whatever the game puts in between.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(FrameLocalizations.of(context).manual)),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          // Not built bit by bit, so that every chapter can be scrolled to.
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A chapter to be unfolded, perhaps with a [picture] above the [text].
class ManualChapter extends StatefulWidget {
  const ManualChapter({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.picture,
    this.children = const [],
    this.startsHere = false,
  });

  final IconData icon;
  final String title, text;
  final Widget? picture;

  /// Below the text.
  final List<Widget> children;

  /// Whether the manual was opened because of this chapter.
  final bool startsHere;

  @override
  State<ManualChapter> createState() => _ManualChapterState();
}

class _ManualChapterState extends State<ManualChapter> {
  @override
  void initState() {
    super.initState();
    if (!widget.startsHere) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, alignment: 0.05);
    });
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    initiallyExpanded: widget.startsHere,
    leading: Icon(widget.icon),
    title: Text(widget.title),
    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    expandedCrossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (widget.picture case final picture?)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: picture,
          ),
        ),
      // As wide as the page, or short texts would be in the middle.
      SizedBox(width: double.infinity, child: Text(widget.text)),
      ...widget.children,
    ],
  );
}

/// Opens the manual from a title bar.
class ManualButton extends StatelessWidget {
  const ManualButton({super.key, required this.onPressed, this.color});
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.menu_book),
    color: color,
    tooltip: FrameLocalizations.of(context).manual,
    onPressed: onPressed,
  );
}
