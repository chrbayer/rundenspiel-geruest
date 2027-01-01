import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:turn_frame/client.dart';

void main() {
  final server = Uri.parse('https://play.example.org/wrs/');
  const ticket = 'abcdefghijklmnopqrstuvwxyz012345';

  group('links', () {
    test('lead to the same place again', () {
      for (final link in [
        GameLink.join(server, 'ABC234'),
        GameLink.ticket(server, ticket),
      ]) {
        for (final text in ['$link', '${link.appUri('game')}', ' $link ']) {
          final parsed = GameLink.parse(text)!;
          expect(
            (parsed.server, parsed.code, parsed.ticket),
            (link.server, link.code, link.ticket),
            reason: text,
          );
        }
      }
    });

    test('hide what is secret from the server', () {
      expect(
        Uri.parse('${GameLink.ticket(server, ticket)}').removeFragment(),
        server,
      );
    });

    test('can be only a code or a path of the web app', () {
      expect(GameLink.parse('abc 234')!.code, 'ABC234');
      final link = GameLink.parse('/join/ABC234', here: server)!;
      expect((link.server, link.code), (server, 'ABC234'));
      for (final text in ['', '/', 'ABC23', 'https://example.org/']) {
        expect(GameLink.parse(text, here: server), isNull, reason: text);
      }
    });
  });

  test('addresses are completed', () {
    for (final (typed, full) in [
      ('play.example.org', 'https://play.example.org/'),
      ('192.168.1.10:8080', 'http://192.168.1.10:8080/'),
      ('nas', 'http://nas/'),
      ('http://play.example.org/wrs', 'http://play.example.org/wrs/'),
    ]) {
      expect('${serverAddress(typed)}', full);
    }
    expect(serverAddress(' '), isNull);
    expect(serverAddress('ftp://example.org'), isNull);
  });

  group('requests', () {
    FrameApi api(http.Response Function(String path, Map body) answer) =>
        FrameApi(
          server,
          version: 7,
          pause: Duration.zero,
          client: MockClient(
            (r) async => answer(r.url.path, jsonDecode(r.body) as Map),
          ),
        );

    test('tell the version', () async {
      final a = api((path, body) {
        expect(path, '/wrs/api/info');
        expect(body, {'version': 7});
        return http.Response('{"password": true}', 200);
      });
      expect(await a.needsPassword(), isTrue);
    });

    test('for a seat are repeated with the same ticket', () async {
      final tickets = <Object?>[];
      final a = api((_, body) {
        tickets.add(body['ticket']);
        return tickets.length < 3
            ? http.Response('restarting', 502)
            : http.Response(jsonEncode({'ticket': body['ticket']}), 200);
      });
      expect(await a.join('ABC234', 'Anna'), tickets.first);
      expect(tickets, hasLength(3));
      expect(tickets.toSet(), hasLength(1));
    });

    test('tell why they failed', () {
      expect(
        api((_, _) => http.Response('{"error": "tooLate"}', 200)).start(ticket),
        throwsA(
          isA<ServerException>().having((e) => e.reason, 'reason', 'tooLate'),
        ),
      );
      for (final text in ['', 'hello', '[]']) {
        expect(
          api((_, _) => http.Response(text, 200)).start(ticket),
          throwsA(isA<Unreachable>()),
        );
      }
    });

    test('bring the legal pages', () async {
      const page = LegalPage('Imprint', [(title: 'Who', text: 'Me')]);
      final a = api(
        (_, body) => http.Response(
          jsonEncode({
            'pages': [page.toJson()],
          }),
          200,
        ),
      );
      final pages = await a.legal('en');
      expect(pages.single.toJson(), page.toJson());
    });
  });
}
