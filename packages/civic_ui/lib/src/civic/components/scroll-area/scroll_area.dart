import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A part of a page that scrolls, with a scroll bar that is always visible.
///
/// Set [focusable] when nothing in it takes the focus, so that the keyboard can
/// scroll it.
///
/// ```dart
/// CivicScrollArea(
///   controller: terms,
///   semanticLabel: 'Terms of the permit',
///   child: SingleChildScrollView(
///     controller: terms,
///     child: Text('The permit is for the vehicle named on it.'),
///   ),
/// )
/// ```
class CivicScrollArea extends StatelessWidget {
  /// A scroll bar for [child].
  const CivicScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.focusable = false,
    this.semanticLabel,
    this.style,
  });

  /// The controller of the scroll view in [child].
  final ScrollController controller;

  /// The scroll view, with [controller].
  final Widget child;

  /// The direction in which it scrolls.
  final Axis axis;

  /// Whether it takes the focus, to scroll it with the keyboard.
  final bool focusable;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the scroll bar, over [CivicThemeData.scrollAreaStyle]: `fill`
  /// is the bar and `edge` the track.
  ///
  /// Uses only `fill`, `edge`, `padding`, `shape`, `borderRadius` and
  /// `corners`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return RawScrollArea(
      controller: controller,
      axis: axis,
      thickness: _thickness,
      minThumbLength: CivicMetrics.controlHeight,
      visibility: RawScrollbarVisibility.always,
      focusable: focusable,
      semanticLabel: semanticLabel,
      trackBuilder: (context, thumb) {
        final so = RawStyleOf([style, t.scrollAreaStyle], thumb.states);
        return ColoredBox(color: so.sideColor ?? t.surface);
      },
      thumbBuilder: (context, thumb) {
        final so = RawStyleOf([style, t.scrollAreaStyle], thumb.states);
        final held = thumb.states.contains(WidgetState.pressed);
        final over = thumb.states.contains(WidgetState.hovered);
        return CivicSpringValue(
          value: held ? 1 : (over ? 0.5 : 0),
          role: CivicMotionRole.press,
          builder: (context, w, _) => Padding(
            // The thumb stands clear of the track's sides, square (in an
            // app's outline, its side round it).
            padding:
                so.padding(Directionality.of(context)) ??
                const EdgeInsets.all(CivicSpacing.s2),
            child: switch (civicGivenOutline(t, so)) {
              final outline? => DecoratedBox(
                decoration: ShapeDecoration(
                  color:
                      so.backgroundColor ??
                      Color.lerp(t.textSecondary, t.textPrimary, w)!,
                  shape: outline,
                ),
              ),
              null => ColoredBox(
                color:
                    so.backgroundColor ??
                    Color.lerp(t.textSecondary, t.textPrimary, w)!,
              ),
            },
          ),
        );
      },
      frameBuilder: focusable
          ? (context, states, area) => CivicSpringValue(
              value: states.contains(WidgetState.focused) ? 1 : 0,
              role: CivicMotionRole.focus,
              effects: true,
              child: area,
              // The well's focus: an ink edge inside, the yellow ring
              // outside it, both over the region and never across it.
              builder: (context, focus, region) => DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: t.focus.withValues(alpha: focus),
                    width: CivicMetrics.focusRing,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                ),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: t.onFocus.withValues(alpha: focus),
                      width: CivicMetrics.edge,
                    ),
                  ),
                  // The edge stands outside the content's padding.
                  child: Padding(
                    padding: const EdgeInsets.all(
                      CivicMetrics.edge + CivicSpacing.s8,
                    ),
                    child: region,
                  ),
                ),
              ),
            )
          : null,
      child: child,
    );
  }

  static const double _thickness = 12;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(FlagProperty('focusable', value: focusable, ifTrue: 'focusable'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
