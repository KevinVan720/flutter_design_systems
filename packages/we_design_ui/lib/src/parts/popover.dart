import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'opening.dart';

/// The box of a popover, a hover card and a card of a tour.
class WeFloating extends StatelessWidget {
  /// A background for [child].
  const WeFloating({
    super.key,
    this.animation,
    this.style,
    required this.child,
  });

  /// How visible it is, from 0 to 1; null shows it at once.
  final Animation<double>? animation;

  /// The style, over [WeThemeData.popoverStyle].
  final WeStyle? style;

  /// The content.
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

/// A box with any content that opens from a button, such as a filter or a short
/// form.
///
/// [builder] builds the button and opens the popover with `anchor.toggle`. A
/// press outside or Escape closes it.
///
/// For a list of actions use a [WeMenu].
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
  /// A popover with [content].
  const WePopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 320,
    this.alignEnd = false,
    this.style,
  });

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds the content. Call `close` to close the popover.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The largest width.
  final double width;

  /// Whether its end is at the end of the button instead of its start at the
  /// start.
  final bool alignEnd;

  /// Its style, over [WeThemeData.popoverStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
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

/// Shows more about [child] while the pointer is on it or it has the keyboard's
/// focus, such as a card about a person.
///
/// It never opens for touch, so show what is important in another place too.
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
  /// A card for [child].
  const WeHoverCard({
    super.key,
    required this.card,
    this.width = 300,
    this.style,
    required this.child,
  });

  /// Builds the content of the card.
  final WidgetBuilder card;

  /// The greatest width of the card; a quarter more for touch.
  final double width;

  /// Its style, over [WeThemeData.popoverStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  /// The widget that the card is about.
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
