/// Whether this device can play Ogg files.
library;

export 'ogg_native.dart' if (dart.library.js_interop) 'ogg_web.dart';
