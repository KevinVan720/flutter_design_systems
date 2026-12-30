import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A place that scrolls, with a thin grey bar on its end that can be dragged.
///
/// The keyboard reaches it: the arrows, Page Up and Page Down, Home and End
/// scroll it.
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
  /// A bar beside [child], a scroll view on [controller].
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

  /// What [child] scrolls on; give it the same one.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// Whether the bar shows at rest too.
  final bool alwaysShown;

  /// Whether the keyboard reaches the area itself.
  final bool focusable;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [WeThemeData.scrollAreaStyle]: the bar's grey, and the
  /// corner of the line round the area while the keyboard is on it.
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

/// The line round a place the keyboard is on that has no face of its own: a
/// scroll area, a carousel, a chart. Not exported.
class WeFocusFrame extends StatelessWidget {
  /// [child] with a line round it while [part] has the focus.
  const WeFocusFrame({
    super.key,
    required this.part,
    required this.radius,
    this.gap = 0,
    required this.child,
  });

  /// The part, with its states.
  final WePart part;

  /// The corner of the line, where the part's look sets none.
  final double radius;

  /// How far outside [child] the line stands; 0 for one on its edge.
  final double gap;

  /// What it stands round.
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
