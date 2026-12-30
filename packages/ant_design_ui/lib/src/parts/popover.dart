import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// A box with any content that opens from a button, such as a filter or a short
/// form.
///
/// [builder] builds the button and opens the popover with `anchor.toggle`. A
/// press outside or Escape closes it.
///
/// For a list of actions, use an [AntDropdown].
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
  /// A popover with [content].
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

  /// A popover that opens while the pointer is on [child] or it has the focus,
  /// such as a card about a person.
  ///
  /// It doesn't open with a finger, so don't put anything important only there.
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

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor)? builder;

  /// The widget it opens from, for [AntPopover.hover].
  final Widget? child;

  /// Builds the content. Call `close` to close the popover.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The title.
  final Widget? title;

  /// The name for a screen reader, when the [title] isn't enough.
  final String? semanticLabel;

  /// The side of the button where it opens, or the other side without space
  /// there.
  final AntPlacement placement;

  /// The largest width.
  final double width;

  /// Whether it has an arrow to the button.
  final bool arrow;

  /// Its style, over [AntThemeData.popoverStyle].
  ///
  /// Doesn't use `iconSize`, `minimumSize` and `mouseCursor`.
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
        align: antAlignOf(placement),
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
