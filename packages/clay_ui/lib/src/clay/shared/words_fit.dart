/// Measures text, so that a component can keep a long word in one line, also in
/// a large text size.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

final _gaps = RegExp(r'\s+');

/// The width of the longest word of [texts] in [style], or with [whole] the
/// width of the longest text.
double clayWidestWord(
  BuildContext context,
  Iterable<String> texts,
  TextStyle style, {
  bool whole = false,
}) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  );
  final drawn = DefaultTextStyle.of(context).style.merge(style);
  var widest = 0.0;
  for (final text in texts) {
    for (final word in whole ? [text] : text.split(_gaps)) {
      if (word.isEmpty) continue;
      painter
        ..text = TextSpan(text: word, style: drawn)
        ..layout();
      widest = math.max(widest, painter.width);
    }
  }
  painter.dispose();
  return widest;
}

/// [scaler], made smaller so that a word that is [widest] wide fits into
/// [maxWidth].
TextScaler clayScalerToFit(
  TextScaler scaler, {
  required double fontSize,
  required double widest,
  required double maxWidth,
}) {
  if (widest <= maxWidth || widest <= 0 || maxWidth <= 1) return scaler;
  // A pixel spare: text widths round, and a word a hair too wide breaks.
  final factor = scaler.scale(fontSize) / fontSize * (maxWidth - 1) / widest;
  return TextScaler.linear(factor);
}
