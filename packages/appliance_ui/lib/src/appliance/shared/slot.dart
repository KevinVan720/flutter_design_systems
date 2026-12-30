/// How components show the widgets of an app: a [Text] in Appliance's text
/// style, and any other widget as it is.
library;

import 'package:flutter/widgets.dart';

/// The text of [slot] when it is a [Text], for a screen reader; null for any
/// other widget.
String? applianceTextOf(Widget? slot) => switch (slot) {
  Text(:final String data) => data,
  Text(:final InlineSpan textSpan) => textSpan.toPlainText(),
  _ => null,
};

/// [slot] in a component: a [Text] is drawn by [words] in [style], with its own
/// style over it, and any other widget as it is.
Widget applianceSlot(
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

/// The label, help or error text of a field: [part], in the style of [slot]
/// when that is a [Text], or [slot] itself when it is another widget.
Widget? applianceFieldText(Widget? slot, Widget? part) => switch (slot) {
  null => part,
  Text(:final style?) when part != null => DefaultTextStyle.merge(
    style: style,
    child: part,
  ),
  Text() when part != null => part,
  _ => slot,
};

/// The hint of a field: [hint], or [hintText] in [style]; null when there is
/// neither.
Widget? applianceHint(Widget? hint, String? hintText, TextStyle style) {
  final slot = hint ?? (hintText == null ? null : Text(hintText));
  if (slot == null) return null;
  return applianceSlot(
    slot,
    style,
    (words, style) =>
        Text(words, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}
