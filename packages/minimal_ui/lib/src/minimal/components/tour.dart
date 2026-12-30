/// A tour of a screen.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/kit_paint.dart' show MinimalKitPanel, minimalKitArrival;
import '../theme.dart';
import 'button.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// A step of a [MinimalTour]: the widget it points at, and what it says.
///
/// ```dart
/// MinimalTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class MinimalTourStep {
  /// A step titled [title], beside [target] or, without one, in the middle of
  /// the screen.
  const MinimalTourStep({
    this.target,
    required this.title,
    this.description,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget it points at; null for a card in the middle of the
  /// screen.
  final GlobalKey? target;

  /// The title.
  final String title;

  /// More text under the title.
  final Widget? description;

  /// A picture above the text.
  final Widget? media;

  /// The side of the widget where the card stands, when there is room.
  final RawPopoverSide side;

  /// Whether the widget can be pressed during the step, to try it.
  final bool targetInteractive;
}

/// Shows a new user around a screen, one step at a time: a card stands beside a
/// widget, and the rest is dimmed.
///
/// Your app keeps the [step]; the buttons of the card and Escape call
/// [onStepChanged].
///
/// ```dart
/// MinimalTour(steps: [MinimalTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class MinimalTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const MinimalTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    this.onFinish,
    this.onSkip,
    this.width = 320,
    required this.child,
  });

  /// The steps.
  final List<MinimalTourStep> steps;

  /// The index of the step that shows; null for no tour.
  final int? step;

  /// Called with the index of the step to show next, and with null at the end
  /// of the tour.
  final ValueChanged<int?> onStepChanged;

  /// Called when the reader is done with the last step.
  final VoidCallback? onFinish;

  /// Called when the reader leaves the tour early, with its button or Escape.
  final VoidCallback? onSkip;

  /// The most the width of the card can be.
  final double width;

  /// The screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // The spotlight's corners: a control's, out by the room round it.
    final hole = MinimalSpacing.s8 + MinimalSpacing.s4;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: MinimalSpacing.s8,
              margin: MinimalSpacing.s16,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(MinimalSpacing.s4),
            radius: hole,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: t.overlay),
      cardBuilder: (context, tour) => minimalKitArrival(
        context,
        tour.animation,
        tour.side ?? RawPopoverSide.below,
        _MinimalTourCard(step: steps[tour.step], tour: tour, width: width),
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

class _MinimalTourCard extends StatelessWidget {
  const _MinimalTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final MinimalTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = MinimalButton(
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
      child: Text(
        tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
      ),
    );
    final back = tour.back == null
        ? null
        : MinimalButton(
            key: const ValueKey('back'),
            variant: MinimalButtonVariant.secondary,
            onPressed: tour.back,
            child: Text(words.backButtonTooltip),
          );
    final wordsMinimal = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: MinimalSpacing.s16),
        ],
        Text(
          tour.stepLabel,
          style: t.caption.copyWith(color: t.mutedForeground),
        ),
        const SizedBox(height: MinimalSpacing.s4),
        Text(step.title, style: t.h3),
        if (step.description != null) ...[
          const SizedBox(height: MinimalSpacing.s4),
          DefaultTextStyle.merge(
            style: t.body.copyWith(color: t.mutedForeground),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: MinimalKitPanel(
        padding: const EdgeInsets.all(MinimalSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                // Each step starts at its top.
                key: ValueKey(tour.step),
                child: wordsMinimal,
              ),
            ),
            const SizedBox(height: MinimalSpacing.s16),
            // Skip at the start, Back and Next at the end; one under another
            // where a row does not fit.
            OverflowBar(
              alignment: tour.isLast
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: MinimalSpacing.s8,
              spacing: MinimalSpacing.s8,
              children: [
                if (!tour.isLast)
                  MinimalButton(
                    key: const ValueKey('skip'),
                    variant: MinimalButtonVariant.ghost,
                    onPressed: tour.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                OverflowBar(
                  overflowAlignment: OverflowBarAlignment.end,
                  overflowSpacing: MinimalSpacing.s8,
                  spacing: MinimalSpacing.s8,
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
