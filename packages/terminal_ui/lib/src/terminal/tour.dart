/// A tour of a page.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'components/button.dart';
import 'components/pane.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// A step of a [TermTour].
///
/// ```dart
/// TermTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class TermTourStep {
  /// A step that points at [target].
  const TermTourStep({
    this.target,
    required this.title,
    this.description,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget it points at; null shows the card in the middle of
  /// the screen.
  final GlobalKey? target;

  /// The title of the card.
  final String title;

  /// The text of the card.
  final Widget? description;

  /// A picture above the text.
  final Widget? media;

  /// The side of the widget the card is at, if there is room.
  final RawPopoverSide side;

  /// Whether the widget can be used during the step.
  final bool targetInteractive;
}

/// Shows what is on a page, step by step, with a card beside each thing.
///
/// ```dart
/// TermTour(steps: [TermTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class TermTour extends StatelessWidget {
  /// A tour of [child].
  const TermTour({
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
  final List<TermTourStep> steps;

  /// The current step; null shows no tour.
  final int? step;

  /// Called with the next step, or with null at the end.
  final ValueChanged<int?> onStepChanged;

  /// Called when "Done" is pressed on the last step, before [onStepChanged].
  final VoidCallback? onFinish;

  /// Called when the tour is skipped, before [onStepChanged].
  final VoidCallback? onSkip;

  /// The greatest width of the card.
  final double width;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    // The spotlight's corners: square, as the grid's cells are.
    final hole = 0.0;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: 0.0,
              margin: 8.0,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(4),
            radius: hole,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      // There at once, and gone: a terminal fades nothing.
      motion: RawMotion.none,
      barrierBuilder: (context, hole, radius) => RawTourBarrier(
        hole: hole,
        radius: radius,
        color: theme.background.withValues(alpha: 0.72),
      ),
      cardBuilder: (context, tour) =>
          _TermTourCard(step: steps[tour.step], tour: tour, width: width),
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

class _TermTourCard extends StatelessWidget {
  const _TermTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final TermTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = TermButton.filled(
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
      label: Text(
        tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
      ),
    );
    final back = tour.back == null
        ? null
        : TermButton(
            key: const ValueKey('back'),
            onPressed: tour.back,
            label: Text(words.backButtonTooltip),
          );
    final wordsTerm = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[step.media!, const SizedBox(height: 0)],
        Text(step.title, style: theme.boldStyle),
        if (step.description != null) ...[
          const SizedBox(height: 0),
          DefaultTextStyle.merge(
            style: theme.textStyle,
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: TermPane(
        raised: true,
        focused: true,
        title: Text(tour.stepLabel),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                // Each step starts at its top.
                key: ValueKey(tour.step),
                child: wordsTerm,
              ),
            ),
            const SizedBox(height: 0),
            // Skip at the start, Back and Next at the end; one under another
            // where a row does not fit.
            OverflowBar(
              alignment: tour.isLast
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: 8,
              spacing: 8,
              children: [
                if (!tour.isLast)
                  TermButton(
                    key: const ValueKey('skip'),
                    onPressed: tour.skip,
                    label: Text(words.tourSkipButtonLabel),
                  ),
                OverflowBar(
                  overflowAlignment: OverflowBarAlignment.end,
                  overflowSpacing: 8,
                  spacing: 8,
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
