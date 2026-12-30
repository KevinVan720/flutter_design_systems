/// How a component shows a text or an icon that an app gives it as a widget.
library;

import 'package:flutter/widgets.dart';

import '../icons.dart';

/// [child] with a default text style. A [Text] with its own style keeps that.
Widget carbonText(
  Widget child, {
  TextStyle? style,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
}) => DefaultTextStyle.merge(
  style: style,
  maxLines: maxLines,
  overflow: overflow,
  textAlign: textAlign,
  softWrap: softWrap,
  child: child,
);

/// The text of [slot] when it is a [Text], or null.
String? carbonTextOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// The reading direction of [text], by its first letter; [fallback] when that
/// has none.
TextDirection carbonTextDirection(String text, TextDirection fallback) {
  for (final rune in text.runes) {
    if ((rune >= 0x41 && rune <= 0x5A) ||
        (rune >= 0x61 && rune <= 0x7A) ||
        (rune >= 0xC0 && rune <= 0x24F) ||
        (rune >= 0x370 && rune <= 0x58F) ||
        (rune >= 0x3040 && rune <= 0x9FFF)) {
      return TextDirection.ltr;
    }
    if ((rune >= 0x590 && rune <= 0x8FF) ||
        (rune >= 0xFB1D && rune <= 0xFDFF) ||
        (rune >= 0xFE70 && rune <= 0xFEFF)) {
      return TextDirection.rtl;
    }
  }
  return fallback;
}

/// [icon] with a default size and colour.
Widget carbonIconAt(Widget icon, {double? size, Color? color}) =>
    IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: carbonIconSlot(icon),
    );

/// [slot] as a [CarbonIcon] when it is an [Icon], so that a small one has
/// Carbon's drawing for its size; any other widget stays as it is.
Widget carbonIconSlot(Widget slot) =>
    slot is Icon && slot is! CarbonIcon && slot.icon != null
    ? CarbonIcon(
        slot.icon!,
        key: slot.key,
        size: slot.size,
        color: slot.color,
        semanticLabel: slot.semanticLabel,
        textDirection: slot.textDirection,
        applyTextScaling: slot.applyTextScaling,
      )
    : slot;
