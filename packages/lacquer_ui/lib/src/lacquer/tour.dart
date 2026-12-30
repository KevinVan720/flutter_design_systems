/// A tour of a page, one step after another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'overlays.dart' show LacquerPanel;
import 'text_field.dart' show LacquerMenuReveal;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// A step of a [LacquerTour]: the widget it is about, and the text on its card.
///
/// ```dart
/// LacquerTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class LacquerTourStep {
  /// A step that points at [target].
  const LacquerTourStep({
    this.target,
    required this.title,
    this.description,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget that the step is about; when null, the card is in
  /// the middle.
  final GlobalKey? target;

  /// The title.
  final String title;

  /// A text or any other widget below the title.
  final Widget? description;

  /// A picture above the title.
  final Widget? media;

  /// The side of the widget that the card is on, where it has room.
  final RawPopoverSide side;

  /// Whether the widget can be used during the step.
  final bool targetInteractive;
}

/// Shows the user around a page: one widget after another is highlighted, with
/// a card that explains it.
///
/// ```dart
/// LacquerTour(steps: [LacquerTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class LacquerTour extends StatelessWidget {
  /// A tour with [steps] over [child].
  const LacquerTour({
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
  final List<LacquerTourStep> steps;

  /// The current step; null shows no tour.
  final int? step;

  /// Called with the index of the next step, and with null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the user finishes the last step.
  final VoidCallback? onFinish;

  /// Called when the user skips the rest, also with Escape.
  final VoidCallback? onSkip;

  /// The largest width of a step.
  final double width;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    // The spotlight's corners: square, the Deco steps' own.
    final hole = 0.0;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: LacquerSpacing.medium,
              margin: LacquerSpacing.regular,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(LacquerSpacing.small),
            radius: hole,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.spring(
        dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
        stiffness: LacquerMotion.of(context).panelSpring.stiffness,
      ),
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: theme.colors.scrim),
      cardBuilder: (context, tour) => LacquerMenuReveal(
        animation: tour.animation,
        below: tour.side != RawPopoverSide.above,
        child: _LacquerTourCard(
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

class _LacquerTourCard extends StatelessWidget {
  const _LacquerTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final LacquerTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = LacquerButton.primary(
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
      child: Text(
        tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
      ),
    );
    final back = tour.back == null
        ? null
        : LacquerButton(
            key: const ValueKey('back'),
            onPressed: tour.back,
            child: Text(words.backButtonTooltip),
          );
    final wordsLacquer = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: LacquerSpacing.regular),
        ],
        Text(
          tour.stepLabel,
          style: theme.textTheme.secondary.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: LacquerSpacing.tight),
        Text(step.title, style: theme.textTheme.heading),
        if (step.description != null) ...[
          const SizedBox(height: LacquerSpacing.tight),
          DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.textMuted),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: LacquerPanel(
        // A coach mark is no lead surface: no corner mount.
        style: const LacquerStyle(
          slots: {
            LacquerFrameSlots.mount: WidgetStatePropertyAll<LacquerMount>(
              LacquerMount.none,
            ),
          },
        ),
        child: Padding(
          padding: const EdgeInsets.all(LacquerSpacing.large),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  // Each step starts at its top.
                  key: ValueKey(tour.step),
                  child: wordsLacquer,
                ),
              ),
              const SizedBox(height: LacquerSpacing.regular),
              // Skip at the start, Back and Next at the end; one under another
              // where a row does not fit.
              OverflowBar(
                alignment: tour.isLast
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                overflowSpacing: LacquerSpacing.small,
                spacing: LacquerSpacing.small,
                children: [
                  if (!tour.isLast)
                    LacquerButton.text(
                      key: const ValueKey('skip'),
                      onPressed: tour.skip,
                      child: Text(words.tourSkipButtonLabel),
                    ),
                  OverflowBar(
                    overflowAlignment: OverflowBarAlignment.end,
                    overflowSpacing: LacquerSpacing.small,
                    spacing: LacquerSpacing.small,
                    children: [?back, next],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
