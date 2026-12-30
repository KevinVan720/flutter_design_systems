import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material.dart';
import '../theme.dart';
import 'corners.dart';
import 'spring.dart';
import 'style_slots.dart';

/// One number of a date or a time that is typed, such as the day.
class CivicDateSegment extends StatelessWidget {
  /// The number in [details].
  const CivicDateSegment({super.key, required this.details});

  /// The number and its states.
  final RawDateSegmentDetails details;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final focused = details.states.contains(WidgetState.focused);
    final disabled = details.states.contains(WidgetState.disabled);
    final ink = disabled
        ? t.textDisabled
        : details.isPlaceholder
        ? t.textSecondary
        : t.textPrimary;
    final style = text.body.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return RawTapTargetPadding(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: CivicSpacing.s2),
        child: CivicSpringValue(
          value: focused ? 1 : 0,
          role: CivicMotionRole.focus,
          effects: true,
          builder: (context, f, _) => DecoratedBox(
            decoration: BoxDecoration(
              color: t.focus.withValues(alpha: t.focus.a * f),
              borderRadius: BorderRadius.circular(
                t.shapeScheme.corners.extraSmall,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: CivicSpacing.s2),
              child: Text(
                details.text,
                style: style.copyWith(
                  color: RawPalette.lerpForeground(
                    ink,
                    t.onFocus,
                    f,
                    onA: t.focus.withValues(alpha: 0),
                    onB: t.focus,
                    page: t.background,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How much the user's text size can enlarge a typed date or time.
const double civicSegmentScaleMost = 2;

/// The text between two numbers of a date or a time.
Widget civicSegmentLiteral(BuildContext context, String literal) => Text(
  literal,
  style: context.civicText.body.copyWith(
    color: context.civicTheme.textSecondary,
  ),
);

/// The box of a typed date or time. [endRoom] is the space for a button at its
/// end.
Widget civicSegmentWell(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments, {
  List<RawStyle?> styles = const [],
  bool isError = false,
  double endRoom = 0,
}) {
  final t = context.civicTheme;
  final so = RawStyleOf(styles, {...states, if (isError) WidgetState.error});
  final disabled = states.contains(WidgetState.disabled);
  final error = isError || states.contains(WidgetState.error);
  // A text field's height and edge: Civic's, or an app's.
  final height = civicGrownControlHeightOf(context, so);
  return civicWidthOf(
    so,
    ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: CivicWell(
        fill: so.backgroundColor ?? (disabled ? t.disabledFill : t.background),
        stateSide: civicSignalSide(t, so),
        edgeColor:
            so.sideColor ??
            (error
                ? t.danger
                : disabled
                ? t.textDisabled
                : so.side?.color ?? t.border),
        edge: so.side?.width,
        shape: civicFieldOutline(t, so, most: height / 2),
        focused: states.contains(WidgetState.focused),
        // A text field's measures: 48 high with its edge, the figures 12 in.
        child: Padding(
          // The first and last segments bring 4 of them.
          padding: _clearOf(
            so.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: CivicMetrics.edge + CivicSpacing.s8,
                  vertical: CivicMetrics.edge,
                ),
            endRoom,
            Directionality.of(context),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: height - 2 * CivicMetrics.edge,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              heightFactor: 1,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: civicSegmentScaleMost,
                child: segments,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// [padding] with its end at least [room], for a control joined there.
EdgeInsets _clearOf(EdgeInsets padding, double room, TextDirection direction) {
  if (room == 0) return padding;
  return direction == TextDirection.rtl
      ? padding.copyWith(left: math.max(padding.left, room))
      : padding.copyWith(right: math.max(padding.right, room));
}
