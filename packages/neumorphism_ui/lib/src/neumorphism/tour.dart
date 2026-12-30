/// Neumorphism's tour of a page, [NeumorphicTour].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart' show NeumorphicButton;
import 'helpers/panel.dart' show NeumorphicPanel;
import 'helpers/veil.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// A step of a [NeumorphicTour].
///
/// ```dart
/// NeumorphicTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class NeumorphicTourStep {
  /// A step that points at [target], or is in the middle of the screen without
  /// one, such as a welcome.
  const NeumorphicTourStep({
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
/// NeumorphicTour(steps: [NeumorphicTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class NeumorphicTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const NeumorphicTour({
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
  final List<NeumorphicTourStep> steps;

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
    final t = NeumorphicTheme.of(context);
    // The spotlight's corners: a control's, out by the room round it.
    final hole = 12.0 + 8;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: 16,
              margin: 16,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(8),
            radius: hole,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      barrierBuilder: (context, hole, radius) => RawTourBarrier(
        hole: hole,
        radius: radius,
        color: neumorphicVeil(t.colors),
      ),
      cardBuilder: (context, tour) =>
          _NeumorphicTourCard(step: steps[tour.step], tour: tour, width: width),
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

class _NeumorphicTourCard extends StatelessWidget {
  const _NeumorphicTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final NeumorphicTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = NeumorphicButton.filled(
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
      child: Text(
        tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
      ),
    );
    final back = tour.back == null
        ? null
        : NeumorphicButton(
            key: const ValueKey('back'),
            onPressed: tour.back,
            child: Text(words.backButtonTooltip),
          );
    final wordsNeumorphic = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[step.media!, const SizedBox(height: 16)],
        Text(tour.stepLabel, style: t.textTheme.caption),
        const SizedBox(height: 4),
        Text(step.title, style: t.textTheme.title),
        if (step.description != null) ...[
          const SizedBox(height: 4),
          DefaultTextStyle.merge(
            style: t.textTheme.body,
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: NeumorphicPanel(
        presence: tour.animation,
        side: tour.side ?? RawPopoverSide.below,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                // Each step starts at its top.
                key: ValueKey(tour.step),
                child: wordsNeumorphic,
              ),
            ),
            const SizedBox(height: 16),
            // Skip at the start, Back and Next at the end; one under another
            // where a row does not fit.
            OverflowBar(
              alignment: tour.isLast
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: 12,
              spacing: 12,
              children: [
                if (!tour.isLast)
                  NeumorphicButton.text(
                    key: const ValueKey('skip'),
                    onPressed: tour.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                OverflowBar(
                  overflowAlignment: OverflowBarAlignment.end,
                  overflowSpacing: 12,
                  spacing: 12,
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
