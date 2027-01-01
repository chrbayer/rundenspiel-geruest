import 'package:flutter/widgets.dart';
import 'package:turn_frame/client.dart';

import '../l10n/frame_localizations.dart';
import 'dialogs.dart';
import 'frame.dart';

/// Runs a request and shows why it failed. Returns null in that case. [A] is
/// what the game has given to [Frame.openApi].
Future<T?> request<T, A extends FrameApi>(
  BuildContext context,
  Uri server,
  Future<T> Function(A api) action, {
  void Function(String reason)? onRefused,
}) async {
  final l = FrameLocalizations.of(context), frame = Frame.of(context);
  final api = frame.openApi(server) as A;
  try {
    return await action(api);
  } on ServerException catch (e) {
    onRefused?.call(e.reason);
    if (context.mounted) showMessage(context, frame.refusal(e.reason));
  } on Unreachable {
    if (context.mounted) showMessage(context, l.unreachable);
  } finally {
    api.close();
  }
  return null;
}
