import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../localizations.dart';
import '../../parts/corners.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// Shows the current step of a form with several pages, such as "Step 2 of 5".
/// It can't be pressed.
///
/// In a window below 600 wide only the name of the current step is shown.
///
/// ```dart
/// CivicStepIndicator(
///   steps: ['Your vehicle', 'Your details', 'Proof of address', 'Check'],
///   currentStep: 1,
/// )
/// ```
class CivicStepIndicator extends StatelessWidget {
  /// The [steps], with [currentStep] as the current one.
  const CivicStepIndicator({
    super.key,
    required this.steps,
    required this.currentStep,
    this.countLabel,
    this.style,
  });

  /// The names of the steps, in order.
  final List<String> steps;

  /// The index of the current step. The first is 0.
  final int currentStep;

  /// Writes the number of the step, which starts at 1, and the number of steps;
  /// [CivicLocalizations.stepOf] when null.
  final String Function(int step, int count)? countLabel;

  /// Its style, over [CivicThemeData.stepIndicatorStyle].
  ///
  /// Doesn't use `edge`, `padding` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.stepIndicatorStyle], const {});
    assert(steps.isNotEmpty, 'A form has at least one step.');
    final at = currentStep.clamp(0, steps.length - 1);
    final count =
        countLabel?.call(at + 1, steps.length) ??
        CivicLocalizations.of(context).stepOf(at + 1, steps.length);
    final wide =
        (MediaQuery.maybeSizeOf(context)?.width ?? 1024) >= CivicLayout.medium;
    final line = wide ? count : '$count: ${steps[at]}';
    return Semantics(
      container: true,
      label: wide ? '$count: ${steps[at]}' : line,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s8,
        children: [
          Text(
            line,
            style: text.body
                .merge(so.textStyle)
                .copyWith(color: so.foregroundColor ?? t.textSecondary),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CivicSpacing.s4,
            children: [
              for (final (i, step) in steps.indexed)
                Expanded(
                  child: _Segment(
                    words: wide ? step : null,
                    done: i < at,
                    current: i == at,
                    fill: so.backgroundColor ?? t.action,
                    so: so,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps))
      ..add(IntProperty('currentStep', currentStep))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.words,
    required this.done,
    required this.current,
    required this.fill,
    required this.so,
  });

  final String? words;
  final bool done;
  final bool current;
  final Color fill;

  // The indicator's style: the band's size, outline and side, the words'
  // style and the tick's size.
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final label = words;
    return CivicSpringValue(
      value: done ? 1 : (current ? 0.5 : 0),
      role: CivicMotionRole.state,
      builder: (context, v, _) {
        // To come, on the rule; the current step in ink; done, the action.
        final band = v <= 0.5
            ? Color.lerp(t.rule, t.textPrimary, v / 0.5)!
            : Color.lerp(t.textPrimary, fill, (v - 0.5) / 0.5)!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: CivicSpacing.s8,
          children: [
            // The band spans the step's share of the row.
            SizedBox(
              width: double.infinity,
              height: civicAsksSize(so)
                  ? civicAskedSize(so, const Size(0, 8)).height
                  : 8,
              child: DecoratedBox(
                decoration: civicGivesOutline(so) || so.side != null
                    ? ShapeDecoration(
                        color: band,
                        shape: civicShape(
                          t,
                          so,
                          RawCorner.none,
                          side: so.side ?? BorderSide.none,
                        ),
                      )
                    : BoxDecoration(color: band),
              ),
            ),
            if (label != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CivicSpacing.s4,
                children: [
                  if (done)
                    CivicGlyph(
                      RawGlyph.check,
                      size: so.iconSize ?? 18,
                      color: t.textPrimary,
                      applyTextScaling: true,
                    ),
                  Flexible(
                    child: Text(
                      label,
                      style: (current ? text.label : text.bodySmall)
                          .merge(so.textStyle)
                          .copyWith(
                            color: current || done
                                ? t.textPrimary
                                : t.textSecondary,
                          ),
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
