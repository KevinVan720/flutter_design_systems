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

/// The piece a popover, a hover card and a tour's card stand on. Not exported.
class AuroraFloating extends StatelessWidget {
  /// A piece holding [child].
  const AuroraFloating({
    super.key,
    this.animation,
    this.above = false,
    this.lit = false,
    this.style,
    required this.child,
  });

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// Whether it stands over what opened it.
  final bool above;

  /// Whether the side toward what opened it is lit.
  final bool lit;

  /// Its look over [AuroraThemeData.popoverStyle].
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

/// A piece that opens from a button and holds what the app puts on it: a
/// filter, a short form, an explanation.
///
/// [builder] builds the button and opens the popover with its anchor's
/// `toggle`. A press outside, Escape or the `close` that [content] is given
/// close it, and the focus goes back to the button. For a list of actions take
/// an [AuroraMenu].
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
  /// A popover of [content] that opens from what [builder] builds.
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

  /// Builds what is on it; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// How it lines up with what opens it: with its start, its middle or its end.
  /// At the end of a page a popover that ends with its button is
  /// [RawPopoverAlign.end].
  final RawPopoverAlign align;

  /// How wide it is at most.
  final double width;

  /// Its look over [AuroraThemeData.popoverStyle]: the light, the face, the
  /// words, the corner and the padding.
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

/// A look ahead at what [child] stands for, while a pointer rests on it or it
/// has keyboard focus: a person's card over their name.
///
/// A finger never sees it, so nothing may be found only there.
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
  /// [child], with [card] beside it.
  const AuroraHoverCard({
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

  /// The card's look over [AuroraThemeData.popoverStyle]: the face, the words,
  /// the corner and the padding.
  final AuroraStyle? style;

  /// What the pointer rests on.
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
