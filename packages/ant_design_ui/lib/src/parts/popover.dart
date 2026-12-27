import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// A piece that opens from a button and holds what the app puts on it: a
/// filter, a short form, an explanation.
///
/// [builder] builds the button and opens the popover with its anchor's
/// `toggle`. A press outside, Escape or the `close` that [content] is given
/// close it, and the focus goes back to the button. For a list of actions take
/// an [AntDropdown].
///
/// ```dart
/// AntPopover(
///   title: const Text('Filter'),
///   builder: (context, anchor) => AntButton(
///     onPressed: anchor.toggle,
///     child: const Text('Filter'),
///   ),
///   content: (context, close) => const Text('Only open tasks'),
/// )
/// ```
///
/// {@category Overlays}
class AntPopover extends StatelessWidget {
  /// A popover of [content] that opens from what [builder] builds.
  const AntPopover({
    super.key,
    required this.builder,
    required this.content,
    this.title,
    this.semanticLabel,
    this.placement = AntPlacement.top,
    this.width = 336,
    this.arrow = true,
    this.style,
  }) : child = null;

  /// A look ahead at what [child] stands for, while a pointer rests on it or it
  /// has keyboard focus: a person's card over their name.
  ///
  /// A finger never sees it, so nothing may be found only there.
  const AntPopover.hover({
    super.key,
    required Widget this.child,
    required this.content,
    this.title,
    this.placement = AntPlacement.top,
    this.width = 336,
    this.arrow = true,
    this.style,
  }) : builder = null,
       semanticLabel = null;

  /// Builds the button.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor)? builder;

  /// What the pointer rests on, for [AntPopover.hover].
  final Widget? child;

  /// Builds what is on it; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// A short name at its top.
  final Widget? title;

  /// Its name for a screen reader, where the [title] is not enough.
  final String? semanticLabel;

  /// Where it stands; across the button where there is no room.
  final AntPlacement placement;

  /// How wide it is at most.
  final double width;

  /// Whether an arrow points at the button.
  final bool arrow;

  /// Its look over [AntThemeData.popoverStyle]: the piece, the words, the
  /// corner and the padding.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final hovers = child != null;
    return RawPopover(
      motion: antPopoverMotion,
      trigger: hovers ? RawPopoverTrigger.hover : RawPopoverTrigger.press,
      focusOnOpen: !hovers,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        side: antSideOf(placement),
        align: RawPopoverAlign.center,
        gap: arrow ? 12 : 4,
        margin: 8,
        matchAnchorWidth: false,
        maxWidth: width,
        preferredExtent: 200,
      ),
      anchorBuilder: (context, anchor) => child ?? builder!(context, anchor),
      overlayBuilder: _panel,
    );
  }

  Widget _panel(BuildContext context, RawPopoverInfo info) {
    final layers = [style, AntTheme.of(context).popoverStyle];
    final part = AntPart(context, layers, const {});
    final type = part.type;
    final name = title;
    final body = content(context, info.close);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: AntFloating(
        info: info,
        arrow: arrow,
        layers: layers,
        padding: part.isMobile
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
            : const EdgeInsets.all(12),
        child: RawScrollingBody(
          minChildHeight: MediaQuery.textScalerOf(context).scale(40) + 40,
          childMayScroll: true,
          child: name == null
              ? body
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: part.metrics.xs,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 177),
                      child: Semantics(
                        header: true,
                        child: DefaultTextStyle(
                          style: part.text(
                            type.base.copyWith(fontWeight: FontWeight.w600),
                            part.ink(part.colors.text),
                          ),
                          child: name,
                        ),
                      ),
                    ),
                    Flexible(child: body),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntPlacement>('placement', placement))
      ..add(FlagProperty('arrow', value: arrow, ifFalse: 'no arrow'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
