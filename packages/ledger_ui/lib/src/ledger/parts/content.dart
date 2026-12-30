// A content slot's words. A part that sets its words in Ledger's lettering
// does so for a Text child, and lays out any other widget as given under the
// same text style.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show upperCaseFor;

/// The text of a widget, if it is a [Text]; otherwise null.
///
/// ```dart
/// ledgerTextOf(const Text('Rent')) == 'Rent'
/// ```
String? ledgerTextOf(Widget? slot) => switch (slot) {
  Text(data: final data?) => data,
  Text(textSpan: final span?) => span.toPlainText(),
  _ => null,
};

/// Whether [slot] is null or an empty [Text].
bool ledgerBlank(Widget? slot) =>
    slot == null || (ledgerTextOf(slot)?.isEmpty ?? false);

/// A widget as a span of a line; with [upper] a [Text] is in capitals, which a
/// screen reader reads as it was written.
///
/// ```dart
/// TextSpan(
///   style: t.label,
///   children: [
///     ledgerSpanOf(
///       const Text('Due'),
///       upper: true,
///       locale: Localizations.maybeLocaleOf(context),
///     ),
///   ],
/// )
/// ```
InlineSpan ledgerSpanOf(Widget slot, {bool upper = false, Locale? locale}) =>
    switch (slot) {
      Text(data: final data?, :final style) => TextSpan(
        text: upper ? upperCaseFor(data, slot.locale ?? locale) : data,
        style: style,
        semanticsLabel: slot.semanticsLabel ?? (upper ? data : null),
      ),
      Text(textSpan: final span?, :final style) => TextSpan(
        style: style,
        children: [span],
      ),
      _ => WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: slot,
      ),
    };

/// Whether there is a widget in [span].
bool ledgerSpanHoldsWidget(InlineSpan span) {
  var found = false;
  span.visitChildren((s) {
    if (s is WidgetSpan) found = true;
    return !found;
  });
  return found;
}

/// A widget in the text style of a component; what a [Text] sets itself wins.
///
/// With [upper] a [Text] is in capitals, which a screen reader reads as it was
/// written.
///
/// ```dart
/// ledgerText(const Text('Rent'), style: t.rowTitle, maxLines: 1)
/// ```
Widget ledgerText(
  Widget slot, {
  bool upper = false,
  Key? key,
  TextStyle? style,
  StrutStyle? strutStyle,
  TextAlign? textAlign,
  TextDirection? textDirection,
  Locale? locale,
  bool? softWrap,
  TextOverflow? overflow,
  TextScaler? textScaler,
  int? maxLines,
  String? semanticsLabel,
  TextWidthBasis? textWidthBasis,
  TextHeightBehavior? textHeightBehavior,
}) {
  if (slot is Text) {
    final own = slot.style;
    final merged = style == null || own == null
        ? style ?? own
        : style.merge(own);
    final span = slot.textSpan;
    if (slot.data == null && span != null) {
      return Text.rich(
        span,
        key: slot.key ?? key,
        style: merged,
        strutStyle: slot.strutStyle ?? strutStyle,
        textAlign: slot.textAlign ?? textAlign,
        textDirection: slot.textDirection ?? textDirection,
        locale: slot.locale ?? locale,
        softWrap: slot.softWrap ?? softWrap,
        overflow: slot.overflow ?? overflow,
        textScaler: slot.textScaler ?? textScaler,
        maxLines: slot.maxLines ?? maxLines,
        semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
        textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
        textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
        selectionColor: slot.selectionColor,
      );
    }
    Text set(String words, {Key? key, String? said}) => Text(
      words,
      key: key,
      style: merged,
      strutStyle: slot.strutStyle ?? strutStyle,
      textAlign: slot.textAlign ?? textAlign,
      textDirection: slot.textDirection ?? textDirection,
      locale: slot.locale ?? locale,
      softWrap: slot.softWrap ?? softWrap,
      overflow: slot.overflow ?? overflow,
      textScaler: slot.textScaler ?? textScaler,
      maxLines: slot.maxLines ?? maxLines,
      semanticsLabel: slot.semanticsLabel ?? semanticsLabel ?? said,
      textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
      textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
      selectionColor: slot.selectionColor,
    );
    final words = slot.data!;
    if (!upper) return set(words, key: slot.key ?? key);
    // The capitals are the language's where the text stands.
    return Builder(
      key: slot.key ?? key,
      builder: (context) => set(
        upperCaseFor(
          words,
          slot.locale ?? locale ?? Localizations.maybeLocaleOf(context),
        ),
        said: words,
      ),
    );
  }
  return KeyedSubtree(
    key: key,
    child: DefaultTextStyle.merge(
      style: style,
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      textHeightBehavior: textHeightBehavior,
      child: slot,
    ),
  );
}

/// A widget for Flutter's inspector: a [Text] by its text, any other by its
/// type.
///
/// ```dart
/// ledgerSlotProperty('label', const Text('Save'))
/// ```
DiagnosticsProperty<Widget> ledgerSlotProperty(
  String name,
  Widget? slot, {
  Object? defaultValue = kNoDefaultValue,
}) => DiagnosticsProperty<Widget>(
  name,
  slot,
  description: switch (ledgerTextOf(slot)) {
    final words? => '"$words"',
    null => slot?.toStringShort(),
  },
  defaultValue: defaultValue,
);
