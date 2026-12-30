import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'content.dart';
import 'corners.dart';
import 'glyph_slot.dart';
import 'paint.dart';
import 'spring.dart';
import 'style_slots.dart';

// A row's glyph, before the reader's text size.
const double _glyph = 24;

/// A row of a menu, without the pressing.
class CivicMenuRow extends StatelessWidget {
  /// A row with [label].
  const CivicMenuRow({
    super.key,
    required this.label,
    required this.states,
    this.labelWidget,
    this.icon,
    this.glyphColumn = false,
    this.trailing,
    this.checked = false,
    this.destructive = false,
    this.inset = CivicSpacing.s16,
    this.style,
  });

  /// The label.
  final String label;

  /// Shown instead of [label].
  final Widget? labelWidget;

  /// The states to show.
  final Set<WidgetState> states;

  /// An icon before the label.
  final Widget? icon;

  /// Whether other rows have an icon; a row without one then keeps the space for it.
  final bool glyphColumn;

  /// A second text at the end, such as a keyboard shortcut.
  final String? trailing;

  /// Whether it is selected, shown by a check mark.
  final bool checked;

  /// Whether it is red, for an action that deletes something.
  final bool destructive;

  /// The space at the sides when the style has no padding.
  final double inset;

  /// Its style, over [CivicThemeData.menuStyle].
  ///
  /// Uses only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.menuStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final focused = !disabled && states.contains(WidgetState.focused);
    final wash = disabled
        ? 0.0
        : states.contains(WidgetState.pressed)
        ? 0.8
        : states.contains(WidgetState.hovered)
        ? 0.5
        : 0.0;
    final rest = disabled
        ? t.textDisabled
        : so.foregroundColor ?? (destructive ? t.danger : t.textPrimary);
    final quiet = disabled ? t.textDisabled : t.textSecondary;
    return CivicSpringValue(
      value: wash,
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, w, _) => CivicSpringValue(
        value: focused ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) {
          final grey = Color.lerp(
            t.surface,
            civicRowWash(t),
            w.clamp(0.5, 0.8),
          )!;
          final fill = Color.lerp(
            t.background,
            grey,
            (w / 0.5).clamp(0.0, 1.0),
          )!;
          final ink = Color.lerp(rest, t.onFocus, focus)!;
          return CustomPaint(
            painter: CivicSurfacePainter(
              fill: fill,
              edgeColor: t.onFocus,
              edgeHeight: 0,
              press: 0,
              focus: focus,
              focusColor: t.focus,
              barColor: t.focusBar,
            ),
            child: ConstrainedBox(
              constraints: civicAsksSize(so)
                  ? civicAskedBox(so, own: Size(0, t.controlHeight))
                  : BoxConstraints(minHeight: t.controlHeight),
              child: Padding(
                padding:
                    so.padding(Directionality.of(context)) ??
                    EdgeInsets.symmetric(
                      horizontal: inset,
                      vertical: CivicSpacing.s8,
                    ),
                child: Row(
                  spacing: CivicSpacing.s12,
                  children: [
                    if (icon case final glyph?)
                      CivicGlyphSlot(
                        glyph,
                        size: _glyph,
                        color: ink,
                        applyTextScaling: true,
                      )
                    else if (glyphColumn)
                      // The glyph's column, as wide as a glyph at the
                      // reader's text size, so the words line up.
                      SizedBox(
                        width: MediaQuery.textScalerOf(context).scale(_glyph),
                      ),
                    Expanded(
                      child: civicText(
                        labelWidget ?? Text(label),
                        (checked ? text.label : text.body)
                            .merge(so.textStyle)
                            .copyWith(color: ink),
                      ),
                    ),
                    if (trailing case final words?)
                      Text(
                        words,
                        style: text.bodySmall.copyWith(
                          color: Color.lerp(quiet, t.onFocus, focus),
                        ),
                      ),
                    if (checked)
                      CivicGlyph(
                        RawGlyph.check,
                        size: _glyph,
                        color: ink,
                        applyTextScaling: true,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The background of a menu.
class CivicMenuPanel extends StatelessWidget {
  /// A background for [child].
  const CivicMenuPanel({
    super.key,
    required this.child,
    this.style,
    this.minWidth = 200,
    this.maxWidth = 320,
  });

  /// The rows.
  final Widget child;

  /// Its style, over [CivicThemeData.menuStyle].
  ///
  /// Doesn't use `foreground`, `textStyle` and `iconSize`.
  final CivicStyle? style;

  /// The least width.
  final double minWidth;

  /// The greatest width.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.menuStyle], const {});
    const inset = 1.0;
    final face = so.backgroundColor ?? (t.isDark ? t.surface : t.background);
    final shape = civicShape(t, so, RawCorner.small);
    final side = civicSignalSide(t, so) ?? so.side;
    final room =
        so.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          vertical: CivicSpacing.s4,
          horizontal: inset,
        );
    final rows = CivicTheme(
      data: t.copyWith(background: face),
      child: IntrinsicWidth(child: child),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
      child: civicSized(
        so,
        DecoratedBox(
          decoration: civicFloating(
            color: face,
            hairline: so.sideColor ?? t.floatingEdge,
            dark: t.isDark,
            shape: shape,
            shadows: so.shadows,
            side: side,
          ),
          child: civicInsideLine(
            context,
            shape,
            side?.width ?? CivicMetrics.hairline,
            Padding(
              padding: room,
              // As wide as its widest row, within its bounds; the rows take the
              // panel's face for their page. In an app's outline, they stand
              // inside its corners, concentric.
              child: civicGivesOutline(so)
                  ? civicClipInside(
                      context,
                      shape,
                      math.min(room.left, room.right),
                      rows,
                    )
                  : ClipRect(child: rows),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades [child] in while it moves a little away from its button.
Widget civicRise({
  required Animation<double> animation,
  required bool fromAbove,
  required Widget child,
}) => AnimatedBuilder(
  animation: animation,
  builder: (context, surface) {
    final p = animation.value.clamp(0.0, 1.0);
    final d = (1 - p) * CivicSpacing.s8;
    return Opacity(
      opacity: p,
      child: Transform.translate(
        offset: Offset(0, fromAbove ? -d : d),
        child: surface,
      ),
    );
  },
  child: child,
);
