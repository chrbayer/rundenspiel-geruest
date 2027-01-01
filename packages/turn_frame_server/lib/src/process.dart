import 'dart:async';
import 'dart:io';

/// Completes when somebody wants the program to end.
Future<void> untilStopped() {
  final stop = Completer<void>();
  for (final signal in [ProcessSignal.sigterm, ProcessSignal.sigint]) {
    signal.watch().listen((_) {
      if (!stop.isCompleted) stop.complete();
    });
  }
  return stop.future;
}

/// Whether the server on this [port] of the same computer answers. For the
/// health check of a container, which has no other tools.
Future<bool> isHealthy(int port, {required bool secure}) async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 3)
    // The certificate is made out to the public name, not to this address.
    ..badCertificateCallback = (_, _, _) => true;
  try {
    final request = await client.getUrl(
      Uri.parse('${secure ? 'https' : 'http'}://127.0.0.1:$port/api/health'),
    );
    final response = await request.close();
    return response.statusCode == HttpStatus.ok;
  } on Object {
    return false;
  } finally {
    client.close(force: true);
  }
}
