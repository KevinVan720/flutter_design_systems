import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../knobs.dart' show civicSpringOf;
import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/menu_row.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../parts/tip_hold.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../link/link.dart';

/// A small panel that opens beside a button, such as with an explanation.
///
/// [builder] builds the button and opens the panel with `anchor.toggle`. What
/// everybody has to read belongs on the page.
///
/// ```dart
/// CivicPopover(
///   title: Text('Who counts as a visitor'),
///   content: const Text('Anyone staying less than 14 days who does not live at the address.'),
///   builder: (context, anchor) => CivicLink(
///     onPressed: anchor.toggle,
///     child: const Text('Who counts as a visitor?'),
///   ),
/// )
/// ```
class CivicPopover extends StatelessWidget {
  /// A panel with [content].
  const CivicPopover({
    super.key,
    required this.builder,
    required this.content,
    this.title,
    this.semanticLabel,
    this.width = 320,
    this.controller,
    this.onOpenChanged,
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The content.
  final Widget content;

  /// The title.
  final Widget? title;

  /// The name for a screen reader; [title] when null.
  final String? semanticLabel;

  /// The width; less on a narrow screen.
  final double width;

  /// Opens and closes the panel; null creates one.
  final MenuController? controller;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The side of the button where it opens; the opposite one when there is no
  /// space.
  final RawPopoverSide side;

  /// Which side of the button it is aligned with.
  final RawPopoverAlign align;

  /// Its style, over [CivicThemeData.popoverStyle].
  ///
  /// Doesn't use `iconSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: civicSpringOf(context.civicTheme.motion.state).dampingRatio,
      stiffness: civicSpringOf(context.civicTheme.motion.state).stiffness,
    ),
    controller: controller,
    semanticLabel: semanticLabel ?? civicTextOf(title),
    onOpenChanged: onOpenChanged,
    placement: RawPopoverPlacement(
      side: side,
      align: align,
      gap: CivicSpacing.s8,
      preferredExtent: 200,
      matchAnchorWidth: false,
      maxWidth: width,
    ),
    // While the popover is open the control's tip stands down.
    anchorBuilder: (context, anchor) =>
        CivicTipHold(held: anchor.isOpen, child: builder(context, anchor)),
    overlayBuilder: (context, info) {
      final t = context.civicTheme;
      final text = context.civicText;
      final so = RawStyleOf([style, t.popoverStyle], const {});
      final heading = title;
      final ink = so.foregroundColor ?? t.textPrimary;
      // In dark mode what floats stands on the raised band, and what it holds
      // takes that band for its page.
      final face = so.backgroundColor ?? (t.isDark ? t.surface : t.background);
      // Its width: an app's, else [width]; never past the room it has.
      final asked = civicAskedSize(so, Size(width, 0));
      return civicRise(
        animation: info.animation,
        fromAbove: info.side == RawPopoverSide.below,
        child: SizedBox(
          width: math.min(asked.width, info.maxSize.width),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: info.maxSize.height),
            child: civicSized(
              so,
              DecoratedBox(
                decoration: civicFloating(
                  color: face,
                  hairline: so.sideColor ?? t.floatingEdge,
                  dark: t.isDark,
                  shape: civicShape(t, so, RawCorner.small),
                  shadows: so.shadows,
                  side: so.side,
                ),
                child: CivicTheme(
                  data: t.copyWith(background: face),
                  child: SingleChildScrollView(
                    padding:
                        so.padding(Directionality.of(context)) ??
                        const EdgeInsets.all(CivicSpacing.s16),
                    child: DefaultTextStyle(
                      style: text.body.copyWith(color: ink),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: CivicSpacing.s8,
                        children: [
                          if (heading != null)
                            Semantics(
                              header: true,
                              child: civicText(
                                heading,
                                text.headingS
                                    .merge(so.textStyle)
                                    .copyWith(color: ink),
                              ),
                            ),
                          content,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 320))
      ..add(
        EnumProperty<RawPopoverSide>(
          'side',
          side,
          defaultValue: RawPopoverSide.below,
        ),
      )
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// A step of a [CivicTour].
@immutable
class CivicTourStep {
  /// A step that points at [target].
  const CivicTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget it points at; when null, the step is in the middle
  /// of the screen.
  final GlobalKey? target;

  /// The title.
  final String title;

  /// The text.
  final String body;

  /// A picture above the title; null for none.
  final Widget? media;

  /// The side of the target where the step is; the opposite one when there is
  /// no space.
  final RawPopoverSide side;

  /// Whether the target can be pressed during the step.
  final bool targetInteractive;
}

/// Shows people a page in steps. Each step points at one widget and explains
/// it.
///
/// Keep the current [step] in your state and change it in [onStepChanged]; null
/// shows no step.
///
/// ```dart
/// CivicTour(steps: [CivicTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class CivicTour extends StatelessWidget {
  /// A tour with [steps] over [child].
  const CivicTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<CivicTourStep> steps;

  /// The index of the current step; null when the tour isn't running.
  final int? step;

  /// Called with the index of the step to show, and with null at the end.
  final ValueChanged<int?> onStepChanged;

  /// Called when the last step is done.
  final VoidCallback? onFinish;

  /// Called when the user skips the rest.
  final VoidCallback? onSkip;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: CivicSpacing.s8,
              margin: CivicSpacing.s8,
            ),
            padding: const EdgeInsets.all(CivicSpacing.s8),
            radius: t.shapeScheme.corners.small,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.spring(
        dampingRatio: civicSpringOf(t.motion.state).dampingRatio,
        stiffness: civicSpringOf(t.motion.state).stiffness,
      ),
      barrierBuilder: (context, hole, radius) => RawTourBarrier(
        hole: hole,
        radius: radius,
        // The dialog's scrim: in dark mode black and deeper.
        color: t.isDark
            ? const Color(0xFF000000).withValues(alpha: 0.85)
            : const Color(0xFF0C1116).withValues(alpha: 0.6),
      ),
      cardBuilder: (context, tour) => civicRise(
        animation: tour.animation,
        fromAbove: tour.side != RawPopoverSide.above,
        child: _TourCard(step: steps[tour.step], tour: tour),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<CivicTourStep>('steps', steps))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onSkip', onSkip));
  }
}

// The widest a tour's card stands.
const double _tourWidth = 320;

// A step's card: the popover's floating panel (the page's surface, in dark mode
// the raised band, on a hairline and the soft shadow) holding the step's
// place, its title and words, and its controls.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final CivicTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final words = RawWidgetsLocalizations.of(context);
    final so = RawStyleOf([t.popoverStyle], const {});
    // In dark mode what floats stands on the raised band.
    final face = t.isDark ? t.surface : t.background;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In a short window the words scroll, the buttons stay in view.
        Flexible(
          child: SingleChildScrollView(
            // Each step starts at its top.
            key: ValueKey(tour.step),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tour.stepLabel,
                  style: text.caption.copyWith(color: t.textSecondary),
                ),
                const SizedBox(height: CivicSpacing.s4),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: CivicSpacing.s8),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: text.headingS.copyWith(color: t.textPrimary),
                  ),
                ),
                const SizedBox(height: CivicSpacing.s4),
                Text(
                  step.body,
                  style: text.body.copyWith(color: t.textPrimary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: CivicSpacing.s16),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          // On a phone Next spans the card, and Skip stands over its middle.
          alignment: MediaQuery.sizeOf(context).width < CivicLayout.medium
              ? WrapAlignment.center
              : WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CivicSpacing.s8,
          runSpacing: CivicSpacing.s8,
          children: [
            if (!tour.isLast)
              // Its words in the middle of its target, a link's own stand at
              // the start.
              RawTapTargetPadding(
                key: const ValueKey('skip'),
                minSize: civicTapTarget(
                  context,
                  RawStyleOf([t.linkStyle], const {}),
                ),
                child: RawTapTargetScope(
                  targets: const RawTapTargets(
                    touch: Size.zero,
                    pointer: Size.zero,
                  ),
                  child: CivicLink(
                    onPressed: tour.skip,
                    style: const CivicStyle(tapTargetSize: Size.zero),
                    child: Text(words.tourSkipButtonLabel),
                  ),
                ),
              ),
            if (tour.back case final back?)
              CivicButton.secondary(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            CivicButton(
              key: const ValueKey('next'),
              autofocus: true,
              onPressed: tour.next,
              child: Text(
                tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
              ),
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth < _tourWidth ? box.maxWidth : _tourWidth;
        return SizedBox(
          width: width,
          child: DecoratedBox(
            decoration: civicFloating(
              color: face,
              hairline: t.floatingEdge,
              dark: t.isDark,
              shape: civicShape(t, so, RawCorner.small),
            ),
            child: CivicTheme(
              data: t.copyWith(background: face),
              child: Padding(
                padding: const EdgeInsets.all(CivicSpacing.s16),
                child: DefaultTextStyle(
                  style: text.body.copyWith(color: t.textPrimary),
                  child: content,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
