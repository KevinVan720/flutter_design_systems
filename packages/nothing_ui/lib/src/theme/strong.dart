import 'package:flutter/painting.dart';

import 'colors.dart';
import 'shape.dart';
import 'text_theme.dart';
import 'theme.dart';

// Not exported.

final Expando<NothingThemeData> _compact = Expando<NothingThemeData>();
final Expando<NothingThemeData> _strong = Expando<NothingThemeData>();

/// The theme [data] with the text sizes of [density].
NothingThemeData nothingAt(NothingThemeData data, NothingDensity density) {
  if (density == NothingDensity.standard) return data;
  final known = _compact[data];
  if (known != null) return known;
  final small = data.copyWith(
    density: density,
    textTheme: data.textTheme.compact,
  );
  _compact[small] = small;
  return _compact[data] = small;
}

/// The theme [data] for the system setting for more contrast.
NothingThemeData nothingStrong(NothingThemeData data) {
  final known = _strong[data];
  if (known != null) return known;
  final strong = _stronger(data);
  _strong[strong] = strong;
  return _strong[data] = strong;
}

NothingThemeData _stronger(NothingThemeData data) {
  final now = data.colors.strong;
  return now == data.colors ? data : data.copyWith(colors: now);
}

/// A copy of [text] with the colours of [was] replaced by those of [now].
NothingTextTheme nothingRecolored(
  NothingTextTheme text,
  NothingColors was,
  NothingColors now,
) {
  TextStyle inked(TextStyle style) => switch (style.color) {
    final own when own == was.inkMuted => style.copyWith(color: now.inkMuted),
    final own when own == was.ink => style.copyWith(color: now.ink),
    _ => style,
  };
  return text.map(inked);
}
