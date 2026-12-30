import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';
import 'glyph_slot.dart';
import 'paint.dart';
import 'spring.dart';
import 'style_slots.dart';

/// The surface of something that can be selected, such as a toggle or a chip.
class CivicChoiceSurface extends StatelessWidget {
  /// A surface for [child].
  const CivicChoiceSurface({
    super.key,
    required this.states,
    required this.child,
    this.styles = const [],
    this.edge = true,
    this.tick = true,
    this.reserveTickSpace = false,
    this.corner = RawCorner.small,
    this.nested = false,
    this.padding,
    this.minHeight,
    this.textStyle,
    this.leading,
    this.alignment = AlignmentDirectional.center,
  });

  /// The states to show.
  final Set<WidgetState> states;

  /// The label.
  final Widget child;

  /// The styles, the first one wins.
  final List<RawStyle?> styles;

  /// Whether it has a solid edge at the bottom.
  final bool edge;

  /// Whether it shows a check mark when selected.
  final bool tick;

  /// Whether it keeps space for the check mark, so that its width doesn't
  /// change.
  final bool reserveTickSpace;

  /// The corners when the styles set none; square when null.
  final RawCorner? corner;

  /// Whether it is inside a frame that sets the corners.
  final bool nested;

  /// The space around the label.
  final EdgeInsetsGeometry? padding;

  /// The least height; [CivicThemeData.controlHeight] when null.
  final double? minHeight;

  /// The style of the label; the one of a button when null.
  final TextStyle? textStyle;

  /// An icon before the label.
  final Widget? leading;

  /// Where the label is.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf(styles, states);
    final selected = states.contains(WidgetState.selected);
    final disabled = states.contains(WidgetState.disabled);
    final (restFill, restInk, restEdge) = disabled
        ? (t.disabledFill, t.textDisabled, t.rule)
        : selected
        ? (t.action, t.onAction, t.actionEdge)
        : (t.secondaryFill, t.onSecondary, t.secondaryEdge);
    final fill = so.backgroundColor ?? restFill;
    final ink = so.foregroundColor ?? restInk;
    final under = so.sideColor ?? restEdge;
    final hovered = !disabled && states.contains(WidgetState.hovered);
    final pressed = !disabled && states.contains(WidgetState.pressed);
    final focused = states.contains(WidgetState.focused);
    final edgeHeight = so.depth ?? (edge ? CivicMetrics.bar : 0.0);
    final glyph = so.iconSize ?? 20;
    final outline = switch (corner) {
      _ when nested => null,
      final step? => civicShape(t, so, step),
      null when civicGivesOutline(so) => civicShape(t, so, RawCorner.none),
      null => null,
    };
    final words = (textStyle ?? context.civicText.button).merge(so.textStyle);
    return CivicSpringValue(
      value: pressed ? 2 : (hovered ? 1 : 0),
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, touch, _) => CivicSpringValue(
        value: pressed && edge ? 1 : 0,
        role: CivicMotionRole.press,
        builder: (context, press, _) => CivicSpringValue(
          value: focused ? 1 : 0,
          role: CivicMotionRole.focus,
          effects: true,
          builder: (context, focus, _) {
            // A pointer deepens the face as a button's: a solid one a clear
            // step darker (in dark mode, lighter), a tint a step toward its
            // edge; a press with no edge to sink onto deepens it again.
            final over = selected
                ? (t.isDark
                      ? Color.lerp(fill, const Color(0xFFFFFFFF), 0.25)!
                      : Color.lerp(fill, const Color(0xFF000000), 0.35)!)
                : Color.lerp(fill, under, 0.45)!;
            final deeper = selected ? over : Color.lerp(fill, under, 0.8)!;
            final face = disabled
                ? fill
                : touch <= 1
                ? Color.lerp(fill, over, touch.clamp(0, 1))!
                : Color.lerp(over, edge ? over : deeper, touch - 1)!;
            final fg = Color.lerp(ink, t.onFocus, focus)!;
            final room =
                CivicSpacing.s8 *
                MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);
            // The tick's size, as its icon scales it with the text.
            final tickSize = MediaQuery.textScalerOf(context).scale(glyph);
            final content = Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s8,
              children: [
                if (selected && tick)
                  CivicGlyph(
                    RawGlyph.check,
                    size: glyph,
                    color: fg,
                    applyTextScaling: true,
                  ),
                if (leading case final leading?)
                  IconTheme.merge(
                    data: IconThemeData(color: fg, size: glyph),
                    child: leading,
                  ),
                Flexible(
                  child: RawCapCenter(
                    capHeightFactor: context.civicText.capHeight,
                    child: IconTheme.merge(
                      data: IconThemeData(color: fg, size: 22),
                      child: DefaultTextStyle(
                        style: words.copyWith(color: fg),
                        textAlign: TextAlign.center,
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            );
            final least = minHeight ?? context.civicTheme.controlHeight;
            return civicCast(
              so.shadows,
              outline ?? const RoundedRectangleBorder(),
              CustomPaint(
                painter: CivicSurfacePainter(
                  fill: face,
                  edgeColor: disabled ? t.rule : under,
                  edgeHeight: edgeHeight,
                  press: press,
                  focus: focus,
                  focusColor: t.focus,
                  barColor: t.focusBar,
                  side: civicSignalSide(t, so) ?? so.side,
                  shape: outline,
                  textDirection: Directionality.of(context),
                ),
                child: ConstrainedBox(
                  constraints: civicAsksSize(so)
                      ? civicAskedBox(so, own: Size(0, least))
                      : BoxConstraints(minHeight: least),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: edgeHeight * press,
                      bottom: edgeHeight * (1 - press),
                    ),
                    child: Padding(
                      padding:
                          so.padding(Directionality.of(context)) ??
                          padding?.resolve(Directionality.of(context)) ??
                          EdgeInsets.symmetric(
                            horizontal: CivicSpacing.s16,
                            vertical: room,
                          ),
                      child: Align(
                        alignment: alignment,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: reserveTickSpace && tick && !selected
                            ? _WiderBy(
                                extra: tickSize + CivicSpacing.s8,
                                child: content,
                              )
                            : content,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Reports a width that is [extra] larger, to keep space for a check mark.
class _WiderBy extends SingleChildRenderObjectWidget {
  const _WiderBy({required this.extra, required Widget super.child});

  final double extra;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWiderBy(extra);

  @override
  void updateRenderObject(BuildContext context, _RenderWiderBy renderObject) =>
      renderObject.extra = extra;
}

class _RenderWiderBy extends RenderProxyBox {
  _RenderWiderBy(this._extra);

  double _extra;
  set extra(double value) {
    if (value == _extra) return;
    _extra = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      super.computeMinIntrinsicWidth(height) + _extra;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      super.computeMaxIntrinsicWidth(height) + _extra;

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(math.max(0, width - _extra));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(math.max(0, width - _extra));
}
