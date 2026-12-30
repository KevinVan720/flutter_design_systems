/// Sketch's tour of a page.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'parts/menu.dart' show SketchPanel, SketchPanelReveal;
import 'parts/styled.dart' show sketchSpring;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// A step of a [SketchTour].
///
/// ```dart
/// SketchTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
///
/// {@category Overlays}
@immutable
class SketchTourStep {
  /// A step that points at [target], or is in the middle of the screen without
  /// one, such as a welcome.
  const SketchTourStep({
    this.target,
    required this.title,
    this.description,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget the step points at.
  final GlobalKey? target;

  /// The title. A screen reader reads it with the number of the step.
  final String title;

  /// A text or any other widget below the title.
  final Widget? description;

  /// A picture above the title.
  final Widget? media;

  /// The side of the target where the step is; the opposite one when there is
  /// no space.
  final RawPopoverSide side;

  /// Whether the target can be pressed while the step shows.
  final bool targetInteractive;
}

/// A tour of a page: a small panel beside one widget after the other, while the
/// rest of the page is darker.
///
/// [step] says which step shows. The buttons for the next and the previous
/// step, Skip and Escape call [onStepChanged], where you change it. The page
/// scrolls to the target by itself.
///
/// ```dart
/// SketchTour(steps: [SketchTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
///
/// {@category Overlays}
class SketchTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const SketchTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    this.onFinish,
    this.onSkip,
    this.width = 320,
    required this.child,
  });

  /// The steps, in order.
  final List<SketchTourStep> steps;

  /// The index of the step that shows; null shows no tour.
  final int? step;

  /// Called with the index of the step to show, or with null when the tour
  /// ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the tour ends with "Done" on the last step.
  final VoidCallback? onFinish;

  /// Called when the tour ends with "Skip" or Escape.
  final VoidCallback? onSkip;

  /// The largest width of a step.
  final double width;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    // The spotlight's corners: square, as the look's parts are.
    final hole = 0.0;
    final spring =
        sketchSpring(
          RawStyleOf([SketchTheme.of(context).popoverStyle], const {}),
        ) ??
        SketchMotion.of(context).panelSpring;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: SketchSpacing.medium,
              margin: SketchSpacing.regular,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(SketchSpacing.small),
            radius: hole,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: theme.colors.scrim),
      cardBuilder: (context, tour) => SketchPanelReveal(
        animation: tour.animation,
        below: tour.side != RawPopoverSide.above,
        child: _SketchTourCard(
          step: steps[tour.step],
          tour: tour,
          width: width,
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback>.has('onSkip', onSkip))
      ..add(DoubleProperty('width', width, defaultValue: 320));
  }
}

class _SketchTourCard extends StatelessWidget {
  const _SketchTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final SketchTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = SketchButton.primary(
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
      child: Text(
        tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
      ),
    );
    final back = tour.back == null
        ? null
        : SketchButton(
            key: const ValueKey('back'),
            onPressed: tour.back,
            child: Text(words.backButtonTooltip),
          );
    final wordsSketch = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: SketchSpacing.regular),
        ],
        Text(
          tour.stepLabel,
          style: theme.textTheme.bodySmall.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: SketchSpacing.tight),
        Text(step.title, style: theme.textTheme.section),
        if (step.description != null) ...[
          const SizedBox(height: SketchSpacing.tight),
          DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.textMuted),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: SketchPanel(
        seed: 0x746f7572,
        padding: const EdgeInsets.all(SketchSpacing.regular),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                // Each step starts at its top.
                key: ValueKey(tour.step),
                child: wordsSketch,
              ),
            ),
            const SizedBox(height: SketchSpacing.regular),
            // Skip at the start, Back and Next at the end; one under another
            // where a row does not fit.
            OverflowBar(
              alignment: tour.isLast
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: SketchSpacing.small,
              spacing: SketchSpacing.small,
              children: [
                if (!tour.isLast)
                  SketchButton.text(
                    key: const ValueKey('skip'),
                    onPressed: tour.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                OverflowBar(
                  overflowAlignment: OverflowBarAlignment.end,
                  overflowSpacing: SketchSpacing.small,
                  spacing: SketchSpacing.small,
                  children: [?back, next],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
