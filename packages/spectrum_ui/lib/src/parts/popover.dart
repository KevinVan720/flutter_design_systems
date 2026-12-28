import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

RawPopoverPlacement _placementOf({
  required bool arrow,
  required double width,
  required RawPopoverAlign align,
  RawPopoverSide side = RawPopoverSide.below,
}) => RawPopoverPlacement(
  side: side,
  align: align,
  gap: arrow ? 16 : 8,
  margin: 12,
  matchAnchorWidth: false,
  maxWidth: width,
  preferredExtent: 240,
);

/// A piece that opens from a button and holds what the app puts on it: a
/// filter, a short form, an explanation.
///
/// [builder] builds the button and opens the popover with its anchor's
/// `toggle`. A press outside, Escape or the `close` that [content] is given
/// close it, and the focus goes back to the button. For a list of actions take
/// a [SpectrumMenu].
///
/// ```dart
/// SpectrumPopover(
///   semanticLabel: 'Filter',
///   builder: (context, anchor) => SpectrumActionButton(
///     onPressed: anchor.toggle,
///     child: const Text('Filter'),
///   ),
///   content: (context, close) => const Text('Only open tasks'),
/// )
/// ```
///
/// {@category Overlays}
class SpectrumPopover extends StatelessWidget {
  /// A popover of [content] that opens from what [builder] builds.
  const SpectrumPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.placement = SpectrumPlacement.bottom,
    this.alignEnd = false,
    this.width = 336,
    this.showsArrow = true,
    this.padding = const EdgeInsets.all(8),
    this.style,
  });

  /// Builds the button.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds what is on it; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Where it stands; across the button where there is no room.
  final SpectrumPlacement placement;

  /// Whether its end stands under the end of what opened it, for a button at
  /// the end of a row.
  final bool alignEnd;

  /// How wide it is at most: 336, 416 or 576 in Spectrum, and a quarter more
  /// under a finger.
  final double width;

  /// Whether an arrow points at the button; without one it stands nearer, at the
  /// button's start.
  final bool showsArrow;

  /// The room round what is on it.
  final EdgeInsetsGeometry padding;

  /// Its look over [SpectrumThemeData.popoverStyle]: the piece, the
  /// words, the corner and the padding.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: spectrumOpeningMotion,
    semanticLabel: semanticLabel,
    placement: _placementOf(
      arrow: showsArrow,
      width: width * SpectrumTheme.of(context).textTheme.scale.factor,
      side: spectrumSideOf(placement),
      align: alignEnd
          ? RawPopoverAlign.end
          : showsArrow
          ? RawPopoverAlign.center
          : RawPopoverAlign.start,
    ),
    anchorBuilder: (context, anchor) =>
        SpectrumOpener(isOpen: anchor.isOpen, child: builder(context, anchor)),
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width * SpectrumTheme.of(context).textTheme.scale.factor,
        maxHeight: info.maxSize.height,
      ),
      child: SpectrumFloating(
        info: info,
        showsArrow: showsArrow,
        layers: [style, SpectrumTheme.of(context).popoverStyle],
        padding: padding,
        child: RawScrollingBody(
          minChildHeight: MediaQuery.textScalerOf(context).scale(40) + 40,
          childMayScroll: true,
          child: content(context, info.close),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'at the end'))
      ..add(DoubleProperty('width', width, defaultValue: 336.0))
      ..add(FlagProperty('showsArrow', value: showsArrow, ifFalse: 'no arrow'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A look ahead at what [child] stands for, while a pointer rests on it or it
/// has keyboard focus: a person's card over their name.
///
/// A finger never sees it, so nothing may be found only there.
///
/// ```dart
/// SpectrumHoverCard(
///   card: (context) => const Text('Ada Lovelace, analyst'),
///   child: SpectrumLink(onPressed: openAda, child: const Text('Ada')),
/// )
/// ```
///
/// {@category Overlays}
class SpectrumHoverCard extends StatelessWidget {
  /// [child], with [card] beside it.
  const SpectrumHoverCard({
    super.key,
    required this.card,
    this.width = 300,
    this.style,
    required this.child,
  });

  /// Builds the card.
  final WidgetBuilder card;

  /// How wide the card is at most.
  final double width;

  /// The card's look over [SpectrumThemeData.popoverStyle]: the piece, the words,
  /// the corner and the padding.
  final SpectrumStyle? style;

  /// What the pointer rests on.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: spectrumOpeningMotion,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placementOf(
      arrow: false,
      width: width * SpectrumTheme.of(context).textTheme.scale.factor,
      align: RawPopoverAlign.start,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width * SpectrumTheme.of(context).textTheme.scale.factor,
        maxHeight: info.maxSize.height,
      ),
      child: SpectrumFloating(
        info: info,
        layers: [style, SpectrumTheme.of(context).popoverStyle],
        padding: const EdgeInsets.all(8),
        child: SingleChildScrollView(child: Builder(builder: card)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: 300.0))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
