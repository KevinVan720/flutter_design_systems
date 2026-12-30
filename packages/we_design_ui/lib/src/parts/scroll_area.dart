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
/// WeScrollArea(
///   controller: scroll,
///   child: ListView(controller: scroll, children: rows),
/// )
/// ```
///
/// {@category Containers}
class WeScrollArea extends StatelessWidget {
  /// A scroll bar for [child].
  const WeScrollArea({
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

  /// Its style, over [WeThemeData.scrollAreaStyle].
  ///
  /// Uses only `backgroundColor`, the colour of the bar, and `borderRadius`,
  /// for the focus ring.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).scrollAreaStyle];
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
        final part = WePart(context, layers, states);
        return WeFocusFrame(
          part: part,
          radius: part.corners.control,
          child: area,
        );
      },
      thumbBuilder: (context, thumb) {
        final part = WePart(context, layers, thumb.states);
        final held = thumb.states.contains(WidgetState.dragged);
        final wide = held || part.isHovered;
        final still = rawReduceMotionOf(context);
        final bar = AnimatedContainer(
          duration: still ? Duration.zero : weQuick,
          width: axis == Axis.vertical ? (wide ? 8 : 6) : null,
          height: axis == Axis.vertical ? null : (wide ? 8 : 6),
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color:
                part.look.backgroundColor ??
                (held ? part.colors.inkFaint : part.colors.inkOff),
          ),
        );
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: still ? Duration.zero : weQuick,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// The focus ring around something without a background, such as a carousel.
class WeFocusFrame extends StatelessWidget {
  /// A ring around [child] while [part] has the focus.
  const WeFocusFrame({
    super.key,
    required this.part,
    required this.radius,
    this.gap = 0,
    required this.child,
  });

  /// The states and the style.
  final WePart part;

  /// The radius of the corners, when the style has none.
  final double radius;

  /// The space between [child] and the ring.
  final double gap;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (gap > 0) {
      return WeSurface(
        face: WeFace(
          radius: radius,
          corners: part.look.borderRadius?.resolve(part.direction),
          focus: part.isFocused,
          focusGap: gap,
        ),
        child: child,
      );
    }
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
