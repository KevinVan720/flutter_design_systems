import 'package:flutter/painting.dart';

import 'scale.dart';
import 'theme.dart';

// Not exported.

final Expando<SpectrumThemeData> _sized = Expando<SpectrumThemeData>();
final Expando<SpectrumThemeData> _strong = Expando<SpectrumThemeData>();

/// [data] drawn at [scale]. Asked for one it gave, it gives that one back.
SpectrumThemeData spectrumAt(SpectrumThemeData data, SpectrumScale scale) {
  if (data.scale == scale && data.textTheme.scale == scale) return data;
  final known = _sized[data];
  if (known != null && known.scale == scale) return known;
  return _sized[data] = data.copyWith(
    scale: scale,
    textTheme: data.textTheme.at(scale),
  );
}

/// [data] for someone who asks their system for more contrast: its colours are
/// [SpectrumColors.strong] and its words follow them. Asked for one it gave, it
/// gives that one back.
SpectrumThemeData spectrumStrong(SpectrumThemeData data) {
  final known = _strong[data];
  if (known != null) return known;
  final was = data.colors;
  final colors = was.strong;
  TextStyle inked(TextStyle style) => style.color == was.body
      ? style.copyWith(color: colors.body)
      : style.color == was.heading
      ? style.copyWith(color: colors.heading)
      : style.color == was.detail
      ? style.copyWith(color: colors.detail)
      : style;
  final strong = colors == was
      ? data
      : data.copyWith(colors: colors, textTheme: data.textTheme.map(inked));
  _strong[strong] = strong;
  return _strong[data] = strong;
}
