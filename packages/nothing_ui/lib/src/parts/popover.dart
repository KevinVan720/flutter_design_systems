import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'opening.dart';

/// The surface of a popover, a hover card or a step of a tour.
class NothingFloating extends StatelessWidget {
  /// A surface with [child].
  const NothingFloating({
    super.key,
    this.animation,
    this.alignment = Alignment.topCenter,
    this.clip = false,
    this.overDim = false,
    this.style,
    required this.child,
  });

  /// How far it is open; null is always open.
  final Animation<double>? animation;

  /// The side toward what opened it, which stays in its place while it grows.
  final AlignmentGeometry alignment;

  /// Whether [child] goes to the edges and is cut at the corners.
  final bool clip;

  /// Whether the page behind it is darker. It has the background of a dialog
  /// then.
  final bool overDim;

  /// Its style, over [NothingThemeData.popoverStyle].
  final NothingStyle? style;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => NothingOverPage(builder: _piece);

  Widget _piece(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).popoverStyle,
    ], const {});
    final c = part.colors;
    final content = Padding(
      padding: part.padding(const EdgeInsets.all(16)),
      child: NothingGround.card(child: child),
    );
    return NothingOpening(
      part: part,
      animation: animation,
      alignment: alignment,
      face: NothingFace(
        fill: overDim ? c.panel : c.menu,
        line: part.openEdge,
        radius: part.corners.menu,
        lift: 6,
      ),
      child: DefaultTextStyle(
        style: part.text(part.type.body, part.ink(c.ink)),
        child: clip
            ? ClipRRect(
                borderRadius:
                    part.look.borderRadius?.resolve(part.direction) ??
                    BorderRadius.circular(part.corners.menu),
                child: content,
              )
            : content,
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
/// actions, use a [NothingMenu].
///
/// ```dart
/// NothingPopover(
///   semanticLabel: 'Filter',
///   builder: (context, anchor) => NothingButton(
///     onPressed: anchor.toggle,
///     child: const Text('Filter'),
///   ),
///   content: (context, close) => const Text('Only open tasks'),
/// )
/// ```
///
/// {@category Overlays}
class NothingPopover extends StatelessWidget {
  /// A panel with [content] that opens from what [builder] builds.
  const NothingPopover({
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

  /// Its style, over [NothingThemeData.popoverStyle]: the background, the text,
  /// the corners and the space inside.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: nothingOpeningMotion,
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
      child: NothingFloating(
        animation: info.animation,
        alignment: nothingOpensFrom(info),
        style: style,
        child: RawScrollingBody(
          minChildHeight: nothingFieldRoom(context),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// A preview that opens when the mouse is over [child] or it has the keyboard
/// focus, such as a profile for a name. It can't be opened with a finger, so
/// show what is on it elsewhere too.
///
/// ```dart
/// NothingHoverCard(
///   card: (context) => const Text('Ada Lovelace, analyst'),
///   child: NothingLink(onPressed: openAda, child: const Text('Ada')),
/// )
/// ```
///
/// {@category Overlays}
class NothingHoverCard extends StatelessWidget {
  /// A card for [child], built by [card].
  const NothingHoverCard({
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

  /// The style of the card, over [NothingThemeData.popoverStyle]: the
  /// background, the text, the corners and the space inside.
  final NothingStyle? style;

  /// What the card is for.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: nothingOpeningMotion,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placement,
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: NothingFloating(
        animation: info.animation,
        alignment: nothingOpensFrom(info),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
