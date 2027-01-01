import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/frame_localizations.dart';
import 'storage.dart';

/// Something that can be switched on and off. The [key] is also the one in
/// the storage, so it must never change.
class Toggle {
  const Toggle(this.key, {this.initially = true});
  final String key;
  final bool initially;
}

/// What the player likes, on this device.
class Settings extends ChangeNotifier {
  Settings(this._storage, List<Toggle> toggles) {
    unawaited(_load(toggles));
  }

  final TextStorage _storage;
  final Map<String, bool> _values = {};

  bool operator [](Toggle t) => _values[t.key] ?? t.initially;

  Future<void> _load(List<Toggle> toggles) async {
    try {
      for (final t in toggles) {
        final text = await _storage.read(t.key);
        // What was switched in the meantime is newer.
        if (text != null) _values.putIfAbsent(t.key, () => text != 'off');
      }
      notifyListeners();
    } on Object catch (e) {
      debugPrint('Settings not readable: $e');
    }
  }

  void toggle(Toggle t) {
    final on = _values[t.key] = !this[t];
    notifyListeners();
    // If that fails, it is only forgotten.
    unawaited(_storage.write(t.key, on ? 'on' : 'off').catchError((_) {}));
  }
}

/// A part of the [SettingsSheet].
class SettingsSection {
  const SettingsSection(this.title, this.children);
  final String title;
  final List<Widget> children;
}

/// What can be changed about the app. What is in there comes from the game.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({
    super.key,
    required this.changes,
    required this.sections,
  });

  /// The [sections] are built again whenever this changes.
  final Listenable changes;
  final List<SettingsSection> Function(BuildContext context) sections;

  static Future<void> open(
    BuildContext context, {
    required Listenable changes,
    required List<SettingsSection> Function(BuildContext context) sections,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.8,
    ),
    builder: (_) => SettingsSheet(changes: changes, sections: sections),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: ListenableBuilder(
        listenable: changes,
        builder: (context, _) => ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                FrameLocalizations.of(context).settings,
                style: text.headlineSmall,
              ),
            ),
            for (final section in sections(context)) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                child: Semantics(
                  header: true,
                  child: Text(section.title, style: text.titleMedium),
                ),
              ),
              ...section.children,
            ],
          ],
        ),
      ),
    );
  }
}

class SettingSwitch extends StatelessWidget {
  const SettingSwitch(
    this.settings,
    this.toggle, {
    super.key,
    required this.title,
    this.hint,
  });

  final Settings settings;
  final Toggle toggle;
  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: Text(title),
    subtitle: hint == null ? null : Text(hint!),
    value: settings[toggle],
    onChanged: (_) => settings.toggle(toggle),
  );
}

/// Leads to the licenses of everything in the app.
class LicensesTile extends StatelessWidget {
  const LicensesTile({
    super.key,
    required this.name,
    required this.version,
    required this.legalese,
    this.hint,
  });

  /// Of the app.
  final String name, version, legalese;
  final String? hint;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(FrameLocalizations.of(context).licenses),
    subtitle: hint == null ? null : Text(hint!),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => showLicensePage(
      context: context,
      applicationName: name,
      applicationVersion: version,
      applicationLegalese: legalese,
    ),
  );
}
