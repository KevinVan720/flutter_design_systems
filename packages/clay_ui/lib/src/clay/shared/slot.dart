import 'package:flutter/widgets.dart';

/// The text of a [slot] that is a [Text]; null for another widget.
String? clayTextOf(Widget? slot) => switch (slot) {
  Text(:final String data) => data,
  Text(:final InlineSpan textSpan) => textSpan.toPlainText(),
  _ => null,
};

/// The text that a [slot] shows, which can differ from what a screen reader reads.
String? clayDrawnTextOf(Widget? slot) => switch (slot) {
  Text(:final InlineSpan textSpan) => textSpan.toPlainText(
    includeSemanticsLabels: false,
  ),
  _ => clayTextOf(slot),
};

/// [slot] in [style]: a [Text] is drawn by [words], and any other widget gets the style and an icon theme in its
/// colour.
Widget claySlot(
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

/// The text of a field: [part] in the style of [slot] if that is a [Text], or else [slot] as given. Without a slot it
/// is [part].
Widget? clayFieldText(Widget? slot, Widget? part) => switch (slot) {
  null => part,
  Text(:final style?) when part != null => DefaultTextStyle.merge(
    style: style,
    child: part,
  ),
  _ when part != null => part,
  _ => slot,
};
