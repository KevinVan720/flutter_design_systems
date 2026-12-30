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

/// A box with any content that opens from a button, such as a filter or a short
/// form.
///
/// [builder] builds the button and opens the popover with `anchor.toggle`. A
/// press outside or Escape closes it.
///
/// For a list of actions use a [SpectrumMenu].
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
  /// A popover with [content].
  const SpectrumPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.placement = SpectrumPlacement.bottom,
    this.alignEnd = false,
    this.width = 336,
    this.showArrow = true,
    this.padding = const EdgeInsets.all(8),
    this.style,
  });

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds the content. Call `close` to close the popover.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The side of the button where it opens, or the other side without space
  /// there.
  final SpectrumPlacement placement;

  /// Whether it is aligned with the end of the button instead of the start or
  /// the middle.
  final bool alignEnd;

  /// The greatest width; a quarter more for touch.
  final double width;

  /// Whether it has an arrow that points at the button.
  final bool showArrow;

  /// The space around the content.
  final EdgeInsetsGeometry padding;

  /// Its style, over [SpectrumThemeData.popoverStyle].
  ///
  /// Doesn't use `iconSize`, `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: spectrumOpeningMotion,
    semanticLabel: semanticLabel,
    placement: _placementOf(
      arrow: showArrow,
      width: width * SpectrumTheme.of(context).textTheme.scale.factor,
      side: spectrumSideOf(placement),
      align: alignEnd
          ? RawPopoverAlign.end
          : showArrow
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
        showsArrow: showArrow,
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
      ..add(FlagProperty('showArrow', value: showArrow, ifFalse: 'no arrow'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows more about [child] while the pointer is on it or it has the keyboard's
/// focus, such as a card about a person.
///
/// It never opens for touch, so show what is important in another place too.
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
  /// A card for [child].
  const SpectrumHoverCard({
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

  /// Its style, over [SpectrumThemeData.popoverStyle].
  ///
  /// Doesn't use `iconSize`, `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  /// The widget that the card is about.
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
