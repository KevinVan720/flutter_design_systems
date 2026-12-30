// A label as Cyberdeck sets it: a glyph and words, the words in condensed
// capitals (untracked right to left), centred on their capitals.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';
import 'words_room.dart';

/// [child] in the capitals of its language, if it is a [Text] and the theme has
/// [CyberdeckLettering.capitals]. A screen reader reads it as it was given.
Widget cyberdeckCaps(BuildContext context, Widget child) {
  if (child is! Text) return child;
  if (!CyberdeckTheme.of(context).textTheme.lettering.capitals) return child;
  final locale = child.locale ?? Localizations.maybeLocaleOf(context);
  final span = child.textSpan;
  if (child.data == null) {
    if (span == null) return child;
    return Text.rich(
      _capsOf(span, locale),
      key: child.key,
      style: child.style,
      textAlign: child.textAlign,
      maxLines: child.maxLines,
      overflow: child.overflow,
      softWrap: child.softWrap,
      textScaler: child.textScaler,
      semanticsLabel: child.semanticsLabel,
    );
  }
  final words = child.data!;
  return Text(
    upperCaseFor(words, locale),
    key: child.key,
    style: child.style,
    textAlign: child.textAlign,
    maxLines: child.maxLines,
    overflow: child.overflow,
    softWrap: child.softWrap,
    textScaler: child.textScaler,
    semanticsLabel: child.semanticsLabel ?? words,
  );
}

// [span]'s words in capitals, each span heard as written; its widgets as
// given.
InlineSpan _capsOf(InlineSpan span, Locale? locale) => switch (span) {
  TextSpan(:final text, :final children) => TextSpan(
    text: text == null ? null : upperCaseFor(text, locale),
    children: children == null
        ? null
        : [for (final c in children) _capsOf(c, locale)],
    style: span.style,
    recognizer: span.recognizer,
    mouseCursor: span.mouseCursor,
    onEnter: span.onEnter,
    onExit: span.onExit,
    semanticsLabel: span.semanticsLabel ?? text,
    semanticsIdentifier: span.semanticsIdentifier,
    locale: span.locale,
    spellOut: span.spellOut,
  ),
  _ => span,
};

/// The text [label] of an entry in [style], or its own widget [own].
///
/// ```dart
/// cyberdeckEntryLabel(entry.label, entry.labelWidget, style: theme.textTheme.body)
/// ```
Widget cyberdeckEntryLabel(String label, Widget? own, {TextStyle? style}) =>
    own == null
    ? Text(label, style: style)
    : DefaultTextStyle.merge(style: style, child: own);

/// The icon [own] of a row in a menu. If it has none and another row has one,
/// the space is kept.
Widget? cyberdeckIconColumn(Widget? own, Iterable<Widget?> icons) =>
    own ?? (icons.any((icon) => icon != null) ? const Icon(null) : null);

/// [child] in [style], and with [caps] in capitals if the theme has them. A
/// widget that isn't a [Text] has the style as its default.
Widget cyberdeckText(
  BuildContext context,
  Widget child, {
  required TextStyle style,
  bool caps = false,
  bool inherit = true,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
}) {
  final words = caps ? cyberdeckCaps(context, child) : child;
  if (!inherit) {
    return DefaultTextStyle(
      style: style,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
      textAlign: textAlign,
      softWrap: softWrap ?? true,
      child: words,
    );
  }
  return DefaultTextStyle.merge(
    style: style,
    maxLines: maxLines,
    overflow: overflow,
    textAlign: textAlign,
    softWrap: softWrap,
    child: words,
  );
}

/// The text of [slot], if it is a [Text], for a screen reader.
String? cyberdeckSemanticLabelOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// [base] with [own] over it.
TextStyle cyberdeckTextOf(TextStyle base, TextStyle? own) =>
    own == null ? base : base.merge(own);

/// [style] for a label: from right to left it has no letter spacing.
TextStyle cyberdeckLabelStyle(BuildContext context, TextStyle style) =>
    Directionality.of(context) == TextDirection.rtl
    ? style.copyWith(letterSpacing: 0)
    : style;

/// How many lines the label of a button can have: two, or three with a large
/// text size.
class CyberdeckLabelRoom {
  /// The lines of a label in [type].
  factory CyberdeckLabelRoom(BuildContext context, TextStyle type) {
    final scaler = MediaQuery.textScalerOf(context);
    return CyberdeckLabelRoom._(
      scaler.scale(type.fontSize ?? 14) * (type.height ?? 1.25),
      scaler.scale(16) > 20 ? 3 : 2,
    );
  }

  const CyberdeckLabelRoom._(this.line, this.lines);

  /// The height of a line.
  final double line;

  /// How many lines there can be.
  final int lines;

  /// The space above and below several lines in a button that is [height] high,
  /// at most 6.
  double spare(double height) => ((height - line) / 2).clamp(0, 6);
}

/// A label with an icon before or after it.
class CyberdeckLabel extends StatelessWidget {
  /// The label [child] in [color] and [style].
  const CyberdeckLabel({
    super.key,
    required this.color,
    required this.style,
    required this.child,
    this.icon,
    this.trailing,
    this.iconSize = 18,
    this.iconColor,
    this.gap = CyberdeckSpacing.small,
    this.caps = true,
    this.room,
    this.air = 0,
  });

  /// How many lines it can have; null is one.
  final CyberdeckLabelRoom? room;

  /// The space above and below several lines.
  final double air;

  /// The colour.
  final Color color;

  /// The style of the text.
  final TextStyle style;

  /// The text.
  final Widget child;

  /// The icon before the text.
  final Widget? icon;

  /// The icon after the text.
  final Widget? trailing;

  /// The size of the icons.
  final double iconSize;

  /// The colour of the icons; null takes [color].
  final Color? iconColor;

  /// The space between the icon and the text.
  final double gap;

  /// Whether the text is in capitals.
  final bool caps;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final room = this.room;
    final capitals = RawCapCenter(
      capHeightFactor: theme.textTheme.typeface.capHeight,
      child: caps ? cyberdeckCaps(context, child) : child,
    );
    final words = DefaultTextStyle(
      style: cyberdeckLabelStyle(context, style).copyWith(color: color),
      maxLines: room?.lines ?? 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      child: room == null
          ? capitals
          : CyberdeckWordsRoom(
              room: air,
              line: room.line,
              lines: switch (child) {
                Text(:final maxLines?) => maxLines,
                _ => room.lines,
              },
              child: capitals,
            ),
    );
    return IconTheme.merge(
      data: IconThemeData(
        color: iconColor ?? color,
        size: MediaQuery.textScalerOf(context).scale(iconSize),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[icon!, SizedBox(width: gap)],
          Flexible(child: words),
          if (trailing != null) ...[SizedBox(width: gap), trailing!],
        ],
      ),
    );
  }
}
