import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:turn_frame/turn_frame.dart';

import '../l10n/frame_localizations.dart';
import 'dialogs.dart';
import 'qr_view.dart';

/// Whether the device has a menu for passing something on to another app.
bool get canShare => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Opens that menu for [text]. Tests replace it.
Future<void> Function(String text) shareText = _share;

Future<void> _share(String text) =>
    const MethodChannel('turn_frame/files').invokeMethod<void>('share', text);

class CopyButton extends StatelessWidget {
  const CopyButton(this.link, {super.key});

  /// A [GameLink] or a link of the game itself.
  final Object link;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    return OutlinedButton.icon(
      icon: const Icon(Icons.copy),
      label: Text(l.copyLink),
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: '$link'));
        if (context.mounted) showMessage(context, l.copied);
      },
    );
  }
}

/// Passes [text] on to an app of the player's choice. Only where [canShare].
class ShareButton extends StatelessWidget {
  const ShareButton(this.text, {super.key});

  /// What the other person reads, with the link in it.
  final String text;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: const Icon(Icons.share),
    label: Text(FrameLocalizations.of(context).share),
    onPressed: () => shareText(text),
  );
}

/// Shows the link to a seat, for another device or another person.
Future<void> shareTicket(BuildContext context, String title, GameLink link) =>
    showDialog<void>(
      context: context,
      builder: (context) {
        final l = FrameLocalizations.of(context);
        return AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              QrView('$link'),
              const SizedBox(height: 16),
              Text(l.ticketWarning),
              const SizedBox(height: 16),
              CopyButton(link),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.close),
            ),
          ],
        );
      },
    );
