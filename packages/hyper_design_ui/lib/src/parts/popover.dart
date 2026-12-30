import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'select.dart' show hyperOpeningMotion;

/// The piece a popover, a hover card and a tour's card stand on. Not exported.
class HyperFloating extends StatelessWidget {
  /// A piece holding [child].
  const HyperFloating({
    super.key,
    this.info,
    this.animation,
    this.side,
    this.style,
    required this.child,
  });

  /// How open it is, and where it opened from; without it and [animation] it is
  /// simply there.
  final RawPopoverInfo? info;

  /// How open it is, where it is no popover: a tour's card.
  final Animation<double>? animation;

  /// The side of the tour's target it stands on.
  final RawPopoverSide? side;

  /// Its look over [HyperThemeData.popoverStyle].
  final HyperStyle? style;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).popoverStyle,
    ], const {});
    final c = part.colors;
    final opened = info;
    return HyperOpening(
      part: part,
      animation: opened?.animation ?? animation,
      from: opened == null
          ? switch (side) {
              RawPopoverSide.above => Alignment.bottomCenter,
              RawPopoverSide.below => Alignment.topCenter,
              _ => Alignment.center,
            }
          : hyperGrowsFrom(opened, part.direction),
      face: HyperFace(
        fill: c.menu,
        edge: part.floatEdge,
        edgeWidth: part.floatEdge == null ? 0 : 1,
        material: HyperMaterial.glass,
        radius: 22,
        smooth: HyperFace.soft,
        lift: HyperLift.high,
      ),
      child: DefaultTextStyle(
        style: part.text(part.theme.textTheme.body, part.ink(c.ink)),
        child: Padding(
          padding: part.padding(const EdgeInsets.all(16)),
          child: child,
        ),
      ),
    );
  }
}

const RawPopoverPlacement _placement = RawPopoverPlacement(
  gap: 8,
  margin: 12,
  matchAnchorWidth: false,
  maxWidth: 360,
  preferredExtent: 240,
);

/// A piece that opens from a button and holds what the app puts on it: a
/// filter, a short form, an explanation.
///
/// [builder] builds the button and opens the popover with its anchor's
/// `toggle`. A press outside, Escape or the `close` that [content] is given
/// close it, and the focus goes back to the button. For a list of actions take
/// a [HyperMenu].
///
/// ```dart
/// HyperPopover(
///   semanticLabel: 'Filter',
///   builder: (context, anchor) => HyperButton(
///     onPressed: anchor.toggle,
///     child: const Text('Filter'),
///   ),
///   content: (context, close) => const Text('Only open tasks'),
/// )
/// ```
///
/// {@category Overlays}
class HyperPopover extends StatelessWidget {
  /// A popover of [content] that opens from what [builder] builds.
  const HyperPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 320,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// Builds the button.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds what is on it; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// How wide it is at most.
  final double width;

  /// The edge of what opens it that it lines up with: its start, or its end
  /// where it stands at the end of a page.
  final RawPopoverAlign align;

  /// Its look over [HyperThemeData.popoverStyle]: the feel, the face, the
  /// words, the corner and the padding.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: hyperOpeningMotion,
    consumeOutsideTaps: true,
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: align,
      gap: _placement.gap,
      margin: _placement.margin,
      matchAnchorWidth: _placement.matchAnchorWidth,
      maxWidth: _placement.maxWidth,
      preferredExtent: _placement.preferredExtent,
    ),
    anchorBuilder: builder,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: HyperFloating(
        info: info,
        style: style,
        child: RawScrollingBody(
          minChildHeight: hyperFieldRoom(context),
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
      ..add(DoubleProperty('width', width, defaultValue: 320.0))
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      )
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A look ahead at what [child] stands for, while a pointer rests on it or it
/// has keyboard focus: a person's card over their name.
///
/// A finger never sees it, so nothing may be found only there.
///
/// ```dart
/// HyperHoverCard(
///   card: (context) => const Text('Ada Lovelace, analyst'),
///   child: HyperLink(onPressed: openAda, child: const Text('Ada')),
/// )
/// ```
///
/// {@category Overlays}
class HyperHoverCard extends StatelessWidget {
  /// [child], with [card] beside it.
  const HyperHoverCard({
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

  /// The card's look over [HyperThemeData.popoverStyle]: the face, the words,
  /// the corner and the padding.
  final HyperStyle? style;

  /// What the pointer rests on.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: hyperOpeningMotion,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placement,
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: HyperFloating(
        info: info,
        style: style,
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
