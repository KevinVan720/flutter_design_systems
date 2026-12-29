import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/ground.dart';
import '../face/outline.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A place that scrolls, with a thin grey bar on its end that can be dragged.
///
/// The keyboard reaches it: the arrows, Page Up and Page Down, Home and End
/// scroll it.
///
/// ```dart
/// HyperScrollArea(
///   controller: scroll,
///   child: ListView(controller: scroll, children: rows),
/// )
/// ```
///
/// {@category Containers}
class HyperScrollArea extends StatelessWidget {
  /// A bar beside [child], a scroll view on [controller].
  const HyperScrollArea({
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

  /// Its look over [HyperThemeData.scrollAreaStyle]: the bar's grey, and the
  /// corner of the line round the area while the keyboard is on it.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).scrollAreaStyle];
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
        final part = HyperPart(context, layers, states);
        return HyperFocusFrame(part: part, radius: 10, child: area);
      },
      thumbBuilder: (context, thumb) {
        final part = HyperPart(context, layers, thumb.states);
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The line round a place the keyboard is on that has no face of its own: a
/// scroll area, a carousel, a chart. Not exported.
class HyperFocusFrame extends StatelessWidget {
  /// [child] with a line round it while [part] has the focus.
  const HyperFocusFrame({
    super.key,
    required this.part,
    required this.radius,
    this.gap = 0,
    this.inside = 0,
    this.color,
    this.halo,
    required this.child,
  });

  /// The part, with its states.
  final HyperPart part;

  /// The corner of the line, where the part's look sets none.
  final double radius;

  /// How far outside [child] the line stands.
  final double gap;

  /// How far inside its edge it stands.
  final double inside;

  /// The line's colour, where the accent would not show; the accent when null.
  final Color? color;

  /// What the [gap] is filled with, on a ground in the line's own colour.
  final Color? halo;

  /// What it stands round.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius =
        part.look.borderRadius?.resolve(part.direction).topLeft.x ??
        this.radius * part.feel.corners!;
    return HyperSprung(
      value: part.isFocused ? 1 : 0,
      motion: HyperMotion.pressIn,
      effects: true,
      builder: (context, t, child) => CustomPaint(
        foregroundPainter: _FramePainter(
          t.clamp(0.0, 1.0),
          radius,
          gap,
          inside,
          color ?? part.ring,
          halo,
        ),
        child: child,
      ),
      child: child,
    );
  }
}

/// What [part] lies on, as one colour. Not exported.
Color hyperGroundColor(HyperPart part) {
  final c = part.colors;
  return switch (part.ground) {
    HyperGroundKind.page => c.page,
    HyperGroundKind.card => c.card,
    HyperGroundKind.sheet => c.sheet,
    HyperGroundKind.glass => c.menu,
  };
}

class _FramePainter extends CustomPainter {
  const _FramePainter(
    this.shown,
    this.radius,
    this.gap,
    this.inside,
    this.color,
    this.halo,
  );

  final double shown, radius, gap, inside;
  final Color color;
  final Color? halo;

  @override
  void paint(Canvas canvas, Size size) {
    if (shown <= 0.01) return;
    final box = HyperOutline(Offset.zero & size, radius);
    if (halo case final under?) {
      box
          .deflate(-gap / 2)
          .draw(
            canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = gap + 0.5
              ..color = under.withValues(alpha: under.a * shown),
          );
    }
    box
        .deflate(1.25 + inside - (gap == 0 ? 0 : gap + 2.5))
        .draw(
          canvas,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = color.withValues(alpha: color.a * shown),
        );
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      shown != old.shown ||
      radius != old.radius ||
      gap != old.gap ||
      inside != old.inside ||
      color != old.color ||
      halo != old.halo;
}
