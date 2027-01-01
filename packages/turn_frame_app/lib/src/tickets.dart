import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:turn_frame/turn_frame.dart';

import 'alerts.dart';
import 'backup.dart';
import 'storage.dart';

/// Address the web app was loaded from; its server is most likely meant.
Uri? get webServer =>
    kIsWeb ? serverAddress(Uri.base.removeFragment().toString()) : null;

/// A seat in an online game. Whoever has the ticket has the seat.
class OnlineTicket {
  const OnlineTicket(this.server, this.ticket, {this.names = const []});

  OnlineTicket.fromJson(Map<String, dynamic> j)
    : server = Uri.parse(j['server'] as String),
      ticket = j['ticket'] as String,
      names = (j['names'] as List).cast<String>();

  final Uri server;
  final String ticket;

  /// As last seen, for when the server cannot be reached.
  final List<String> names;

  Map<String, dynamic> toJson() => {
    'server': '$server',
    'ticket': ticket,
    'names': names,
  };
}

/// Keeps the tickets of this device and what was last typed into the forms.
class TicketStore extends ChangeNotifier {
  TicketStore(this._storage, {required this.usualServer, this.alerts}) {
    if (alerts case final alerts?) unawaited(tickets().then(alerts.setGames));
  }

  final TextStorage _storage;

  /// Told about every change. Null where there are no notifications.
  final TurnAlerts? alerts;

  /// For those who have never chosen one.
  final Uri usualServer;

  static const _tickets = 'online.tickets';
  static const _server = 'online.server', _name = 'online.name';

  Future<void> _last = Future.value();

  Future<List<OnlineTicket>> tickets() async {
    try {
      return await _load();
    } on Object {
      return [];
    }
  }

  /// Throws if the storage does not answer, so nothing is replaced then.
  Future<List<OnlineTicket>> _load() async {
    final text = await _storage.read(_tickets);
    if (text == null) return [];
    try {
      return [
        for (final t in jsonDecode(text) as List)
          OnlineTicket.fromJson(t as Map<String, dynamic>),
      ];
    } on Object {
      return [];
    }
  }

  /// Newest first. Replaces an entry with the same ticket.
  Future<void> add(OnlineTicket ticket) => _change(
    (list) => [ticket, ...list.where((t) => t.ticket != ticket.ticket)],
  );

  Future<void> remove(String ticket) =>
      _change((list) => [...list.where((t) => t.ticket != ticket)]);

  /// Remembers the names without changing the order.
  Future<void> rename(String ticket, List<String> names) => _change(
    (list) => [
      for (final t in list)
        t.ticket == ticket ? OnlineTicket(t.server, ticket, names: names) : t,
    ],
  );

  // One change after another, so none gets lost.
  Future<void> _change(List<OnlineTicket> Function(List<OnlineTicket>) change) {
    final done = _last.then((_) async {
      final list = change(await _load());
      await _storage.write(
        _tickets,
        jsonEncode([for (final t in list) t.toJson()]),
      );
      unawaited(alerts?.setGames(list));
      notifyListeners();
    });
    _last = done.catchError((_) {});
    return done;
  }

  Future<String> lastServer() async => await _read(_server) ?? '$usualServer';
  Future<String> lastName() async => await _read(_name) ?? '';

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key);
    } on Object {
      return null;
    }
  }

  Future<void> remember(Uri server, String name) async {
    try {
      await _storage.write(_server, '$server');
      await _storage.write(_name, name);
    } on Object {
      // Then it is only forgotten.
    }
  }

  /// The tickets and the name, for a [Backup].
  List<BackupPart> get backupParts => [
    BackupPart(
      'tickets',
      export: () async => [for (final t in await _load()) t.toJson()],
      import: (data) => _import(objectsIn(data)),
    ),
    BackupPart(
      'name',
      export: lastName,
      import: (data) async {
        if (data is String && data.isNotEmpty && (await lastName()).isEmpty) {
          await _storage.write(_name, data);
        }
        return 0;
      },
    ),
  ];

  /// Adds the tickets that are not here yet. Returns how many.
  Future<int> _import(List<Map<String, dynamic>> tickets) async {
    final read = <OnlineTicket>[];
    for (final j in tickets) {
      try {
        final t = OnlineTicket.fromJson(j);
        // Lists are only checked when they are looked at.
        final names = [...t.names];
        if (serverAddress('${t.server}') == t.server) {
          read.add(OnlineTicket(t.server, t.ticket, names: names));
        }
      } on Object {
        continue;
      }
    }
    var count = 0;
    await _change((list) {
      final known = {for (final t in list) t.ticket};
      final added = [
        for (final t in read)
          if (known.add(t.ticket)) t,
      ];
      count = added.length;
      return [...list, ...added];
    });
    return count;
  }
}
