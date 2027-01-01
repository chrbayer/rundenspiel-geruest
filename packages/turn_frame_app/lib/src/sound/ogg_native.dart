import 'package:flutter/foundation.dart';

/// Windows needs an extra package for it.
bool get playsOgg => defaultTargetPlatform != TargetPlatform.windows;
