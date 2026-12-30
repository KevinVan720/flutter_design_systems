import 'package:flutter/widgets.dart';

/// The text of a [Text] widget; null for any other widget. It is used as the name for a screen reader or for typing in
/// a list.
String? brutalTextOf(Widget? slot) => switch (slot) {
  Text(:final String data) => data,
  Text(:final InlineSpan textSpan) => textSpan.toPlainText(),
  _ => null,
};

/// A widget that the app gives as a label or a title.
///
/// A plain [Text] is drawn by [words], with its own style over [style]. Any other widget stays as it is, with [style],
/// [maxLines] and [overflow] as its default text style and [iconSize] for its icons.
Widget brutalSlot(
  Widget slot,
  TextStyle style,
  Widget Function(String words, TextStyle style) words, {
  int? maxLines,
  TextOverflow? overflow,
  double? iconSize,
}) {
  if (slot case Text(:final String data, style: final own)) {
    final drawn = words(data, own == null ? style : style.merge(own));
    return slot.maxLines == null &&
            slot.overflow == null &&
            slot.softWrap == null &&
            slot.textAlign == null
        ? drawn
        : DefaultTextStyle.merge(
            maxLines: slot.maxLines,
            overflow: slot.overflow,
            softWrap: slot.softWrap,
            textAlign: slot.textAlign,
            child: drawn,
          );
  }
  return DefaultTextStyle.merge(
    style: style,
    maxLines: maxLines,
    overflow: overflow,
    child: IconTheme.merge(
      data: IconThemeData(color: style.color, size: iconSize),
      child: slot,
    ),
  );
}
