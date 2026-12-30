// A content slot's words. A part that sets its words in Civic's lettering
// does so for a Text child, and lays out any other widget as given under the
// same text style.
import 'package:flutter/widgets.dart';

/// The text of [slot] when it is a [Text]; else null.
String? civicTextOf(Widget? slot) => switch (slot) {
  Text(data: final data?) => data,
  Text(textSpan: final span?) => span.toPlainText(),
  _ => null,
};

/// [slot] in [style]. A style of its own wins.
Widget civicText(
  Widget slot,
  TextStyle? style, {
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  String? semanticsLabel,
}) {
  if (slot is Text) {
    final merged = style == null || slot.style == null
        ? style ?? slot.style
        : style.merge(slot.style);
    final span = slot.textSpan;
    if (slot.data == null && span != null) {
      return Text.rich(
        span,
        key: slot.key,
        style: merged,
        strutStyle: slot.strutStyle,
        textAlign: slot.textAlign ?? textAlign,
        textDirection: slot.textDirection,
        locale: slot.locale,
        softWrap: slot.softWrap ?? softWrap,
        overflow: slot.overflow ?? overflow,
        textScaler: slot.textScaler,
        maxLines: slot.maxLines ?? maxLines,
        semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
        textWidthBasis: slot.textWidthBasis,
        textHeightBehavior: slot.textHeightBehavior,
        selectionColor: slot.selectionColor,
      );
    }
    return Text(
      slot.data!,
      key: slot.key,
      style: merged,
      strutStyle: slot.strutStyle,
      textAlign: slot.textAlign ?? textAlign,
      textDirection: slot.textDirection,
      locale: slot.locale,
      softWrap: slot.softWrap ?? softWrap,
      overflow: slot.overflow ?? overflow,
      textScaler: slot.textScaler,
      maxLines: slot.maxLines ?? maxLines,
      semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
      textWidthBasis: slot.textWidthBasis,
      textHeightBehavior: slot.textHeightBehavior,
      selectionColor: slot.selectionColor,
    );
  }
  return DefaultTextStyle.merge(
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    child: slot,
  );
}
