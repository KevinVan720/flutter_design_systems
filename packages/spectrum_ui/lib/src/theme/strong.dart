import 'package:flutter/painting.dart';

import 'colors.dart';
import 'scale.dart';
import 'text_theme.dart';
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
  final now = data.colors.strong;
  final strong = now == data.colors ? data : data.copyWith(colors: now);
  _strong[strong] = strong;
  return _strong[data] = strong;
}

/// [text] with the inks of [was] turned into those of [now]; a colour the app
/// set stays.
SpectrumTextTheme spectrumRecolored(
  SpectrumTextTheme text,
  SpectrumColors was,
  SpectrumColors now,
) {
  Color body(SpectrumColors c) => c.body;
  Color heading(SpectrumColors c) => c.heading;
  Color detail(SpectrumColors c) => c.detail;
  // Its own ink first: two of them may be the same.
  SpectrumTypeSizes inked(
    SpectrumTypeSizes sizes,
    Color Function(SpectrumColors c) own,
  ) => sizes.map((style) {
    for (final ink in [own, body, heading, detail]) {
      if (style.color == ink(was)) return style.copyWith(color: ink(now));
    }
    return style;
  });

  return text.copyWith(
    ui: inked(text.ui, body),
    body: inked(text.body, body),
    title: inked(text.title, heading),
    heading: inked(text.heading, heading),
    detail: inked(text.detail, detail),
    code: inked(text.code, body),
  );
}
