// Comic's side sheet, popover and hover card. ui_core runs the route and the anchoring; each surface is a Comic
// panel with the shape scheme's corners.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'layout.dart';
import 'raised.dart';
import 'rows.dart';
import 'styled.dart';
import 'theme.dart';
import 'parts/style_guard.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'knobs.dart' show ComicSpace;
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/field_room.dart';
import 'parts/glyph.dart';
import 'parts/lettered.dart';

/// Opens a [ComicSheet] at the side of the window, and completes with what it
/// is closed with.
///
/// A press outside closes it, or a swipe to its edge.
///
/// ```dart
/// showComicSheet<void>(context, builder: (_) => const ComicSheet(title: Text('Filters'), child: Text('Only unread')))
/// ```
Future<T?> showComicSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 384,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  String? closeLabel,
  String? label,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final carry = comicCarryTo(context, navigator);
  return navigator.push<T>(
    // The page behind is screened with dots (law 1), as behind every raised layer of Comic's.
    RawSideSheetRoute<T>(
      barrierBuilder: (context, animation) => ComicScreenScrim(
        animation: animation,
        color: ComicTheme.of(context).colors.scrim,
      ),
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierLabel:
          closeLabel ?? RawWidgetsLocalizations.of(context).closeButtonLabel,
      semanticLabel: label,
      builder: (context, sheet) => carry(context, Builder(builder: builder)),
    ),
  );
}

/// The content of a side sheet: a title with a close button, a [child] that
/// scrolls, and buttons at the bottom.
///
/// Open it with [showComicSheet].
///
/// ```dart
/// ComicSheet(title: Text('Filters'), child: Text('Only unread'))
/// ```
class ComicSheet extends StatelessWidget {
  /// A sheet with [child].
  const ComicSheet({
    super.key,
    this.style,
    this.title,
    required this.child,
    this.actions = const [],
    this.onClose,
    this.closeLabel,
    this.showClose = true,
  });

  /// The title.
  final Widget? title;

  /// The content.
  final Widget child;

  /// The buttons at the bottom, with the main one last.
  final List<Widget> actions;

  /// Called when the close button is pressed; it closes the sheet when null.
  final VoidCallback? onClose;

  /// The close button's name for a screen reader; "Close" in the app's language
  /// when null.
  final String? closeLabel;

  /// Whether it has a close button when [onClose] is null.
  final bool showClose;

