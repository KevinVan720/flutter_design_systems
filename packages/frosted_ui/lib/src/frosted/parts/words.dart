import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWholeLetters, upperCaseFor;

import '../theme.dart';
import 'cap.dart';
import 'styled.dart';

/// Shows [words] in the text style [look], with the style that a component
/// above sets ([FrostedPartContentStyle]). A [Text] keeps its own style. With
/// [cap] its capital letters are in the middle of its box
/// ([frostedCapCentred]). For Frosted's own components.
Widget frostedText(
  BuildContext context,
  Widget words,
  TextStyle look, {
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  bool cap = false,
  bool snapped = false,
}) {
  final style = FrostedPartContentStyle.textStyleOf(context, look);
  // Where a page's words take the backdrop's ink (FrostedPageForeground), the words
  // take the ink of where they stand: the page's, or a fill's own.
  if (FrostedPageForegroundScope.maybeOf(context) != null) {
    return Builder(
      builder: (here) => _set(
        words,
        FrostedPageForegroundScope.reink(here, style),
        maxLines: maxLines,
        overflow: overflow,
        textAlign: textAlign,
        softWrap: softWrap,
        cap: cap,
        snapped: snapped,
      ),
    );
  }
  return _set(
    words,
    style,
    maxLines: maxLines,
    overflow: overflow,
    textAlign: textAlign,
    softWrap: softWrap,
    cap: cap,
    snapped: snapped,
  );
}

Widget _set(
  Widget words,
  TextStyle style, {
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  bool cap = false,
  bool snapped = false,
}) {
  if (words is Text) {
    final own = words.style;
    final merged = own == null ? style : style.merge(own);
    final text = words.textSpan == null
        ? Text(
            words.data ?? '',
            key: words.key,
            style: merged,
            strutStyle: words.strutStyle,
            textAlign: words.textAlign ?? textAlign,
            textDirection: words.textDirection,
            locale: words.locale,
            softWrap: words.softWrap ?? softWrap,
            overflow: words.overflow ?? overflow,
            textScaler: words.textScaler,
            maxLines: words.maxLines ?? maxLines,
            semanticsLabel: words.semanticsLabel,
            semanticsIdentifier: words.semanticsIdentifier,
            textWidthBasis: words.textWidthBasis,
            textHeightBehavior: words.textHeightBehavior,
            selectionColor: words.selectionColor,
          )
        : Text.rich(
            words.textSpan!,
            key: words.key,
            style: merged,
            strutStyle: words.strutStyle,
            textAlign: words.textAlign ?? textAlign,
            textDirection: words.textDirection,
            locale: words.locale,
            softWrap: words.softWrap ?? softWrap,
            overflow: words.overflow ?? overflow,
            textScaler: words.textScaler,
            maxLines: words.maxLines ?? maxLines,
            semanticsLabel: words.semanticsLabel,
            semanticsIdentifier: words.semanticsIdentifier,
            textWidthBasis: words.textWidthBasis,
            textHeightBehavior: words.textHeightBehavior,
            selectionColor: words.selectionColor,
          );
    // A label that may be cut keeps the feet of its letters: most of them are
    // set on lines lower than DM Sans' own.
    if (!cap) {
      return text.maxLines == null ? text : RawWholeLetters(child: text);
    }
    return snapped ? frostedCapCentredSnapped(text) : frostedCapCentred(text);
  }
  return DefaultTextStyle(
    style: style,
    maxLines: maxLines,
    overflow: overflow ?? TextOverflow.clip,
    textAlign: textAlign ?? TextAlign.start,
    softWrap: softWrap ?? true,
    child: words,
  );
}

/// The text of [words] when it is a [Text], for a screen reader or a search;
/// otherwise null. For Frosted's own components.
String? frostedPlainText(Widget? words) => switch (words) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  _ => null,
};

/// The [words] in capital letters, with the rules of [locale]. A screen reader
/// reads them as they were written. Only a [Text] changes.
Widget frostedUpper(Widget words, {Locale? locale}) => switch (words) {
  Text(data: final data?) => Text(
    upperCaseFor(data, locale),
    key: words.key,
    style: words.style,
    maxLines: words.maxLines,
    overflow: words.overflow,
    textAlign: words.textAlign,
    softWrap: words.softWrap,
    semanticsLabel: words.semanticsLabel ?? data,
  ),
  _ => words,
};

/// The [words] as a part of a line of text in [style]. Another widget than a
/// [Text] stays as it is.
InlineSpan frostedSpan(Widget words, TextStyle style) => switch (words) {
  Text(data: final data?) => TextSpan(
    text: data,
    style: style.merge(words.style),
    semanticsLabel: words.semanticsLabel,
  ),
  Text(textSpan: final span?) => TextSpan(
    style: style.merge(words.style),
    children: [span],
  ),
  _ => WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: DefaultTextStyle.merge(style: style, child: words),
  ),
};
