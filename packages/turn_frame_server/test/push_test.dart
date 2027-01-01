import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:turn_frame_server/turn_frame_server.dart';

class _Store implements WakeStore {
  final addresses = <(int, int), String>{};
  final tries = <(int, int), int>{};

  @override
  String? pushAddress(int game, int seat) => addresses[(game, seat)];
  @override
  List<({int game, int seat})> get toWake => [
    for (final (game, seat) in tries.keys) (game: game, seat: seat),
  ];
  @override
  void woken(int game, int seat) => tries.remove((game, seat));
  @override
  void notWoken(int game, int seat) =>
      tries.update((game, seat), (n) => n + 1, ifAbsent: () => 1);
  @override
  void removePush(String address) =>
      addresses.removeWhere((_, a) => a == address);
}

void main() {
  late _Store store;
  setUp(() => store = _Store());

  /// A push service that answers with [status].
  Future<(String, List<String>)> service({int status = 201}) async {
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => http.close(force: true));
    final got = <String>[];
    http.listen((r) async {
      final body = await utf8.decoder.bind(r).join();
      got.add('${r.uri.path} $body ${r.headers.value('ttl')}');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      r.response.statusCode = status;
      await r.response.close();
    });
    return ('http://127.0.0.1:${http.port}', got);
  }

  Waker waker({bool local = true, void Function(Object)? onError}) {
    final waker = Waker(store, allowLocal: local, onError: onError);
    addTearDown(waker.stop);
    return waker;
  }

  test('the message says nothing, and news meanwhile are not lost', () async {
    final (address, got) = await service();
    store
      ..addresses[(1, 0)] = '$address/anna'
      ..tries[(1, 0)] = 1;
    final w = waker();
    final first = w.wake(1, 0);
    await w.wake(1, 0);
    await w.wake(1, 1);
    await first;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(got, ['/anna 1 86400', '/anna 1 86400']);
    expect(store.tries, isEmpty);
  });

  test('what was left over is done at the start', () async {
    final (address, got) = await service();
    store
      ..addresses[(7, 2)] = address
      ..tries[(7, 2)] = 1;
    waker().start();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(got, hasLength(1));
    expect(store.tries, isEmpty);
  });

  test('failures are counted, and dead addresses forgotten', () async {
    final errors = <Object>[];
    final w = waker(onError: errors.add);
    store.addresses[(1, 0)] = 'http://127.0.0.1:1/';
    await w.wake(1, 0);
    expect(store.tries[(1, 0)], 1);
    expect(errors, hasLength(1));
    final (address, _) = await service(status: 410);
    store.addresses[(2, 0)] = address;
    await w.wake(2, 0);
    expect(store.addresses.keys, [(1, 0)]);
  });

  test('the server is not sent into its own network', () async {
    final (address, got) = await service();
    final w = waker(local: false);
    expect(w.accepts(address), isFalse);
    expect(w.accepts('https://u:p@example.org/'), isFalse);
    expect(w.accepts('file:///etc/passwd'), isFalse);
    expect(w.accepts('https://${'a' * 1000}.org/'), isFalse);
    expect(w.accepts('https://ntfy.sh/x?up=1'), isTrue);
    await expectLater(
      Pusher().wake(address.replaceFirst('127.0.0.1', 'localhost')),
      throwsA(isA<SocketException>()),
    );
    expect(got, isEmpty);

    for (final (text, public) in [
      ('8.8.8.8', true),
      ('172.32.0.1', true),
      ('100.63.0.1', true),
      ('2a00:1450:4001::1', true),
      ('127.0.0.1', false),
      ('10.1.2.3', false),
      ('172.31.0.1', false),
      ('192.168.1.1', false),
      ('169.254.169.254', false),
      ('100.64.0.1', false),
      ('0.0.0.0', false),
      ('224.0.0.1', false),
      ('::1', false),
      ('::', false),
      ('::ffff:127.0.0.1', false),
      ('64:ff9b::7f00:1', false),
      ('64:ff9b::808:808', true),
      ('2002:7f00:1::', false),
      ('fd00::1', false),
      ('fe80::1', false),
    ]) {
      expect(isPublic(InternetAddress(text)), public, reason: text);
    }
  });
}
