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
/// AntScrollArea(
///   controller: scroll,
///   child: ListView(controller: scroll, children: rows),
/// )
/// ```
///
/// {@category Layout}
class AntScrollArea extends StatelessWidget {
  /// A bar beside [child], a scroll view on [controller].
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

  /// Its look over [AntThemeData.scrollAreaStyle]: the bar's grey, and the
  /// corner of the line round the area while the keyboard is on it.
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
