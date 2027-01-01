import 'dart:io';

import 'package:test/test.dart';
import 'package:turn_frame_server/turn_frame_server.dart';

void main() {
  test('settings are read from the environment', () {
    const env = Environment('GAME_', {
      'GAME_PORT': '81',
      'GAME_PROXY': 'true',
      'GAME_EMPTY': '',
      'GAME_KEY': 'k',
      'PASSWORD': 'not ours',
    });
    expect(env.number('PORT', 80), 81);
    expect(env.number('EMPTY', 80), 80);
    expect((env.flag('PROXY'), env.flag('EMPTY')), (true, false));
    expect(env.text('PASSWORD'), isNull);
    expect(() => env.number('PROXY', 1), throwsFormatException);
    expect(() => env.flag('PORT'), throwsFormatException);
    expect(() => env.belongTogether('CERT', 'KEY'), throwsFormatException);
    env.belongTogether('CERT', 'EMPTY');
  });

  test('guessing is slowed down until the time is over', () async {
    final limiter = Limiter(2, const Duration(milliseconds: 50));
    limiter.add('a');
    expect(limiter.isBlocked('a'), isFalse);
    limiter.add('a');
    expect((limiter.isBlocked('a'), limiter.isBlocked('b')), (true, false));
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(limiter.isBlocked('a'), isFalse);
    limiter.tidy();
    expect(limiter.size, 0);
  });

  test('limits count networks, not single addresses of IPv6', () {
    expect(clientKey('2001:db8:1:2:3::4'), clientKey('2001:db8:1:2:ffff::'));
    expect(clientKey('2001:db8:1:2::'), isNot(clientKey('2001:db8:1:3::')));
    expect(clientKey('::ffff:10.0.0.1'), '10.0.0.1');
  });

  test('a server is healthy if it says so', () async {
    final server = await HttpServer.bind('127.0.0.1', 0);
    final port = server.port;
    var status = 200;
    server.listen(
      (r) => r.response
        ..statusCode = r.uri.path == '/api/health' ? status : 404
        ..close(),
    );
    expect(await isHealthy(port, secure: false), isTrue);
    status = 500;
    expect(await isHealthy(port, secure: false), isFalse);
    await server.close(force: true);
    expect(await isHealthy(port, secure: false), isFalse);
  });
}
