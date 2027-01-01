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

/// Something that can be more or less, such as how loud it is. The [key] is
/// also the one in the storage, so it must never change.
class Level {
  const Level(this.key, {this.initially = 1});
  final String key;
  final double initially;

  /// Less than this, a switch is meant for.
  static const min = 0.1;
}

/// One of several [options]. They are kept as text. Neither they nor the
/// [key], which is also the one in the storage, must ever change.
class OneOf {
  const OneOf(this.key, this.options, {required this.initially});
  final String key, initially;
  final List<String> options;
}

/// Whether the app is light or dark.
class LookChoice extends OneOf {
  const LookChoice(String key, {super.initially = system})
    : super(key, const [system, light, dark]);

  /// As the device.
  static const system = 'system';
  static const light = 'light', dark = 'dark';

  /// For the `themeMode` of the app.
  ThemeMode modeIn(Settings settings) => switch (settings.choice(this)) {
    light => ThemeMode.light,
    dark => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

/// What the player likes, on this device.
class Settings extends ChangeNotifier {
  Settings(
    this._storage,
    List<Toggle> toggles, {
    List<Level> levels = const [],
    List<OneOf> choices = const [],
  }) {
    ready = _load(toggles, levels, choices);
  }

  /// When everything has been read.
  late final Future<void> ready;

  final TextStorage _storage;
  final Map<String, bool> _values = {};
  final Map<String, double> _levels = {};
  final Map<String, String> _choices = {};

  bool operator [](Toggle t) => _values[t.key] ?? t.initially;

  /// Where the slider stands, from [Level.min] to 1.
  double level(Level v) => _levels[v.key] ?? v.initially;

  void setLevel(Level v, double value) {
    _levels[v.key] = value;
    notifyListeners();
    unawaited(_storage.write(v.key, '$value').catchError((_) {}));
  }

  String choice(OneOf c) => _choices[c.key] ?? c.initially;

  void choose(OneOf c, String option) {
    _choices[c.key] = option;
    notifyListeners();
    unawaited(_storage.write(c.key, option).catchError((_) {}));
  }

  Future<void> _load(
    List<Toggle> toggles,
    List<Level> levels,
    List<OneOf> choices,
  ) async {
    try {
      for (final t in toggles) {
        final text = await _storage.read(t.key);
        // What was switched in the meantime is newer.
        if (text != null) _values.putIfAbsent(t.key, () => text != 'off');
      }
      for (final v in levels) {
        final value = double.tryParse(await _storage.read(v.key) ?? '');
        if (value == null || !value.isFinite) continue;
        _levels.putIfAbsent(v.key, () => value.clamp(Level.min, 1));
      }
      for (final c in choices) {
        final text = await _storage.read(c.key);
        if (c.options.contains(text)) _choices.putIfAbsent(c.key, () => text!);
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

/// Light, dark or as the device.
class LookSetting extends StatelessWidget {
  const LookSetting(this.settings, this.look, {super.key});
  final Settings settings;
  final LookChoice look;

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SegmentedButton(
        showSelectedIcon: false,
        segments: [
          for (final (option, icon, name) in [
            (LookChoice.system, Icons.brightness_auto_outlined, l.lookSystem),
            (LookChoice.light, Icons.light_mode_outlined, l.lookLight),
            (LookChoice.dark, Icons.dark_mode_outlined, l.lookDark),
          ])
            ButtonSegment(value: option, icon: Icon(icon), label: Text(name)),
        ],
        selected: {settings.choice(look)},
        onSelectionChanged: (s) => settings.choose(look, s.single),
      ),
    );
  }
}

/// How loud something is.
class SettingSlider extends StatelessWidget {
  const SettingSlider(
    this.settings,
    this.level, {
    super.key,
    required this.name,
    this.enabled = true,
    this.onDone,
  });

  final Settings settings;
  final Level level;

  /// Read out, and shown before the slider.
  final String name;
  final bool enabled;

  /// The player has let go of it.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        Expanded(flex: 2, child: ExcludeSemantics(child: Text(name))),
        Expanded(
          flex: 3,
          child: Slider(
            value: settings.level(level),
            min: Level.min,
            divisions: 9,
            label: '${(100 * settings.level(level)).round()} %',
            semanticFormatterCallback: (x) => '$name ${(100 * x).round()} %',
            onChanged: enabled ? (x) => settings.setLevel(level, x) : null,
            onChangeEnd: (_) => onDone?.call(),
          ),
        ),
      ],
    ),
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
