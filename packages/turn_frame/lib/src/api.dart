import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import 'legal.dart';

/// The server refused a request. Each game has its own reasons.
class ServerException implements Exception {
  const ServerException(this.reason);

  /// The name of the reason, as the server has sent it.
  final String reason;

  /// Given by every server for what it does not understand.
  static const badRequest = 'badRequest';

  @override
  String toString() => 'ServerException: $reason';
}

/// The server cannot be reached, or something else answers at its address.
class Unreachable implements Exception {
  const Unreachable();
}

/// A long random text that nobody can guess.
String newKey() {
  final random = Random.secure();
  return base64Url.encode([for (var i = 0; i < 24; i++) random.nextInt(256)]);
}

/// Requests outside of a running game that are the same for every game. A
/// game adds its own with [post] and [takeSeat].
class FrameApi {
  FrameApi(
    this.server, {
    required this.version,
    http.Client? client,
    this.pause = const Duration(seconds: 2),
  }) : _client = client ?? http.Client();

  /// Ends in a slash, see `serverAddress`.
  final Uri server;

  /// Of the messages. App and server have to agree.
  final int version;
  final http.Client _client;

  /// How long to wait before asking for a seat again.
  final Duration pause;

  static const _timeout = Duration(seconds: 20);

  /// Whether creating a game takes a password.
  Future<bool> needsPassword() async =>
      (await post('info', {}))['password'] as bool;

  /// Who runs the server and what it does with data, in [language] if it
  /// can. Empty if the server does not say.
  Future<List<LegalPage>> legal(String language) async => [
    for (final page
        in (await post('legal', {'language': language}))['pages'] as List)
      LegalPage.fromJson(page as Map<String, dynamic>),
  ];

  /// Returns the ticket of the new player.
  Future<String> join(String code, String name) =>
      takeSeat('join', {'code': code, 'name': name});

  /// Joins a game that is open for all. Returns the ticket of the new player.
  Future<String> joinOpen(String id, String name) =>
      takeSeat('joinOpen', {'id': id, 'name': name});

  /// Computers take the open seats.
  Future<void> start(String ticket) => post('start', {'ticket': ticket});

  /// Leaves a game that has not started. Its creator ends it for all.
  Future<void> leave(String ticket) => post('leave', {'ticket': ticket});

  /// Invalidates the ticket of [seat] and returns a new one.
  Future<String> replaceTicket(String ticket, int seat) async =>
      (await post('replace', {'ticket': ticket, 'seat': seat}))['ticket']
          as String;

  /// Asks for a seat and returns its ticket.
  ///
  /// The ticket is made up here, so the same request can be sent again if the
  /// answer got lost, for example because the server was just restarted.
  /// Otherwise a seat would be taken by somebody who does not know of it.
  Future<String> takeSeat(String action, Map<String, dynamic> body) async {
    final ticket = newKey();
    for (var attempt = 1; ; attempt++) {
      try {
        final answer = await post(action, {...body, 'ticket': ticket});
        return answer['ticket'] as String;
      } on Unreachable {
        if (attempt == 3) rethrow;
        await Future<void>.delayed(pause);
      }
    }
  }

  void close() => _client.close();

  /// Throws a [ServerException] or [Unreachable].
  Future<Map<String, dynamic>> post(
    String action,
    Map<String, dynamic> body,
  ) async {
    final Object? answer;
    try {
      final response = await _client
          .post(
            server.resolve('api/$action'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({...body, 'version': version}),
          )
          .timeout(_timeout);
      answer = jsonDecode(utf8.decode(response.bodyBytes));
    } on Object {
      throw const Unreachable();
    }
    if (answer is! Map<String, dynamic>) throw const Unreachable();
    if (answer['error'] case final error?) throw ServerException('$error');
    return answer;
  }
}
