/// Tours that explain a page step by step.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../internal/tokens/scrim_tokens.g.dart';
import '../parts/entering.dart';
import '../spacing.dart';
import '../theme.dart';
import 'buttons.dart';
import 'menus.dart' show ExpressivePopoverSurface;

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// One step of an [ExpressiveTour].
///
/// ```dart
/// ExpressiveTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class ExpressiveTourStep {
  /// A step that points at [target].
  const ExpressiveTourStep({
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

  /// The title.
  final String title;

  /// A text or any other widget below the title.
  final Widget? description;

  /// A picture above the title.
  final Widget? media;

  /// The side of the target on which the card is, when there is room.
  final RawPopoverSide side;

  /// Whether the target can be used during the step.
  final bool targetInteractive;
}

/// Explains a page: one widget after the other is highlighted, with a card
/// beside it.
///
/// The page scrolls to each widget by itself. For a single explanation use an
/// `ExpressiveCoachMark`.
///
/// ```dart
/// ExpressiveTour(steps: [ExpressiveTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class ExpressiveTour extends StatelessWidget {
  /// A tour of [child].
  const ExpressiveTour({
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
  final List<ExpressiveTourStep> steps;

  /// The current step; null shows no tour.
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
    final theme = context.expressiveTheme;
    // The spotlight's corners: the medium step, out by the room round it.
    final hole = 12.0 + ExpressiveSpacing.s8;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: ExpressiveSpacing.s8,
              margin: ExpressiveSpacing.s16,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(ExpressiveSpacing.s8),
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
        color: theme.colors
            .role(ExpressiveScrimTokens.containerColor)
            .withValues(alpha: ExpressiveScrimTokens.containerOpacity),
      ),
      cardBuilder: (context, tour) => expressiveEntering(
        tour.animation,
        _ExpressiveTourCard(step: steps[tour.step], tour: tour, width: width),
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

class _ExpressiveTourCard extends StatelessWidget {
  const _ExpressiveTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final ExpressiveTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = ExpressiveFilledButton(
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
      child: Text(
        tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
      ),
    );
    final back = tour.back == null
        ? null
        : ExpressiveTextButton(
            key: const ValueKey('back'),
            onPressed: tour.back,
            child: Text(words.backButtonTooltip),
          );
    final wordsExpressive = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: ExpressiveSpacing.s16),
        ],
        Text(
          tour.stepLabel,
          style: theme.type.labelMedium.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: ExpressiveSpacing.s4),
        Text(
          step.title,
          style: theme.type.titleMedium.copyWith(color: colors.onSurface),
        ),
        if (step.description != null) ...[
          const SizedBox(height: ExpressiveSpacing.s4),
          DefaultTextStyle.merge(
            style: theme.type.bodyMedium.copyWith(
              color: colors.onSurfaceVariant,
            ),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: ExpressivePopoverSurface(
        padding: const EdgeInsets.all(ExpressiveSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                // Each step starts at its top.
                key: ValueKey(tour.step),
                child: wordsExpressive,
              ),
            ),
            const SizedBox(height: ExpressiveSpacing.s16),
            // Skip at the start, Back and Next at the end; one under another
            // where a row does not fit.
            OverflowBar(
              alignment: tour.isLast
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: ExpressiveSpacing.s8,
              spacing: ExpressiveSpacing.s8,
              children: [
                if (!tour.isLast)
                  ExpressiveTextButton(
                    key: const ValueKey('skip'),
                    onPressed: tour.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                OverflowBar(
                  overflowAlignment: OverflowBarAlignment.end,
                  overflowSpacing: ExpressiveSpacing.s8,
                  spacing: ExpressiveSpacing.s8,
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
