/// Tags, and the colours for good, bad and neutral.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';

import '../helpers/cap_label.dart';
import '../helpers/styled.dart';
import '../helpers/slots.dart';
import '../theme.dart';

/// What a tag, a badge, a banner or a status means, which gives it its colour.
enum MinimalTone {
  /// Nothing special: grey.
  neutral,

  /// New or current: the accent colour.
  primary,

  /// Good or done: green.
  success,

  /// Something to watch: amber.
  warning,

  /// Wrong or destructive: red.
  destructive,
}

/// The colours of a [MinimalTone].
@immutable
class MinimalToneColors {
  /// Colours given one by one.
  const MinimalToneColors({
    required this.foreground,
    required this.background,
    required this.indicator,
  });

  /// Text and icons.
  final Color foreground;

  /// The light tint behind them.
  final Color background;

  /// A dot, a bar or another small mark.
  final Color indicator;
}

/// Reads a tone's colours from the theme:
/// `t.tone(MinimalTone.warning).indicator`.
extension MinimalToneTheme on MinimalThemeData {
  /// The colours of [tone].
  MinimalToneColors tone(MinimalTone tone) => switch (tone) {
    // The neutral dot is the quiet ink, as its words are: the placeholder
    // ink (textTertiary) read as disabled, and in dark mode all but sank.
    MinimalTone.neutral => MinimalToneColors(
      foreground: mutedForeground,
      background: muted,
      indicator: mutedForeground,
    ),
    MinimalTone.primary => MinimalToneColors(
      foreground: primaryText,
      background: primarySubtle,
      indicator: primary,
    ),
    MinimalTone.success => MinimalToneColors(
      foreground: successText,
      background: successSubtle,
      indicator: success,
    ),
    MinimalTone.warning => MinimalToneColors(
      foreground: warningText,
      background: warningSubtle,
      indicator: warning,
    ),
    MinimalTone.destructive => MinimalToneColors(
      foreground: destructiveText,
      background: destructiveSubtle,
      indicator: destructive,
    ),
  };
}

/// A small label on something: "Paid", "New", "v2.4". It can't be pressed; for
/// that use a chip.
///
/// With [dot] it is grey with a coloured dot, for a category instead of a
/// status.
///
/// ```dart
/// MinimalTag(Text('Overdue'), tone: MinimalTone.destructive)
/// ```
///
/// ```dart
/// MinimalTag(Text('Bug'), dot: MinimalTone.destructive)
/// ```
class MinimalTag extends StatelessWidget {
  /// A tag labelled [label].
  const MinimalTag(
    this.label, {
    super.key,
    this.tone = MinimalTone.neutral,
    this.icon,
    this.dot,
    this.style,
  });

  /// The label.
  final Widget label;

  /// What it means, which gives it its colour.
  final MinimalTone tone;

  /// The colour of a dot before the label; the tag itself is then grey, and
  /// [tone] and [icon] are ignored.
  final MinimalTone? dot;

  /// An icon before the label.
  final Widget? icon;

  /// Its style, over [MinimalComponentThemes.tag].
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  /// The height of a tag at normal text size.
  static const double height = 20;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final mark = dot;
    final neutral = mark != null || tone == MinimalTone.neutral;
    final colors = t.tone(mark == null ? tone : MinimalTone.neutral);
    final so = RawStyleOf([style, t.components.tag], const {});
    final ink =
        so.foregroundColor ?? (mark == null ? colors.foreground : t.foreground);
    final glyph = icon;
    final shape = so.outline(t, RawCorner.extraSmall);
    final edge =
        so.side ??
        (so.sideColor != null || neutral
            ? minimalLineSide(so.sideColor ?? t.border, t.hairline)
            : null);
    // The glyph grows with the reader's text, as the words do; the dot is a
    // mark of colour and keeps its 6 px.
    final scale = MediaQuery.textScalerOf(context);
    return Container(
      constraints: so.boxConstraints(const BoxConstraints(minHeight: height)),
      padding:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(
            horizontal: _padX,
            vertical: MinimalSpacing.s2,
          ),
      decoration: minimalFrame(
        shape,
        fill: so.backgroundColor ?? colors.background,
        shadows: so.lift(t, null),
      ),
      // The neutral tag's hairline, inside its edge, so it stands as tall
      // and as tight as a toned tag.
      foregroundDecoration: edge == null
          ? null
          : minimalFrame(shape, side: edge),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mark != null) ...[
            Container(
              width: _dot,
              height: _dot,
              decoration: BoxDecoration(
                color: t.tone(mark).indicator,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox.square(dimension: MinimalSpacing.s4 + 1),
          ] else if (glyph != null) ...[
            minimalGlyph(
              glyph,
              size: scale.scale(so.iconSize ?? _glyph),
              color: so.iconColor ?? ink,
            ),
            const SizedBox.square(dimension: MinimalSpacing.s4),
          ],
          Flexible(
            child: minimalCapLabel(
              minimalText(
                label,
                style: so.text(t.caption.medium, ink),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The size of its icon.
  static const double _glyph = 12;

  /// The size of its dot.
  static const double _dot = 6;

  /// The side padding.
  static const double _padX = 6;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.neutral,
        ),
      )
      ..add(EnumProperty<MinimalTone>('dot', dot, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
