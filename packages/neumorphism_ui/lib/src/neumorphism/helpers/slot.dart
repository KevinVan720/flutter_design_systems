// A part's content slot: a widget the app gives (a title, a label, a note), drawn in the part's words when it is a
// Text and laid out as given otherwise.
import 'package:flutter/widgets.dart';

/// The text of a [Text]; null for any other widget. A component needs it for a screen reader, or to find an entry by
/// typing.
String? neumorphicStringOf(Widget? slot) => switch (slot) {
  Text(:final String data) => data,
  Text(:final InlineSpan textSpan) => textSpan.toPlainText(),
  _ => null,
};

/// Draws the content that a component got. A [Text] takes the values here where it sets none itself. Any other widget
/// stays as it is, with [style] as its default text style and the colour of [style] for its icons.
Widget neumorphicText(
  Widget slot, {
  Key? key,
  TextStyle? style,
  StrutStyle? strutStyle,
  TextAlign? textAlign,
  TextDirection? textDirection,
  bool? softWrap,
  TextOverflow? overflow,
  TextScaler? textScaler,
  int? maxLines,
  String? semanticsLabel,
  TextWidthBasis? textWidthBasis,
  TextHeightBehavior? textHeightBehavior,
}) {
  TextStyle? merged(TextStyle? own) =>
      own == null ? style : style?.merge(own) ?? own;
  if (slot case Text(:final data?)) {
    return Text(
      data,
      key: key ?? slot.key,
      style: merged(slot.style),
      strutStyle: slot.strutStyle ?? strutStyle,
      textAlign: slot.textAlign ?? textAlign,
      textDirection: slot.textDirection ?? textDirection,
      locale: slot.locale,
      softWrap: slot.softWrap ?? softWrap,
      overflow: slot.overflow ?? overflow,
      textScaler: slot.textScaler ?? textScaler,
      maxLines: slot.maxLines ?? maxLines,
      semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
      semanticsIdentifier: slot.semanticsIdentifier,
      textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
      textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
      selectionColor: slot.selectionColor,
    );
  }
  if (slot case Text(:final textSpan?)) {
    return Text.rich(
      textSpan,
      key: key ?? slot.key,
      style: merged(slot.style),
      strutStyle: slot.strutStyle ?? strutStyle,
      textAlign: slot.textAlign ?? textAlign,
      textDirection: slot.textDirection ?? textDirection,
      locale: slot.locale,
      softWrap: slot.softWrap ?? softWrap,
      overflow: slot.overflow ?? overflow,
      textScaler: slot.textScaler ?? textScaler,
      maxLines: slot.maxLines ?? maxLines,
      semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
      semanticsIdentifier: slot.semanticsIdentifier,
      textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
      textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
      selectionColor: slot.selectionColor,
    );
  }
  final laid = DefaultTextStyle.merge(
    key: key,
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    textWidthBasis: textWidthBasis,
    child: style?.color == null
        ? slot
        : IconTheme.merge(
            data: IconThemeData(color: style!.color),
            child: slot,
          ),
  );
  return semanticsLabel == null
      ? laid
      : Semantics(
          label: semanticsLabel,
          child: ExcludeSemantics(child: laid),
        );
}

/// A [Text] with [text]; null for null.
Widget? neumorphicTextOf(String? text) => text == null ? null : Text(text);

/// The widget from [builder] if [slot] is a plain [Text], or else [slot] itself.
Widget neumorphicTextOr(Widget slot, Widget Function(String text) builder) =>
    switch (slot) {
      Text(:final data?) => builder(data),
      _ => slot,
    };

/// The [slot] as a span in a line of text. Any widget but a plain [Text] becomes a [WidgetSpan].
InlineSpan neumorphicSpanOf(Widget slot) => switch (slot) {
  Text(:final data?, :final style) => TextSpan(text: data, style: style),
  Text(:final textSpan?) => textSpan,
  _ => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: slot,
  ),
};
