/// Reads QR codes with the camera. A package of its own, as it brings the
/// permission for the camera into the app.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:turn_frame_app/turn_frame_app.dart';

const _channel = MethodChannel('turn_frame/scanner');

/// Only Android has a scanner. Elsewhere players use the link.
bool get canScan => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Scans any QR code. Null if the player went back, or cannot use the camera
/// and has been told so. The [prompt] is shown below the picture.
Future<String?> scanText(BuildContext context, {String? prompt}) async {
  final l = FrameLocalizations.of(context);
  try {
    return await _channel.invokeMethod<String>('scan', prompt ?? l.scan);
  } on PlatformException catch (e) {
    debugPrint('Scanner: $e');
    if (context.mounted) showMessage(context, l.scanDenied);
    return null;
  }
}

class ScanButton extends StatelessWidget {
  const ScanButton({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.qr_code_scanner),
    label: Text(FrameLocalizations.of(context).scan),
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
  );
}
