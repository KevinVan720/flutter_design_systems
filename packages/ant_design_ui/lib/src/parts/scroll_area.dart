import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A scroll view with a scroll bar that can be dragged.
///
/// The arrow keys, Page Up, Page Down, Home and End scroll it while it has the
/// focus.
///
/// ```dart
/// AntScrollArea(
///   controller: scroll,
///   child: ListView(controller: scroll, children: rows),
/// )
/// ```
///
/// {@category Layout}
class AntScrollArea extends StatelessWidget {
  /// A scroll bar for [child].
  const AntScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = false,
    this.focusable = true,
    this.semanticLabel,
    this.style,
  });

  /// The controller of [child]. Give it the same one.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Whether it scrolls up and down or sideways.
  final Axis axis;

  /// Whether the bar is always shown, not only while it scrolls.
  final bool alwaysShown;

  /// Whether it can get the keyboard's focus.
  final bool focusable;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.scrollAreaStyle].
  ///
  /// Uses only `backgroundColor`, the colour of the bar, and `borderRadius`,
  /// for the focus ring.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).scrollAreaStyle];
    return RawScrollArea(
      controller: controller,
      axis: axis,
      thickness: 14,
      minThumbLength: 32,
      visibility: alwaysShown
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      focusable: focusable,
      semanticLabel: semanticLabel,
      frameBuilder: (context, states, area) {
        final part = AntPart(context, layers, states);
        return part.surface(
          AntFace(
            fill: part.colors.container.withValues(alpha: 0),
            radius: part.corners.base,
          ),
          child: area,
        );
      },
      thumbBuilder: (context, thumb) {
        final part = AntPart(context, layers, thumb.states);
        final held = thumb.states.contains(WidgetState.dragged);
        final wide = held || part.isHovered;
        final still = rawReduceMotionOf(context);
        final bar = AnimatedContainer(
          duration: still ? Duration.zero : antFast,
          width: axis == Axis.vertical ? (wide ? 8 : 6) : null,
          height: axis == Axis.vertical ? null : (wide ? 8 : 6),
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color:
                part.look.backgroundColor ??
                (wide ? part.colors.textTertiary : part.colors.textQuaternary),
          ),
        );
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: still ? Duration.zero : antMid,
          child: Align(
            alignment: axis == Axis.vertical
                ? AlignmentDirectional.centerEnd
                : Alignment.bottomCenter,
            child: bar,
          ),
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
