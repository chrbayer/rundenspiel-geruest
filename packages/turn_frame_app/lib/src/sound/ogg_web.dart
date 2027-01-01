import 'package:web/web.dart';

/// Safari has learned it only lately.
bool get playsOgg =>
    HTMLAudioElement().canPlayType('audio/ogg; codecs="vorbis"').isNotEmpty;
