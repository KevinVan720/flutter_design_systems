import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'select.dart' show auroraOpeningMotion;

export 'package:ui_core/ui_core.dart' show RawPopoverAlign;

/// The surface of a popover, a hover card or a step of a tour.
class AuroraFloating extends StatelessWidget {
  /// A surface with [child].
  const AuroraFloating({
    super.key,
    this.animation,
    this.above = false,
    this.lit = false,
    this.style,
    required this.child,
  });

  /// How far it is open; null is always open.
  final Animation<double>? animation;

  /// Whether it is above what opened it.
  final bool above;

  /// Whether the edge next to what opened it is lit.
  final bool lit;

  /// Its style, over [AuroraThemeData.popoverStyle].
  final AuroraStyle? style;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).popoverStyle,
    ], const {});
    final c = part.colors;
    return AuroraOpening(
      part: part,
      animation: animation,
      face: AuroraFace(
        fill: c.float,
        hairline: 0.09,
        radius: 17,
        reach: 0,
        lift: 22,
        flare: !lit || part.isPlain
            ? null
            : AuroraFlare(
                strength: 0.5,
                width: 0.5,
                height: 16,
                maxWidth: 200,
                fromTop: !above,
              ),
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

RawPopoverPlacement _placementOf(RawPopoverAlign align) => RawPopoverPlacement(
  align: align,
  gap: 8,
  margin: 12,
  matchAnchorWidth: false,
  maxWidth: 360,
  preferredExtent: 240,
);

/// A small panel that a button opens, for a filter or a short form.
///
/// [builder] builds the button and opens the panel with `anchor.toggle`. For a
/// list of actions, use an [AuroraMenu].
///
/// ```dart
/// AuroraPopover(
///   semanticLabel: 'Filter',
///   builder: (context, anchor) => AuroraButton(
///     onPressed: anchor.toggle,
///     child: const Text('Filter'),
///   ),
///   content: (context, close) => const Text('Only open tasks'),
/// )
/// ```
///
/// {@category Overlays}
class AuroraPopover extends StatelessWidget {
  /// A panel with [content] that opens from what [builder] builds.
  const AuroraPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.width = 320,
    this.style,
  });

  /// Builds the button.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds what is on it. Call `close` to close it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it lines up with the start, the middle or the end of the button.
  /// Use [RawPopoverAlign.end] for a button at the end of the page.
  final RawPopoverAlign align;

  /// Its greatest width.
  final double width;

  /// Its style, over [AuroraThemeData.popoverStyle]: the light, the background,
  /// the text, the corners and the space inside.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: auroraOpeningMotion,
    semanticLabel: semanticLabel,
    placement: _placementOf(align),
    anchorBuilder: builder,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: AuroraFloating(
        animation: info.animation,
        above: info.side == RawPopoverSide.above,
        lit: true,
        style: style,
        child: RawScrollingBody(
          minChildHeight: auroraFieldRoom(context),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A preview that opens when the mouse is over [child] or it has the keyboard
/// focus, such as a profile for a name. It can't be opened with a finger, so
/// show what is on it elsewhere too.
///
/// ```dart
/// AuroraHoverCard(
///   card: (context) => const Text('Ada Lovelace, analyst'),
///   child: AuroraLink(onPressed: openAda, child: const Text('Ada')),
/// )
/// ```
///
/// {@category Overlays}
class AuroraHoverCard extends StatelessWidget {
  /// A card for [child], built by [card].
  const AuroraHoverCard({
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

  /// The style of the card, over [AuroraThemeData.popoverStyle]: the
  /// background, the text, the corners and the space inside.
  final AuroraStyle? style;

  /// What the card is for.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: auroraOpeningMotion,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placementOf(RawPopoverAlign.start),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: AuroraFloating(
        animation: info.animation,
        above: info.side == RawPopoverSide.above,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
