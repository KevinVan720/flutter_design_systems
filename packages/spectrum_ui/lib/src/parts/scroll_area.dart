import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A scroll view with a scroll bar that can be dragged.
///
/// The arrow keys, Page Up, Page Down, Home and End scroll it while it has the
/// focus.
///
/// ```dart
/// SpectrumScrollArea(
///   controller: scroll,
///   child: ListView(controller: scroll, children: rows),
/// )
/// ```
///
/// {@category Containers}
class SpectrumScrollArea extends StatelessWidget {
  /// A scroll bar for [child].
  const SpectrumScrollArea({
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

  /// Its style, over [SpectrumThemeData.scrollAreaStyle].
  ///
  /// Uses only `backgroundColor`, the colour of the bar, and `borderRadius`,
  /// for the focus ring.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).scrollAreaStyle];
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
        final part = SpectrumPart(context, layers, states);
        return SpectrumFocusFrame(
          part: part,
          radius: part.corners.control,
          child: area,
        );
      },
      thumbBuilder: (context, thumb) {
        final part = SpectrumPart(context, layers, thumb.states);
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
                part.colors.gray[held
                    ? 700
                    : wide
                    ? 600
                    : 400],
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// The focus ring around something without a background, such as a carousel.
class SpectrumFocusFrame extends StatelessWidget {
  /// A ring around [child] while [part] has the focus.
  const SpectrumFocusFrame({
    super.key,
    required this.part,
    required this.radius,
    required this.child,
  });

  /// The states and the style.
  final SpectrumPart part;

  /// The radius of the corners, when the style has none.
  final double radius;

  /// The content.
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
            ? Border.all(color: part.colors.focus, width: 2)
            : null,
      ),
      child: child,
    );
  }
}
