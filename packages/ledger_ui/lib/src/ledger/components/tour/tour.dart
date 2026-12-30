/// A tour of a page.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../button/button.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// A step of a [LedgerTour].
///
/// ```dart
/// LedgerTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class LedgerTourStep {
  /// A step that points at [target].
  const LedgerTourStep({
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
/// LedgerTour(steps: [LedgerTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class LedgerTour extends StatelessWidget {
  /// A tour of [child].
  const LedgerTour({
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
  final List<LedgerTourStep> steps;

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
    final t = context.ledgerTheme;
    // The spotlight's corners: the slip's own, out by the room round it.
    final hole = LedgerSpacing.s6;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: LedgerSpacing.s8,
              margin: LedgerSpacing.s12,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(LedgerSpacing.s6),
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
      cardBuilder: (context, tour) => FadeTransition(
        opacity: tour.animation,
        child: _LedgerTourCard(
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

class _LedgerTourCard extends StatelessWidget {
  const _LedgerTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final LedgerTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([t.components.popover], const {});
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = LedgerButton.filled(
      Text(tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel),
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
    );
    final back = tour.back == null
        ? null
        : LedgerButton(
            Text(words.backButtonTooltip),
            key: const ValueKey('back'),
            onPressed: tour.back,
          );
    final wordsLedger = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: LedgerSpacing.s16),
        ],
        Text(tour.stepLabel, style: t.meta.copyWith(color: t.textSecondary)),
        const SizedBox(height: LedgerSpacing.s4),
        Text(step.title, style: t.title),
        if (step.description != null) ...[
          const SizedBox(height: LedgerSpacing.s4),
          DefaultTextStyle.merge(
            style: t.body.copyWith(color: t.textSecondary),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: DecoratedBox(
        decoration: so.paper(
          RawBoxDecoration(
            color: t.surface,
            borderRadius: ledgerRadius(t, so, RawCorner.small),
            border: Border.all(color: t.border),
            boxShadow: t.menuShadow,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(LedgerSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  // Each step starts at its top.
                  key: ValueKey(tour.step),
                  child: wordsLedger,
                ),
              ),
              const SizedBox(height: LedgerSpacing.s16),
              // Skip at the start, Back and Next at the end; one under another
              // where a row does not fit.
              OverflowBar(
                alignment: tour.isLast
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                overflowSpacing: LedgerSpacing.s8,
                spacing: LedgerSpacing.s8,
                children: [
                  if (!tour.isLast)
                    LedgerButton.text(
                      Text(words.tourSkipButtonLabel),
                      key: const ValueKey('skip'),
                      onPressed: tour.skip,
                    ),
                  OverflowBar(
                    overflowAlignment: OverflowBarAlignment.end,
                    overflowSpacing: LedgerSpacing.s8,
                    spacing: LedgerSpacing.s8,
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
