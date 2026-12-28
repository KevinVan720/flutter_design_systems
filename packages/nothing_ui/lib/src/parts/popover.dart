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
class NothingFloating extends StatelessWidget {
  /// A piece holding [child].
  const NothingFloating({
    super.key,
    this.animation,
    this.alignment = Alignment.topCenter,
    this.clip = false,
    this.overDim = false,
    this.style,
    required this.child,
  });

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// The side toward what opened it, which keeps its place as it grows.
  final AlignmentGeometry alignment;

  /// Whether [child] reaches its corners, and is cut there.
  final bool clip;

  /// Whether the page behind it is dimmed: it has the ground of a dialog then.
  final bool overDim;

  /// Its look over [NothingThemeData.popoverStyle].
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
        // It may lie over the lit part of the page too, which is as grey.
        line: overDim && c.isDark ? c.rim : null,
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

/// A piece that opens from a button and holds what the app puts on it: a
/// filter, a short form, an explanation.
///
/// [builder] builds the button and opens the popover with its anchor's
/// `toggle`. A press outside, Escape or the `close` that [content] is given
/// close it, and the focus goes back to the button. For a list of actions take
/// a [NothingMenu].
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
  /// A popover of [content] that opens from what [builder] builds.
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

  /// Builds what is on it; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// How wide it is at most.
  final double width;

  /// The edge of what opens it that it lines up with: its start, or its end
  /// where it stands at the end of a page.
  final RawPopoverAlign align;

  /// Its look over [NothingThemeData.popoverStyle]: the face, the
  /// words, the corner and the padding.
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

/// A look ahead at what [child] stands for, while a pointer rests on it or it
/// has keyboard focus: a person's card over their name.
///
/// A finger never sees it, so nothing may be found only there.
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
  /// [child], with [card] beside it.
  const NothingHoverCard({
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

  /// The card's look over [NothingThemeData.popoverStyle]: the face, the words,
  /// the corner and the padding.
  final NothingStyle? style;

  /// What the pointer rests on.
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
