/// The surface of a button and the box of a field, for your own components.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'parts/paint.dart';
import 'parts/spring.dart';
import 'theme.dart';

export 'parts/paint.dart' show CivicMetrics;

/// The surface of a button around [child], with its edge and its focus, for a button of your own.
///
/// Leave [edgeHeight] of space below the child for the edge.
///
/// ```dart
/// CivicSurface(
///   fill: context.civicTheme.action,
///   edgeColor: context.civicTheme.actionEdge,
///   edgeHeight: CivicMetrics.bar,
///   pressed: pressed,
///   focused: focused,
///   child: const Padding(
///     padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + CivicMetrics.bar),
///     child: Text('Continue'),
///   ),
/// )
/// ```
class CivicSurface extends StatelessWidget {
  /// A surface with [fill].
  const CivicSurface({
    super.key,
    required this.fill,
    this.edgeColor,
    this.edgeHeight = 0,
    this.side,
    this.pressed = false,
    this.focused = false,
    this.child,
  });

  /// The colour.
  final Color fill;

  /// The colour of the edge at the bottom; a dark one when null.
  final Color? edgeColor;

  /// The height of the edge at the bottom; 0 for none.
  final double edgeHeight;

  /// A border around the surface.
  final BorderSide? side;

  /// Whether it is pressed, and so sinks onto its edge.
  final bool pressed;

  /// Whether it shows the focus.
  final bool focused;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return CivicSpringValue(
      value: pressed ? 1 : 0,
      role: CivicMotionRole.press,
      builder: (context, press, _) => CivicSpringValue(
        value: focused ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) => CustomPaint(
          painter: CivicSurfacePainter(
            fill: fill,
            edgeColor: edgeColor ?? t.onFocus,
            edgeHeight: edgeHeight,
            press: press,
            focus: focus,
            focusColor: t.focus,
            barColor: t.focusBar,
            side: side,
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('edgeColor', edgeColor, defaultValue: null))
      ..add(DoubleProperty('edgeHeight', edgeHeight, defaultValue: 0))
      ..add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'))
      ..add(FlagProperty('focused', value: focused, ifTrue: 'focused'));
  }
}

/// The box of a field around [child], with its border and its focus, for a field of your own.
///
/// Leave [CivicMetrics.edge] of space inside for the border, and [CivicMetrics.focusRing] outside for the focus.
///
/// ```dart
/// CivicWell(
///   focused: focused,
///   child: const Padding(
///     padding: EdgeInsets.all(CivicMetrics.edge + 12),
///     child: Text('42'),
///   ),
/// )
/// ```
class CivicWell extends StatelessWidget {
  /// A box.
  const CivicWell({
    super.key,
    this.fill,
    this.edgeColor,
    this.stateSide,
    this.focused = false,
    this.circle = false,
    this.edge,
    this.shape,
    this.child,
  });

  /// The colour; [CivicThemeData.background] when null.
  final Color? fill;

  /// The border for an error or for something disabled; it stays while the focus appears.
  final BorderSide? stateSide;

  /// The colour of the border; the one of the text fields when null.
  final Color? edgeColor;

  /// Whether it shows the focus.
  final bool focused;

  /// Whether it is round, as a radio button. Not used with a [shape].
  final bool circle;

  /// The width of the border; the one of the text fields when null.
  final double? edge;

  /// The shape; square when null, or round with [circle].
  final OutlinedBorder? shape;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return CivicSpringValue(
      value: focused ? 1 : 0,
      role: CivicMotionRole.focus,
      effects: true,
      child: child,
      builder: (context, focus, child) => CustomPaint(
        painter: CivicWellPainter(
          fill: fill ?? t.background,
          edgeColor: edgeColor ?? civicFieldEdgeColor(t),
          edge: edge ?? civicFieldEdge(t),
          stateSide: stateSide,
          focus: focus,
          focusColor: t.focus,
          focusEdgeColor: t.border,
          circle: circle && shape == null,
          shape: shape,
          textDirection: Directionality.of(context),
        ),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill, defaultValue: null))
      ..add(ColorProperty('edgeColor', edgeColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<BorderSide>(
          'stateSide',
          stateSide,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('focused', value: focused, ifTrue: 'focused'))
      ..add(FlagProperty('circle', value: circle, ifTrue: 'round'))
      ..add(DoubleProperty('edge', edge, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      );
  }
}
