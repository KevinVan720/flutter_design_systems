import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A scroll view with a thin scroll bar that can be dragged, and that can be
/// scrolled with a keyboard.
///
/// ```dart
/// NothingScrollArea(
///   controller: scroll,
///   child: ListView(controller: scroll, children: rows),
/// )
/// ```
///
/// {@category Containers}
class NothingScrollArea extends StatelessWidget {
  /// A scroll bar for [child], which scrolls with [controller].
  const NothingScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = false,
    this.focusable = true,
    this.semanticLabel,
    this.style,
  });

  /// The scroll controller of [child].
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Whether it scrolls down or sideways.
  final Axis axis;

  /// Whether the scroll bar is always visible.
  final bool alwaysShown;

  /// Whether the area can have the keyboard focus.
  final bool focusable;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.scrollAreaStyle]: the colour of the bar,
  /// and the corners of the line around the area while it has the focus.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).scrollAreaStyle];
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
        final part = NothingPart(context, layers, states);
        return NothingFocusFrame(
          part: part,
          radius: math.min(10, part.corners.group),
          child: area,
        );
      },
      thumbBuilder: (context, thumb) {
        final part = NothingPart(context, layers, thumb.states);
        final held = thumb.states.contains(WidgetState.dragged);
        final wide = held || part.isHovered;
        final still = rawReduceMotionOf(context);
        final bar = AnimatedContainer(
          duration: still ? Duration.zero : const Duration(milliseconds: 120),
          width: axis == Axis.vertical ? (wide ? 7 : 5) : null,
          height: axis == Axis.vertical ? null : (wide ? 7 : 5),
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color:
                part.look.backgroundColor ??
                part.colors.ink.withValues(
                  alpha: held ? 0.5 : (wide ? 0.38 : 0.24),
                ),
          ),
        );
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: still ? Duration.zero : const Duration(milliseconds: 160),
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
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(
        FlagProperty('alwaysShown', value: alwaysShown, ifTrue: 'always shown'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The line of the keyboard focus around something without a surface, such as a
/// scroll area or a chart.
class NothingFocusFrame extends StatelessWidget {
  /// The [child] with a line around it while [part] has the focus.
  const NothingFocusFrame({
    super.key,
    required this.part,
    required this.radius,
    required this.child,
  });

  /// The component, with its states.
  final NothingPart part;

  /// The radius of the line's corners, if the style has none.
  final double radius;

  /// What the line is around.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius:
            part.look.borderRadius?.resolve(part.direction) ??
            BorderRadius.circular(radius),
        border: part.isFocused
            ? Border.all(color: part.colors.ink, width: 2)
            : null,
      ),
      child: child,
    );
  }
}
