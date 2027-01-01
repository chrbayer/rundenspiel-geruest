/// Settings from the environment, so they fit into any container setup. All
/// names begin with the same [prefix]. What makes no sense throws a
/// [FormatException].
class Environment {
  const Environment(this.prefix, this._values);

  /// With the underscore at its end.
  final String prefix;
  final Map<String, String> _values;

  /// Null if it is missing or empty.
  String? text(String name) => switch (_values['$prefix$name']) {
    null || '' => null,
    final value => value,
  };

  int number(String name, int fallback) {
    final value = text(name);
    if (value == null) return fallback;
    return switch (int.tryParse(value)) {
      final n? when n >= 0 => n,
      _ => throw FormatException('$prefix$name must be a number: $value'),
    };
  }

  bool flag(String name) => switch (text(name)) {
    null || 'false' || '0' => false,
    'true' || '1' => true,
    final other => throw FormatException(
      '$prefix$name must be true or false: $other',
    ),
  };

  /// Two settings of which one makes no sense without the other.
  void belongTogether(String a, String b) {
    if ((text(a) == null) != (text(b) == null)) {
      throw FormatException('$prefix$a and $prefix$b belong together');
    }
  }
}
