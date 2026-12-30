import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'select.dart' show hyperOpeningMotion;

/// The surface of a popover, a hover card or a step of a tour.
class HyperFloating extends StatelessWidget {
  /// A surface with [child].
  const HyperFloating({
    super.key,
    this.info,
    this.animation,
    this.side,
    this.style,
    required this.child,
  });

  /// How far it is open, and what opened it; without it and [animation] it is
  /// always open.
  final RawPopoverInfo? info;

  /// How far it is open; null is always open.
  final Animation<double>? animation;

  /// The side of the widget it explains, for the card of a tour.
  final RawPopoverSide? side;

  /// Its style, over [HyperThemeData.popoverStyle].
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

/// A small panel that a button opens, for a filter or a short form. [builder]
/// builds the button and opens the panel with `anchor.toggle`. For a list of
/// actions, use a [HyperMenu].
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
  /// A panel with [content] that opens from what [builder] builds.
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

  /// Builds what is on it. Call `close` to close it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its greatest width.
  final double width;

  /// Whether it lines up with the start, the middle or the end of the button.
  /// Use [RawPopoverAlign.end] for a button at the end of the page.
  final RawPopoverAlign align;

  /// Its style, over [HyperThemeData.popoverStyle]: the background, the text,
  /// the corners and the space inside.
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

/// A preview that opens when the mouse is over [child] or it has the keyboard
/// focus, such as a profile for a name. It can't be opened with a finger, so
/// show what is on it elsewhere too.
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
  /// A card for [child], built by [card].
  const HyperHoverCard({
    super.key,
    required this.card,
    this.width = 300,
    this.style,
    required this.child,
  });

  /// Builds the card.
  final WidgetBuilder card;

  /// The greatest width of the card.
  final double width;

  /// The style of the card, over [HyperThemeData.popoverStyle]: the background,
  /// the text, the corners and the space inside.
  final HyperStyle? style;

  /// What the card is for.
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
