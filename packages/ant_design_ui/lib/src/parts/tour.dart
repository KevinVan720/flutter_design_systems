import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/metrics.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'cross.dart';
import 'opening.dart';

/// A step of an [AntTour].
///
/// {@category Overlays}
@immutable
class AntTourStep {
  /// A step about [target], with [title].
  const AntTourStep({
    this.target,
    required this.title,
    this.description,
    this.cover,
    this.semanticLabel,
    this.placement = AntPlacement.bottom,
    this.targetInteractive = false,
  });

  /// The key of the widget it is about; null for the middle of the window.
  final GlobalKey? target;

  /// The title.
  final Widget title;

  /// A text below the title.
  final Widget? description;

  /// A picture above the title.
  final Widget? cover;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Where the card is, beside the [target].
  final AntPlacement placement;

  /// Whether the [target] can be used during this step.
  final bool targetInteractive;
}

/// Shows the user around a page: one widget after another is highlighted, with
/// a card that explains it.
///
/// ```dart
/// AntTour(
///   steps: [AntTourStep(target: search, title: const Text('Find a task'))],
///   step: step,
///   onStepChanged: (next) => setState(() => step = next),
///   child: page,
/// )
/// ```
///
/// {@category Overlays}
class AntTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const AntTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    this.onFinish,
    this.onSkip,
    this.style,
    required this.child,
  });

  /// The steps, in order.
  final List<AntTourStep> steps;

  /// The index of the current step; null while the tour is closed.
  final int? step;

  /// Called with the index of the next step, and with null at the end.
  final ValueChanged<int?> onStepChanged;

  /// Called after the last step.
  final VoidCallback? onFinish;

  /// Called when the user closes the tour before the end.
  final VoidCallback? onSkip;

  /// The style of the card, over [AntThemeData.popoverStyle].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius`, `shadows` and
  /// `padding`.
  final AntStyle? style;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    return RawTour(
      steps: [
        for (final step in steps)
          RawTourStep(
            target: step.target,
            semanticLabel: step.semanticLabel,
            placement: RawPopoverPlacement(
              side: antSideOf(step.placement),
              align: antAlignOf(step.placement),
              gap: 12,
              margin: 12,
              matchAnchorWidth: false,
              maxWidth: _width,
            ),
            padding: const EdgeInsets.all(6),
            radius: 2,
            targetInteractive: step.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: antPopoverMotion,
      barrierBuilder: (context, hole, radius) => CustomPaint(
        size: Size.infinite,
        painter: _Mask(const Color(0x80000000), hole, radius),
      ),
      cardBuilder: (context, details) => antThemed(
        theme,
        AntUnrolling.from(
          animation: details.animation,
          side: details.side ?? RawPopoverSide.below,
          child: _Card(
            step: steps[details.step],
            count: steps.length,
            details: details,
            style: style,
          ),
        ),
      ),
      child: child,
    );
  }

  static const double _width = 520;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('step', step))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Mask extends CustomPainter {
  const _Mask(this.color, this.hole, this.radius);

  final Color color;
  final Rect? hole;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    if (hole case final clear?) {
      path
        ..addRRect(RRect.fromRectAndRadius(clear, Radius.circular(radius)))
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Mask old) =>
      old.color != color || old.hole != hole || old.radius != radius;
}

class _Card extends StatelessWidget {
  const _Card({
    required this.step,
    required this.count,
    required this.details,
    required this.style,
  });

  final AntTourStep step;
  final int count;
  final RawTourDetails details;
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final part = AntPart(context, const [], const {});
    final c = part.colors;
    final m = part.metrics;
    final words = RawWidgetsLocalizations.of(context);
    final cover = step.cover, about = step.description;
    final card = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AntTour._width),
      child: IntrinsicWidth(
        child: AntFloating(
          layers: [style, theme.popoverStyle],
          elevation: AntElevation.low,
          child: Stack(
            children: [
              RawScrollingBody(
                // Each stop begins at its top.
                key: ValueKey(details.step),
                minChildHeight: MediaQuery.textScalerOf(context).scale(40),
                top: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (cover != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          m.base,
                          m.base + 22 + m.xs,
                          m.base,
                          0,
                        ),
                        child: cover,
                      ),
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        m.base,
                        m.base,
                        m.base + 22,
                        m.xs,
                      ),
                      child: Semantics(
                        header: true,
                        child: DefaultTextStyle(
                          style: part.type.base.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                          child: step.title,
                        ),
                      ),
                    ),
                  ],
                ),
                bottom: Padding(
                  padding: EdgeInsets.fromLTRB(m.base, m.xs, m.base, m.base),
                  child: Row(
                    children: [
                      if (count > 1)
                        Semantics(
                          label: details.stepLabel,
                          child: Row(
                            spacing: 6,
                            children: [
                              for (var i = 0; i < count; i++)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: i == details.step
                                        ? c.primary.base
                                        : c.fill,
                                  ),
                                  child: const SizedBox.square(dimension: 6),
                                ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: m.xs,
                          runSpacing: m.xs,
                          children: [
                            if (details.back case final back?)
                              AntButton(
                                size: AntSize.small,
                                onPressed: back,
                                child: Text(words.backButtonTooltip),
                              ),
                            AntButton(
                              type: AntButtonType.primary,
                              size: AntSize.small,
                              autofocus: true,
                              onPressed: details.next,
                              child: Text(
                                details.isLast
                                    ? words.doneButtonLabel
                                    : words.tourNextButtonLabel,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                child: about == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: EdgeInsets.symmetric(horizontal: m.base),
                        child: DefaultTextStyle(
                          style: part.type.base.copyWith(color: c.text),
                          child: SizedBox(width: double.infinity, child: about),
                        ),
                      ),
              ),
              PositionedDirectional(
                top: m.base,
                end: m.base,
                child: SizedBox.square(
                  dimension: 22,
                  child: Center(
                    child: AntCross(
                      size: 14,
                      label: words.tourSkipButtonLabel,
                      onPressed: details.skip,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final at = details.targetRect, side = details.side;
    if (at == null || side == null) return card;
    return CustomPaint(
      foregroundPainter: AntArrow(
        side: side,
        color: style?.backgroundColor?.resolve(const {}) ?? c.elevated,
        leftToRight: part.direction == TextDirection.ltr,
        // The card may be moved to stay in the window: the arrow stays at the
        // part's middle.
        at: () {
          final box = context.findRenderObject()! as RenderBox;
          final page = Overlay.of(context).context.findRenderObject();
          return at.center - box.localToGlobal(Offset.zero, ancestor: page);
        },
      ),
      child: card,
    );
  }
}