  /// Its style, over [ComicComponentThemes.sheetStyle].
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.sheetStyle], const {});
    final rim = comicBorderSide(t, look, t.colors.darkModeLine, 3);
    final shape = (comicPartShape(
      t,
      look,
      RawCorner.large,
    )).copyWith(side: rim);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ComicSpace.close),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? t.colors.card,
            shape: shape,
          ),
          child: Padding(
            padding: shape.dimensions.add(
              look.padding(Directionality.of(context)) ??
                  EdgeInsets.all(rim.width + 6),
            ),
            child: LayoutBuilder(
              builder: (context, box) => RawScrollingBody(
                minChildHeight: comicFieldRoom(context),
                expand: box.hasTightHeight,
                top: title != null || onClose != null || showClose
                    ? Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          8,
                          8,
                          8,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: title == null
                                  ? const SizedBox.shrink()
                                  : Semantics(
                                      header: true,
                                      namesRoute: true,
                                      child: comicText(
                                        title!,
                                        comicDisplayFor(
                                          (comicTextOf(title) ?? ''),
                                          t.type.panel,
                                          locale: Localizations.maybeLocaleOf(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                            if (onClose != null || showClose)
                              ComicIconButton(
                                const ComicGlyph(RawGlyph.close),
                                semanticLabel:
                                    closeLabel ??
                                    RawWidgetsLocalizations.of(context)
                                        .closeButtonLabel,
                                onPressed:
                                    onClose ??
                                    () => Navigator.of(context).maybePop(),
                              ),
                          ],
                        ),
                      )
                    : null,
                bottom: actions.isEmpty
                    ? null
                    : ComicRuled(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            ComicSpace.gap,
                            ComicSpace.near,
                            ComicSpace.gap,
                            ComicSpace.gap,
                          ),
                          child: ComicColumn(
                            gap: 8,
                            skipEmpty: true,
                            children: actions,
                          ),
                        ),
                      ),
                child: Padding(
                  padding: const EdgeInsets.all(ComicSpace.gap),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(StringProperty('closeLabel', closeLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'showClose',
          value: showClose,
          ifFalse: 'showClose: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

Widget _panel(
  RawPopoverInfo info,
  double width,
  EdgeInsetsGeometry padding,
  Widget child, {
  ComicStyle? style,
}) => ScaleTransition(
  // A short pop from its top, opaque from the first frame: nothing fades (law 6).
  scale: Tween<double>(begin: .92, end: 1).animate(info.animation),
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: info.maxSize.height,
      maxWidth: math.min(width, info.maxSize.width),
    ),
    child: Builder(
      builder: (context) {
        final layered = ComicStyle.layered([
          style,
          ComicTheme.of(context).components.popoverStyle,
        ]);
        return ComicRaisedFrame(
          style: layered,
          padding:
              comicStyleOf([
                layered,
              ], const {}).padding(Directionality.of(context)) ??
              padding,
          child: RawScrollingBody(
            minChildHeight: comicFieldRoom(context),
            child: child,
          ),
        );
      },
    ),
  ),
);

/// A small panel that opens beside a button, such as for a filter or a few
/// settings. Escape or a press outside closes it.
///
/// For a list of commands use a menu, and for a question a dialog.
///
/// ```dart
/// ComicPopover(anchorBuilder: (context, a) => ComicButton(onPressed: a.toggle, child: Text('Filter')), builder: (context, close) => Text('Only unread'))
/// ```
class ComicPopover extends StatelessWidget {
  /// A popover that [anchorBuilder] opens.
  const ComicPopover({
    super.key,
    this.style,
    required this.anchorBuilder,
    required this.builder,
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.start,
    this.width = 320,
    this.semanticLabel,
    this.controller,
    this.onOpenChanged,
  });

  /// Its style, over [ComicComponentThemes.popoverStyle].
  final ComicStyle? style;

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor)
  anchorBuilder;

  /// Builds the content. Call `close` to close it.
  final Widget Function(BuildContext context, VoidCallback close) builder;

  /// The side it prefers.
  final RawPopoverSide side;

  /// How it is aligned with the button.
  final RawPopoverAlign align;

  /// The largest width.
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Opens and closes the panel; null creates one.
  final MenuController? controller;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  @override
  Widget build(BuildContext context) => RawPopover(
    controller: controller,
    onOpenChanged: onOpenChanged,
    semanticLabel: semanticLabel,
    // A panel of its own width ([width]), not a list: it does not take a wide anchor's width.
    placement: RawPopoverPlacement(
      side: side,
      align: align,
      gap: 8,
      matchAnchorWidth: false,
    ),
    anchorBuilder: anchorBuilder,
    overlayBuilder: (context, info) => comicOnPage(
      ComicLettered.pageOf(context),
      Builder(
        builder: (context) => _panel(
          info,
          width,
          const EdgeInsets.all(ComicSpace.gap),
          builder(context, info.close),
          style: style,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, VoidCallback close)
        >.has('builder', builder),
      )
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
      ..add(DoubleProperty('width', width, defaultValue: 320))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onOpenChanged',
          onOpenChanged,
        ),
      );
  }
}

/// Shows a [card] about [child] while the pointer is on it or it has the
/// keyboard focus.
///
/// On a touch screen a long press opens it, but not everybody finds that, so
/// show what is important in another place too.
///
/// ```dart
/// ComicHoverCard(card: Text('Inker, issue 12 on'), child: ComicLink(Text('Ada'), onPressed: open))
/// ```
class ComicHoverCard extends StatelessWidget {
  /// A card for [child].
  const ComicHoverCard({
    super.key,
    this.style,
    required this.child,
    required this.card,
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.start,
    this.width = 280,
    this.semanticLabel,
    this.controller,
  });

  /// Its style, over [ComicComponentThemes.popoverStyle].
  final ComicStyle? style;

  /// The widget that the card is about.
  final Widget child;

  /// The content of the card.
  final Widget card;

  /// The side of [child] where it opens, when there is space.
  final RawPopoverSide side;

  /// How it is aligned with [child].
  final RawPopoverAlign align;

  /// The width of the card.
  final double width;

  /// The name of the card for a screen reader.
  final String? semanticLabel;

  /// Opens and closes it from outside, as for a tap on a phone; null creates
  /// one.
  final MenuController? controller;

  @override
  Widget build(BuildContext context) => RawPopover(
    controller: controller,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    semanticLabel: semanticLabel,
    // A panel of its own width ([width]), not a list: it does not take a wide anchor's width.
    placement: RawPopoverPlacement(
      side: side,
      align: align,
      gap: 8,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => comicOnPage(
      ComicLettered.pageOf(context),
      _panel(
        info,
        width,
        const EdgeInsets.all(ComicSpace.gap),
        card,
        style: style,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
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
      ..add(DoubleProperty('width', width, defaultValue: 280))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// A step of a [ComicTour].
@immutable
class ComicTourStep {
  /// A step about [target].
  const ComicTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget that the step is about; when null, the card is in
  /// the middle.
  final GlobalKey? target;

  /// The title.
  final String title;

  /// The text.
  final String body;

  /// A picture above the title.
  final Widget? media;

  /// The side of the target the card stands on, where it has room.
  final RawPopoverSide side;

  /// Whether the target can be used during the step.
  final bool targetInteractive;
}

/// Shows the user around a page: one widget after another is highlighted, with
/// a card that explains it.
///
/// ```dart
/// ComicTour(steps: [ComicTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class ComicTour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
  const ComicTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<ComicTourStep> steps;

  /// The index of the current step; null when the tour isn't running.
  final int? step;

  /// Called with the index of the next step, and with null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the user finishes the last step.
  final VoidCallback? onFinish;

  /// Called when the user skips the rest.
  final VoidCallback? onSkip;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: ComicSpace.close,
              margin: ComicSpace.close,
            ),
            padding: const EdgeInsets.all(ComicSpace.close),
            radius: t.shapeScheme.corners.medium,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      barrierBuilder: (context, hole, radius) => Stack(
        fit: StackFit.expand,
        children: [
          RawTourBarrier(hole: hole, radius: radius, color: c.scrim),
          // The spotlight inked round, as a panel is.
          if (hole != null)
            Positioned.fromRect(
              rect: hole,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: c.outline, width: t.stroke),
                  borderRadius: BorderRadius.circular(radius),
                ),
              ),
            ),
        ],
      ),
      cardBuilder: (context, tour) => ScaleTransition(
        scale: Tween<double>(begin: .92, end: 1).animate(tour.animation),
        alignment: Alignment.topCenter,
        child: _TourCard(step: steps[tour.step], tour: tour),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ComicTourStep>('steps', steps))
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

// A step's card: the popover's raised panel, inked and dropped on its shadow,
// holding the step's place, its title lettered, its words and its buttons.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final ComicTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final words = RawWidgetsLocalizations.of(context);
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
                  style: t.type.meta.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: ComicSpace.tight),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: ComicSpace.close),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: comicDisplayFor(
                      step.title,
                      t.type.item,
                      locale: Localizations.maybeLocaleOf(context),
                    ),
                  ),
                ),
                const SizedBox(height: ComicSpace.tight),
                Text(step.body, style: t.type.body),
              ],
            ),
          ),
        ),
        const SizedBox(height: ComicSpace.gap),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          alignment: WrapAlignment.end,
          spacing: ComicSpace.close,
          runSpacing: ComicSpace.close,
          children: [
            if (!tour.isLast)
              ComicButton.text(
                key: const ValueKey('skip'),
                onPressed: tour.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (tour.back case final back?)
              ComicButton(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            ComicButton.filled(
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
          child: ComicRaisedFrame(
            style: ComicStyle.layered([t.components.popoverStyle]),
            padding: const EdgeInsets.all(ComicSpace.gap),
            child: content,
          ),
        );
      },
    );
  }
}
