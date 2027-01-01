import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

/// Wakes the app of a player through a UnifiedPush service of their choice.
///
/// The message is always the same and says nothing: the app then asks this
/// server what is new. So the service learns nothing about the game.
class Pusher {
  Pusher({this.allowLocal = false}) {
    _client
      ..connectionTimeout = _timeout
      ..connectionFactory = _connect;
  }

  /// Whether services in the own network may be used, also unencrypted.
  /// Players choose the address, so without this they could make the server
  /// send requests to devices they cannot reach themselves.
  final bool allowLocal;

  static const _timeout = Duration(seconds: 10);
  final _client = HttpClient();

  /// Whether [address] may be used at all. Where it leads to is checked anew
  /// with every message.
  bool accepts(String address) {
    if (address.length > 1000) return false;
    final uri = Uri.tryParse(address);
    return uri != null &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        (uri.isScheme('https') || allowLocal && uri.isScheme('http'));
  }

  /// False if the address is no longer valid.
  Future<bool> wake(String address) async {
    final request = await _client.postUrl(Uri.parse(address));
    request
      ..followRedirects = false
      // Services insist on these, although there is nothing to encrypt.
      ..headers.set('content-encoding', 'aes128gcm')
      ..headers.set('ttl', '86400')
      ..headers.set('urgency', 'high')
      ..headers.contentType = ContentType.binary
      ..contentLength = 1
      ..add(const [0x31]);
    final response = await request.close().timeout(_timeout);
    // Whatever the answer says, only the status counts.
    unawaited(response.listen(null).cancel());
    return response.statusCode != HttpStatus.notFound &&
        response.statusCode != HttpStatus.gone;
  }

  void close() => _client.close(force: true);

  /// Connects to the very address that was checked, so a name cannot lead
  /// somewhere else a moment later.
  Future<ConnectionTask<Socket>> _connect(
    Uri uri,
    String? proxyHost,
    int? proxyPort,
  ) async {
    final all = await InternetAddress.lookup(uri.host).timeout(_timeout);
    final address = all.where((a) => allowLocal || isPublic(a)).firstOrNull;
    if (address == null) {
      throw SocketException('${uri.host} is not in the internet');
    }
    final task = await Socket.startConnect(address, uri.port);
    if (!uri.isScheme('https')) return task;
    return ConnectionTask.fromSocket(
      task.socket.then((s) => SecureSocket.secure(s, host: uri.host)),
      task.cancel,
    );
  }
}

/// Whether [address] belongs to the internet and not to a private network.
bool isPublic(InternetAddress address) {
  final b = address.rawAddress;
  if (b.length == 4) {
    return switch (b[0]) {
      0 || 10 || 127 || >= 224 => false,
      100 => b[1] < 64 || b[1] > 127,
      169 => b[1] != 254,
      172 => b[1] < 16 || b[1] > 31,
      192 => b[1] != 168 && !(b[1] == 0 && b[2] == 0),
      198 => b[1] != 18 && b[1] != 19,
      _ => true,
    };
  }
  // Addresses that stand for one of the older kind.
  bool starts(List<int> prefix) =>
      Iterable<int>.generate(prefix.length).every((i) => b[i] == prefix[i]);
  if (starts([0, 0x64, 0xff, 0x9b, 0, 0, 0, 0, 0, 0, 0, 0])) {
    return isPublic(
      InternetAddress.fromRawAddress(Uint8List.fromList(b.sublist(12))),
    );
  }
  // All of the internet is in 2000::/3, and 2002::/16 leads elsewhere.
  return b[0] & 0xe0 == 0x20 && !starts([0x20, 0x02]);
}

/// What a server remembers about whom to wake. Kept with the games, so that
/// nobody is forgotten because of a restart.
abstract interface class WakeStore {
  /// Attempts before an app is left to its own checks.
  static const maxTries = 5;

  /// Where the app of a player can be woken, if anywhere.
  String? pushAddress(int game, int seat);

  /// Players who still have to be told something.
  List<({int game, int seat})> get toWake;

  void woken(int game, int seat);

  /// Gives up after [maxTries].
  void notWoken(int game, int seat);

  /// Forgets an address that is no longer valid.
  void removePush(String address);
}

/// Wakes players and tries again what did not work.
class Waker {
  Waker(this._store, {bool allowLocal = false, this.onError})
    : _pusher = Pusher(allowLocal: allowLocal);

  final WakeStore _store;
  final Pusher _pusher;
  final void Function(Object error)? onError;
  Timer? _timer;
  bool _stopped = false;

  /// Messages on their way, and whether there was news meanwhile.
  final Map<(int, int), bool> _waking = {};

  bool accepts(String address) => _pusher.accepts(address);

  void start() {
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _wakeAll());
    _wakeAll();
  }

  /// Nothing touches the store after this.
  void stop() {
    _stopped = true;
    _timer?.cancel();
    _pusher.close();
  }

  void _wakeAll() {
    for (final (:game, :seat) in _store.toWake) {
      unawaited(wake(game, seat));
    }
  }

  /// Has the app of a player look at what is new in its games. Never throws.
  Future<void> wake(int game, int seat) async {
    if (_stopped) return;
    final address = _store.pushAddress(game, seat);
    if (address == null) return;
    final place = (game, seat);
    if (_waking.containsKey(place)) {
      _waking[place] = true;
      return;
    }
    _waking[place] = false;
    try {
      final known = await _pusher.wake(address);
      if (_stopped) return;
      if (!known) {
        _store.removePush(address);
      } else if (!_waking[place]!) {
        _store.woken(game, seat);
      }
    } on Object catch (e) {
      if (_stopped) return;
      // The app also asks from time to time.
      onError?.call(e);
      _store.notWoken(game, seat);
    } finally {
      if (_waking.remove(place)! && !_stopped) unawaited(wake(game, seat));
    }
  }
}
