import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'float.dart';
import 'select.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverAlign;

/// The panel a popover, a hover card and a tour's card stand on. Not exported.
class BacklitFloating extends StatelessWidget {
  /// A panel holding [child].
  const BacklitFloating({
    super.key,
    this.animation,
    this.lit = true,
    this.style,
    required this.child,
  });

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// Whether its lamp is a menu's; quieter when it isn't.
  final bool lit;

  /// Its look over [BacklitThemeData.popoverStyle].
  final BacklitStyle? style;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).popoverStyle,
    ], const {});
    final c = part.colors;
    return BacklitFloat(
      part: part,
      animation: animation,
      face: BacklitFace(
        fill: c.panel,
        radius: 24,
        touch: 0,
        lamp: part.isPlain ? null : (lit ? backlitMenuLamp : backlitQuietLamp),
        edge: part.isPlain ? backlitPlainEdge(part) : null,
      ),
      child: DefaultTextStyle(
        style: part.text(part.theme.textTheme.body, part.ink(c.ink)),
        child: Padding(
          padding: part.padding(const EdgeInsets.all(22)),
          child: child,
        ),
      ),
    );
  }
}

RawPopoverPlacement _placementOf(RawPopoverAlign align) => RawPopoverPlacement(
  align: align,
  gap: 12,
  margin: 12,
  matchAnchorWidth: false,
  maxWidth: 360,
  preferredExtent: 240,
);

/// A panel that opens from a button and holds what the app puts on it: a
/// filter, a short form, an explanation.
///
/// [builder] builds the button and opens the popover with its anchor's
/// `toggle`. A press outside, Escape or the `close` that [content] is given
/// close it, and the focus goes back to the button. For a list of actions take
/// a [BacklitMenu].
///
/// ```dart
/// BacklitPopover(
///   semanticLabel: 'Filter',
///   builder: (context, anchor) => BacklitButton(
///     onPressed: anchor.toggle,
///     child: const Text('Filter'),
///   ),
///   content: (context, close) => const Text('Only open tasks'),
/// )
/// ```
///
/// {@category Overlays}
class BacklitPopover extends StatelessWidget {
  /// A popover of [content] that opens from what [builder] builds.
  const BacklitPopover({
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

  /// Its look over [BacklitThemeData.popoverStyle]: the light, the panel, the
  /// words, the corner and the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: backlitOpeningMotion,
    semanticLabel: semanticLabel,
    placement: _placementOf(align),
    anchorBuilder: builder,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: BacklitFloating(
        animation: info.animation,
        style: style,
        child: RawScrollingBody(
          minChildHeight: backlitFieldRoom(context),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// A look ahead at what [child] stands for, while a pointer rests on it or it
/// has keyboard focus: a person's card over their name.
///
/// A finger never sees it, so nothing may be found only there.
///
/// ```dart
/// BacklitHoverCard(
///   card: (context) => const Text('Ada Lovelace, analyst'),
///   child: BacklitLink(onPressed: openAda, child: const Text('Ada')),
/// )
/// ```
///
/// {@category Overlays}
class BacklitHoverCard extends StatelessWidget {
  /// [child], with [card] beside it.
  const BacklitHoverCard({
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

  /// The card's look over [BacklitThemeData.popoverStyle]: the light, the panel,
  /// the words, the corner and the padding.
  final BacklitStyle? style;

  /// What the pointer rests on.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: backlitOpeningMotion,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placementOf(RawPopoverAlign.start),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: BacklitFloating(
        animation: info.animation,
        lit: false,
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
