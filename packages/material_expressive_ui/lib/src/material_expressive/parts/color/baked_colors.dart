/// Makes the colours of a theme from its values.
library;

import 'package:flutter/widgets.dart';

import '../../color.dart';
import '../themes/baked_theme.dart';

/// The colours of a theme in light and dark mode, by the names of their roles.
@immutable
class ExpressiveBakedColors {
  /// The colours in [light] and [dark] mode.
  const ExpressiveBakedColors({
    required this.light,
    required this.dark,
    this.statusLight = const <String, int>{},
    this.statusDark = const <String, int>{},
    this.atContrast = const <String, ExpressiveBakedColors>{},
  });

  /// The colours in light mode.
  final Map<String, int> light;

  /// The colours in dark mode.
  final Map<String, int> dark;

  /// The colours for success and warnings in light mode; empty when the theme
  /// has none.
  final Map<String, int> statusLight;

  /// The colours for success and warnings in dark mode; empty when the theme
  /// has none.
  final Map<String, int> statusDark;

  /// The colours at other contrast levels, such as `'0.5'`; empty when there
  /// are none.
  final Map<String, ExpressiveBakedColors> atContrast;
}

/// The name of a contrast level.
String _contrastKey(double contrast) => contrast == contrast.truncateToDouble()
    ? contrast.toInt().toString()
    : contrast.toString();

/// Whether the theme has colours for this [contrast].
bool expressiveBakedAtContrast(ExpressiveBakedTheme baked, double contrast) =>
    contrast == baked.contrast ||
    baked.colors.atContrast.containsKey(_contrastKey(contrast));

/// The colour of shadows, the same in every theme.
const Color _shadow = Color(0xFF000000);

/// The colours of a theme in light or dark mode, at its own contrast or at
/// [contrast].
///
/// Throws a [StateError] when the theme has no colours for that contrast, or
/// when a role is missing.
ExpressiveColorScheme expressiveResolveColors(
  ExpressiveBakedTheme baked,
  Brightness brightness, {
  double? contrast,
}) {
  var colors = baked.colors;
  if (contrast != null && contrast != baked.contrast) {
    final at = colors.atContrast[_contrastKey(contrast)];
    if (at == null) {
      throw StateError(
        'The baked theme "${baked.id}" has no colours at contrast $contrast '
        '(baked: ${[_contrastKey(baked.contrast), ...colors.atContrast.keys].join(', ')}).',
      );
    }
    colors = at;
  }
  return expressiveColorsFromArgb(
    brightness == Brightness.dark ? colors.dark : colors.light,
    'The baked theme "${baked.id}"',
  );
}

/// The colours in [roles].
///
/// Throws a [StateError] with the name [owner] when a role is missing or
/// unknown.
ExpressiveColorScheme expressiveColorsFromArgb(
  Map<String, int> roles,
  String owner,
) {
  final known = ExpressiveColorRole.values.map((role) => role.name).toSet();
  final extra = roles.keys.where((name) => !known.contains(name));
  if (extra.isNotEmpty) {
    throw StateError('$owner has unknown roles ${extra.join(', ')}.');
  }
  return ExpressiveColorScheme.fromRoles((role) {
    final argb = roles[role.name];
    if (argb == null) throw StateError('$owner has no role ${role.name}.');
    return Color(argb);
  }, shadow: _shadow);
}
