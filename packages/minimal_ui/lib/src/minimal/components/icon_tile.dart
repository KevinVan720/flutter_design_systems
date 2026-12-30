import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/styled.dart';
import '../component_themes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'tag.dart';

/// An icon on a small square, such as for a setting at the start of its row.
///
/// ```dart
/// MinimalListTile(title: Text('Notifications'), leading: MinimalIconTile(Icon(LucideIcons.bell)))
/// ```
class MinimalIconTile extends StatelessWidget {
  /// [icon] on a square.
  const MinimalIconTile(
    this.icon, {
    super.key,
    this.tone = MinimalTone.neutral,
    this.size,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// What it means, which gives it its colour.
  final MinimalTone tone;

  /// Its width and height; null uses the style's size, or 28. The size of the
  /// icon follows it.
  final double? size;

  /// Its style, over [MinimalComponentThemes.iconTile].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle`, `overlayColor` and
  /// `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.iconTile], const {});
    final colors = t.tone(tone);
    final neutral = tone == MinimalTone.neutral;
    final size = this.size ?? so.boxSize(const Size.square(28)).shortestSide;
    final edge = so.sideColor;
    final glyph = size >= 40
        ? MinimalIconSize.i20
        : size >= 32
        ? MinimalIconSize.i18
        : size >= 28
        ? MinimalIconSize.i16
        : MinimalIconSize.i14;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: minimalFrame(
        size >= 40
            ? so.outlineOr(t, RawCorner.small, t.shapes.small)
            : so.outlineOr(t, RawCorner.extraSmall, t.shapes.mark),
        fill: so.backgroundColor ?? (neutral ? t.card : colors.background),
        side:
            so.side ??
            (neutral || edge != null
                ? minimalLineSide(edge ?? t.border, t.hairline)
                : BorderSide.none),
        shadows: so.lift(t, null),
      ),
      child: minimalGlyph(
        icon,
        size: so.iconSize ?? glyph,
        color:
            so.iconColor ?? (neutral ? t.mutedForeground : colors.foreground),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.neutral,
        ),
      )
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
