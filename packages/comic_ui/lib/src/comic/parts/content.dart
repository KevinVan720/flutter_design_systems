// A content slot's words. A part that sets its words in the look's lettering (cap centring, upper case, ellipsis)
// does so for a Text child, and lays out any other widget as given under the same text style.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show upperCaseFor;

/// The text of [child] when it is a [Text]; null for any other widget.
String? comicTextOf(Widget? child) => switch (child) {
  Text(data: final data?) => data,
  Text(textSpan: final span?) => span.toPlainText(),
  _ => null,
};

/// [child] with [style] and the other settings of a [Text], where it has none
/// of its own.
///
/// A widget that isn't a [Text] gets them as its default text style. With
/// [capitals] the text is in capital letters, but a screen reader reads it as
/// it is written.
Widget comicText(
  Widget child,
  TextStyle? style, {
  bool capitals = false,
  String Function(String words)? transform,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  TextHeightBehavior? textHeightBehavior,
  TextScaler? textScaler,
  String? semanticsLabel,
}) {
  if (child is Text && child.data != null) {
    final words = child.data!;
    Text set(String shown, {Key? key}) => Text(
      shown,
      key: key,
      style: style == null || child.style == null
          ? style ?? child.style
          : style.merge(child.style),
      strutStyle: child.strutStyle,
      textAlign: child.textAlign ?? textAlign,
      textDirection: child.textDirection,
      locale: child.locale,
      softWrap: child.softWrap ?? softWrap,
      overflow: child.overflow ?? overflow,
      textScaler: child.textScaler ?? textScaler,
      maxLines: child.maxLines ?? maxLines,
      semanticsLabel:
          child.semanticsLabel ??
          semanticsLabel ??
          (shown == words ? null : words),
      textWidthBasis: child.textWidthBasis,
      textHeightBehavior: child.textHeightBehavior ?? textHeightBehavior,
      selectionColor: child.selectionColor,
    );
    if (capitals) {
      return Builder(
        key: child.key,
        builder: (context) => set(
          upperCaseFor(
            words,
            child.locale ?? Localizations.maybeLocaleOf(context),
          ),
        ),
      );
    }
    return set(transform == null ? words : transform(words), key: child.key);
  }
  return DefaultTextStyle.merge(
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    child: child,
  );
}

/// [words] in capital letters, as the language of [locale] writes them.
String comicUpper(String words, [Locale? locale]) =>
    upperCaseFor(words, locale);
