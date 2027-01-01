import 'package:material_ui/material_ui.dart';

import '../l10n/frame_localizations.dart';

enum Answer { cancel, other, action }

/// Asks before something that cannot be undone. Needs a [title] or a [text].
Future<bool> confirm(
  BuildContext context, {
  String? title,
  String? text,
  required String action,
}) async =>
    await ask(context, title: title, text: text, action: action) ==
    Answer.action;

/// Like [confirm], with an [other] way out.
Future<Answer> ask(
  BuildContext context, {
  String? title,
  String? text,
  required String action,
  String? other,
}) async {
  final l = FrameLocalizations.of(context);
  final answer = await showDialog<Answer>(
    context: context,
    builder: (context) => AlertDialog(
      // Long texts must stay legible on small phones.
      scrollable: true,
      title: title == null ? null : Text(title),
      content: text == null ? null : Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, Answer.cancel),
          child: Text(l.cancel),
        ),
        if (other != null)
          TextButton(
            onPressed: () => Navigator.pop(context, Answer.other),
            child: Text(other),
          ),
        FilledButton(
          onPressed: () => Navigator.pop(context, Answer.action),
          child: Text(action),
        ),
      ],
    ),
  );
  return answer ?? Answer.cancel;
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
