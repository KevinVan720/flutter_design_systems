part of '../checks.dart';

/// The status colours of one palette in light or dark mode, for
/// [DesignToneCheck].
@immutable
class DesignToneSet {
  /// Creates a set of status colours.
  const DesignToneSet({
    required this.palette,
    required this.brightness,
    required this.tones,
  });

  /// The name of the palette, for the messages.
  final String palette;

  /// Whether these are the colours of light or dark mode.
  final Brightness brightness;

  /// The status colours by name, such as info, success, warning and danger, as
  /// the design system paints them.
  final Map<String, Color> tones;
}

/// Finds status colours of a design system that are too much alike, such as
/// those for success and for a warning.
///
/// It compares every two in a palette, in Material's HCT colour space. Give it
/// the colours of each palette in light and dark mode:
///
/// ```dart
/// const DesignToneCheck(label: 'Mine').check([
///   for (final palette in ['warm', 'mint'])
///     for (final brightness in Brightness.values)
///       DesignToneSet(
///         palette: palette,
///         brightness: brightness,
///         tones: MyTones.of(palette, brightness),
///       ),
/// ]).verify();
/// ```
@immutable
class DesignToneCheck {
  /// Creates the check.
  const DesignToneCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
    this.minDistance = 24,
  }) : label = label ?? look ?? '';

  /// The name of what is checked, for the messages.
  final String label;

  /// The old name of [label].
  @Deprecated(_renamedToLabel)
  String get look => label;

  /// How far apart two colours must be, as [distance] measures it. Material's
  /// error red and an orange are about 25 apart.
  final double minDistance;

  /// The distance between [a] and [b] in HCT, from their tone, chroma and hue.
  static double distance(Color a, Color b) {
    final x = RawHct.fromColor(a);
    final y = RawHct.fromColor(b);
    final dt = x.tone - y.tone;
    final da =
        x.chroma * math.cos(x.hue * math.pi / 180) -
        y.chroma * math.cos(y.hue * math.pi / 180);
    final db =
        x.chroma * math.sin(x.hue * math.pi / 180) -
        y.chroma * math.sin(y.hue * math.pi / 180);
    return math.sqrt(dt * dt + da * da + db * db);
  }

  /// Compares the colours within each of [sets].
  DesignReport check(Iterable<DesignToneSet> sets) {
    final found = <String>[];
    for (final set in sets) {
      final when = set.brightness == Brightness.dark
          ? 'in dark mode'
          : 'in light mode';
      final names = set.tones.keys.toList();
      for (var i = 0; i < names.length; i++) {
        for (var j = i + 1; j < names.length; j++) {
          final a = set.tones[names[i]]!;
          final b = set.tones[names[j]]!;
          final d = distance(a, b);
          if (d >= minDistance) continue;
          found.add(
            '${set.palette} $when: ${names[i]} (${_hex(a)}) and ${names[j]} '
            '(${_hex(b)}) are ${d.round()} apart (at least '
            '${_px(minDistance)})',
          );
        }
      }
    }
    return DesignReport(label, found);
  }

  static String _hex(Color c) {
    final rgb = (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '#${rgb.toUpperCase()}';
  }
}
