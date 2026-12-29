import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'opening.dart';

/// The piece a popover, a hover card and a tour's card stand on. Not exported.
class WeFloating extends StatelessWidget {
  /// A piece holding [child].
  const WeFloating({
    super.key,
    this.animation,
    this.style,
    required this.child,
  });

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// Its look over [WeThemeData.popoverStyle].
  final WeStyle? style;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => WeOverPage(builder: _piece);

  Widget _piece(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).popoverStyle,
    ], const {});
    final c = part.colors;
    final content = Padding(
      padding: part.padding(const EdgeInsets.all(weSide)),
      child: WeGround.raised(child: child),
    );
    final face = part.face(
      WeFace(
        fill: c.raised,
        line: c.line,
        lineWidth: weLine,
        radius: part.corners.menu,
        lift: 1,
      ),
    );
    return WeOpening(
      animation: animation,
      face: face,
      child: DefaultTextStyle(
        style: part.text(part.type.body, part.ink(c.ink)),
        child: content,
      ),
    );
  }
}

RawPopoverPlacement _placement({bool alignEnd = false}) => RawPopoverPlacement(
  align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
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
/// a [WeMenu].
///
/// ```dart
/// WePopover(
///   semanticLabel: 'Filter',
///   builder: (context, anchor) => WeButton(
///     onPressed: anchor.toggle,
///     child: const Text('Filter'),
///   ),
///   content: (context, close) => const Text('Only open tasks'),
/// )
/// ```
///
/// {@category Overlays}
class WePopover extends StatelessWidget {
  /// A popover of [content] that opens from what [builder] builds.
  const WePopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 320,
    this.alignEnd = false,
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

  /// Whether it ends where its button ends, as at the end of a page, and does
  /// not begin where that begins.
  final bool alignEnd;

  /// Its look over [WeThemeData.popoverStyle]: the ground, the
  /// words, the corner and the padding.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: weOpeningMotion,
    semanticLabel: semanticLabel,
    placement: _placement(alignEnd: alignEnd),
    anchorBuilder: builder,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: WeFloating(
        animation: info.animation,
        style: style,
        child: RawScrollingBody(
          minChildHeight: weFieldRoom(context),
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
        FlagProperty(
          'alignEnd',
          value: alignEnd,
          ifTrue: 'ends with its button',
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A look ahead at what [child] stands for, while a pointer rests on it or it
/// has keyboard focus: a person's card over their name.
///
/// A finger never sees it, so nothing may be found only there.
///
/// ```dart
/// WeHoverCard(
///   card: (context) => const Text('Ada Lovelace, analyst'),
///   child: WeLink(onPressed: openAda, child: const Text('Ada')),
/// )
/// ```
///
/// {@category Overlays}
class WeHoverCard extends StatelessWidget {
  /// [child], with [card] beside it.
  const WeHoverCard({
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

  /// The card's look over [WeThemeData.popoverStyle]: the ground, the
  /// words, the corner and the padding.
  final WeStyle? style;

  /// What the pointer rests on.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: weOpeningMotion,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placement(),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: WeFloating(
        animation: info.animation,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
