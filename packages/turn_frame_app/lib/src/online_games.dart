import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:turn_frame/client.dart';

import '../l10n/frame_localizations.dart';
import 'alerts.dart';
import 'dialogs.dart';
import 'frame.dart';
import 'start_page.dart';
import 'tickets.dart';

/// How an online game is shown in the list.
class OnlineEntry {
  const OnlineEntry({
    required this.names,
    required this.status,
    this.needsMe = false,
    this.isOver = false,
  });

  final List<String> names;
  final String status;

  /// Whether the others wait for the player.
  final bool needsMe;

  /// Whether it can be taken off the list without a question.
  final bool isOver;
}

/// The start page from the online games that wait for the player down to the
/// other online games, with [menu] in between. [T] is what the server of the
/// game tells about one and [A] what was given to [Frame.openApi].
class OnlineGames<T extends Object, A extends FrameApi> extends StatefulWidget {
  const OnlineGames({
    super.key,
    required this.store,
    required this.ask,
    required this.describe,
    required this.game,
    required this.ways,
    required this.menu,
    this.options = const [],
    this.onReturn,
  });

  final TicketStore store;

  /// Null for games the server no longer knows.
  final Future<List<T?>> Function(A api, List<String> tickets) ask;
  final OnlineEntry Function(BuildContext context, T info) describe;

  /// The page of a game.
  final Widget Function(OnlineTicket ticket) game;

  /// The page with all ways into an online game.
  final WidgetBuilder ways;
  final PlayMenu menu;

  /// Above the list, if there are any games.
  final List<Widget> options;

  /// Called when the player comes back from one of the pages behind this.
  final VoidCallback? onReturn;

  @override
  State<OnlineGames<T, A>> createState() => _OnlineGamesState<T, A>();
}

class _OnlineGamesState<T extends Object, A extends FrameApi>
    extends State<OnlineGames<T, A>> {
  List<OnlineTicket> _tickets = const [];

  /// Null for games the server no longer knows.
  final Map<String, T?> _infos = {};
  final Set<Uri> _unreachable = {};
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // The player may come from the settings of the device.
        unawaited(widget.store.alerts?.refresh());
        _refresh();
      },
      onHide: () => _timer?.cancel(),
    );
    widget.store.addListener(_refresh);
    _refresh();
  }

  bool _wasCurrent = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pages above replace each other, so waiting for the first is not enough.
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    if (isCurrent && !_wasCurrent) {
      widget.onReturn?.call();
      _refresh();
    }
    _wasCurrent = isCurrent;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    widget.store.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _refresh() async {
    _timer?.cancel();
    final tickets = await widget.store.tickets();
    if (!mounted) return;
    setState(() => _tickets = tickets);
    await Future.wait([
      for (final server in {for (final t in tickets) t.server})
        _ask(server, [
          for (final t in tickets)
            if (t.server == server) t.ticket,
        ]),
    ]);
    if (!mounted || tickets.isEmpty) return;
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 30), () {
      // Not needed while a game covers the start page.
      if (ModalRoute.of(context)?.isCurrent ?? true) _refresh();
    });
  }

  Future<void> _ask(Uri server, List<String> tickets) async {
    final api = Frame.of(context).openApi(server) as A;
    try {
      final infos = await widget.ask(api, tickets);
      if (!mounted) return;
      setState(() {
        _unreachable.remove(server);
        for (final (i, t) in tickets.indexed) {
          _infos[t] = infos[i];
        }
      });
    } on Object {
      if (mounted) setState(() => _unreachable.add(server));
    } finally {
      api.close();
    }
  }

  Future<void> _show(Widget screen) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  /// Null if nothing is known about it.
  OnlineEntry? _entry(OnlineTicket t) => switch (_infos[t.ticket]) {
    null => null,
    final info => widget.describe(context, info),
  };

  Future<void> _remove(OnlineTicket ticket) async {
    final l = FrameLocalizations.of(context);
    final gone =
        _infos.containsKey(ticket.ticket) && (_entry(ticket)?.isOver ?? true);
    if (!gone) {
      final sure = await confirm(
        context,
        title: l.removeGame,
        text: l.removeGameQuestion,
        action: l.remove,
      );
      if (!sure) return;
    }
    await widget.store.remove(ticket.ticket);
  }

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final entries = [for (final t in _tickets) (t, _entry(t))];
    final waiting = [
      for (final (t, e) in entries)
        if (e?.needsMe ?? false) _card(l, t, e),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Whoever keeps others waiting sees it first.
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...waiting,
              if (waiting.isNotEmpty) const SizedBox(height: 12),
            ],
          ),
        ),
        widget.menu,
        const SizedBox(height: 12),
        MenuButton(
          icon: Icons.public,
          label: l.playOnline,
          onPressed: () => _show(Builder(builder: widget.ways)),
        ),
        if (_tickets.isNotEmpty) ...[
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.online,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
                tooltip: l.refresh,
              ),
            ],
          ),
          if (widget.store.alerts case final alerts?) AlertSwitch(alerts),
          ...widget.options,
        ],
        for (final (t, e) in entries)
          if (!(e?.needsMe ?? false)) _card(l, t, e),
      ],
    );
  }

  Widget _card(FrameLocalizations l, OnlineTicket t, OnlineEntry? entry) {
    final mine = entry?.needsMe ?? false;
    return Card(
      key: ValueKey(t.ticket),
      color: mine ? Theme.of(context).colorScheme.primaryContainer : null,
      child: ListTile(
        leading: mine ? const Icon(Icons.play_arrow) : null,
        title: Text((entry?.names ?? t.names).join(', ')),
        subtitle: Text(
          _unreachable.contains(t.server)
              ? l.unreachable
              : !_infos.containsKey(t.ticket)
              ? l.connecting
              : entry?.status ?? l.statusGone,
        ),
        onTap: () => _show(widget.game(t)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: l.removeGame,
          onPressed: () => _remove(t),
        ),
      ),
    );
  }
}

/// A way into an online game. What [onTap] gets shows a page and leads back to
/// the start page if a game was added there.
class OnlineWay {
  const OnlineWay(this.icon, this.title, this.hint, this.onTap);
  final IconData icon;
  final String title, hint;
  final void Function(Future<void> Function(Widget page) show) onTap;
}

/// All ways into an online game.
class OnlineWays extends StatefulWidget {
  const OnlineWays({
    super.key,
    required this.store,
    required this.ways,
    this.actions = const [],
  });

  final TicketStore store;
  final List<OnlineWay> ways;

  /// In the title bar.
  final List<Widget> actions;

  @override
  State<OnlineWays> createState() => _OnlineWaysState();
}

class _OnlineWaysState extends State<OnlineWays> {
  Future<void> _show(Widget page) async {
    Future<int> count() async => (await widget.store.tickets()).length;
    final before = await count();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
    // A new game is on the start page, so the way back leads there. It may
    // have taken the place of the form and still be open.
    if (await count() > before && mounted) {
      if (ModalRoute.of(context) case final here? when here.isActive) {
        here.isCurrent
            ? Navigator.pop(context)
            : Navigator.removeRoute(context, here);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(FrameLocalizations.of(context).playOnline),
      actions: widget.actions,
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final way in widget.ways)
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Icon(way.icon),
                    title: Text(way.title),
                    subtitle: Text(way.hint),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => way.onTap(_show),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
