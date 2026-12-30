/// [StudioSlotText] and helpers for components that take their text as a widget.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The text of a component that takes a widget for it. A [Text] gets [style] and the other properties here where it
/// sets none itself. Any other widget stands as it is, with [style] as its default text style.
///
/// ```dart
/// const StudioSlotText(Text('Play'), style: TextStyle(fontSize: 12), maxLines: 1)
/// ```
class StudioSlotText extends StatelessWidget {
  /// [child] as the text of a component.
  const StudioSlotText(
    this.child, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
  });

  /// A [Text] or any other widget.
  final Widget child;

  /// The text style. What the [Text] sets itself comes first.
  final TextStyle? style;

  /// The strut, when the [Text] sets none.
  final StrutStyle? strutStyle;

  /// The alignment, when the [Text] sets none.
  final TextAlign? textAlign;

  /// Whether it wraps, when the [Text] doesn't say.
  final bool? softWrap;

  /// What happens to text that doesn't fit, when the [Text] doesn't say.
  final TextOverflow? overflow;

  /// The text scaler, when the [Text] sets none.
  final TextScaler? textScaler;

  /// The most lines, when the [Text] sets no limit.
  final int? maxLines;

  /// The text for a screen reader, when the [Text] sets none.
  final String? semanticsLabel;

  /// How the width is measured, when the [Text] doesn't say.
  final TextWidthBasis? textWidthBasis;

  /// How the line height is used, when the [Text] doesn't say.
  final TextHeightBehavior? textHeightBehavior;

  @override
  Widget build(BuildContext context) {
    final words = child;
    if (words is Text) {
      final merged = style == null ? words.style : style!.merge(words.style);
      final span = words.textSpan;
      if (words.data == null && span != null) {
        return Text.rich(
          span,
          key: words.key,
          style: merged,
          strutStyle: words.strutStyle ?? strutStyle,
          textAlign: words.textAlign ?? textAlign,
          textDirection: words.textDirection,
          locale: words.locale,
          softWrap: words.softWrap ?? softWrap,
          overflow: words.overflow ?? overflow,
          textScaler: words.textScaler ?? textScaler,
          maxLines: words.maxLines ?? maxLines,
          semanticsLabel: words.semanticsLabel ?? semanticsLabel,
          textWidthBasis: words.textWidthBasis ?? textWidthBasis,
          textHeightBehavior: words.textHeightBehavior ?? textHeightBehavior,
          selectionColor: words.selectionColor,
        );
      }
      return Text(
        words.data ?? '',
        key: words.key,
        style: merged,
        strutStyle: words.strutStyle ?? strutStyle,
        textAlign: words.textAlign ?? textAlign,
        textDirection: words.textDirection,
        locale: words.locale,
        softWrap: words.softWrap ?? softWrap,
        overflow: words.overflow ?? overflow,
        textScaler: words.textScaler ?? textScaler,
        maxLines: words.maxLines ?? maxLines,
        semanticsLabel: words.semanticsLabel ?? semanticsLabel,
        textWidthBasis: words.textWidthBasis ?? textWidthBasis,
        textHeightBehavior: words.textHeightBehavior ?? textHeightBehavior,
        selectionColor: words.selectionColor,
      );
    }
    Widget shown = words;
    if (style?.color case final color?) {
      shown = IconTheme.merge(
        data: IconThemeData(color: color),
        child: shown,
      );
    }
    return DefaultTextStyle.merge(
      style: style,
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      child: shown,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<StrutStyle>(
          'strutStyle',
          strutStyle,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<TextAlign>('textAlign', textAlign, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('softWrap', softWrap, defaultValue: null))
      ..add(
        EnumProperty<TextOverflow>('overflow', overflow, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<TextScaler>(
          'textScaler',
          textScaler,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(
        StringProperty('semanticsLabel', semanticsLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<TextWidthBasis>(
          'textWidthBasis',
          textWidthBasis,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextHeightBehavior>(
          'textHeightBehavior',
          textHeightBehavior,
          defaultValue: null,
        ),
      );
  }
}

/// The plain text of a [Text], a [RichText], a [Row] or a [Column]; null for any other widget.
///
/// ```dart
/// studioPlainText(const Text('Save')) == 'Save'
/// ```
String? studioPlainText(Widget? words) => switch (words) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  RichText(:final text) => text.toPlainText(),
  StudioSlotText(:final child) => studioPlainText(child),
  Flex(:final children) => switch ([
    for (final c in children) ?studioPlainText(c),
  ].join(' ')) {
    '' => null,
    final words => words,
  },
  _ => null,
};

/// [words] when it is given, else a [Text] of [text], else null.
///
/// ```dart
/// studioTextOr(null, 'Name')
/// ```
Widget? studioTextOr(Widget? words, String? text) =>
    words ?? (text == null ? null : Text(text));

/// [words] as part of a longer text, in [style], with [prefix] and [suffix] round the text of a plain [Text].
///
/// ```dart
/// Text.rich(studioSpanOf(const Text('dB'), prefix: ' '))
/// ```
InlineSpan studioSpanOf(
  Widget words, {
  TextStyle? style,
  String prefix = '',
  String suffix = '',
}) {
  TextStyle? over(TextStyle? own) => style == null ? own : style.merge(own);
  switch (words) {
    case Text(:final data?, style: final own):
      return TextSpan(text: '$prefix$data$suffix', style: over(own));
    case Text(:final textSpan?, style: final own):
      return TextSpan(
        style: over(own),
        children: [
          if (prefix.isNotEmpty) TextSpan(text: prefix),
          textSpan,
          if (suffix.isNotEmpty) TextSpan(text: suffix),
        ],
      );
    default:
      return TextSpan(
        style: style,
        children: [
          if (prefix.isNotEmpty) TextSpan(text: prefix),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: StudioSlotText(words, style: style),
          ),
          if (suffix.isNotEmpty) TextSpan(text: suffix),
        ],
      );
  }
}
