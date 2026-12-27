import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// Words about [child] on a small piece over it: they come after a pointer has
/// rested on it for half a second, on a long press, and while it has keyboard
/// focus.
///
/// A [OneIconButton] says what it does to a screen reader by itself; a
/// tooltip says it to everybody else.
///
/// ```dart
/// OneTooltip(
///   message: 'Start a timer',
///   child: OneIconButton(
///     icon: const OneIcon(OneIcons.timer),
///     semanticLabel: 'Start a timer',
///     onPressed: start,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class OneTooltip extends StatelessWidget {
  /// [child] with [message] over it, or [richMessage].
  const OneTooltip({
    super.key,
    this.message,
    this.richMessage,
    this.style,
    required this.child,
  }) : assert(
         message != null || richMessage != null,
         'A tooltip needs a message or a richMessage.',
       );

  /// The words; a screen reader reads them too.
  final String? message;

  /// What is shown in place of [message]: words in several styles, a key.
  final Widget? richMessage;

  /// Its look over [OneThemeData.tooltipStyle]: the face, the words, the
  /// corner and the padding.
  final OneStyle? style;

  /// What it is about.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 8,
        matchAnchorWidth: false,
        maxWidth: 280,
        preferredExtent: 48,
      ),
      builder: (context, position) => RawTooltip(
        semanticsTooltip: message,
        hoverDelay: const Duration(milliseconds: 500),
        positionDelegate: position,
        tooltipBuilder: (context, animation) => ExcludeSemantics(
          excluding: message != null,
          child: _build(context, animation),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  Widget _build(BuildContext context, Animation<double> animation) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).tooltipStyle,
    ], const {});
    final c = part.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: OneOpening(
        part: part,
        animation: animation,
        least: 0.9,
        face: OneFace(fill: c.menu, radius: 14, lift: OneLift.high),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          ),
          child: DefaultTextStyle(
            style: part.text(part.theme.textTheme.secondary, part.ink(c.ink)),
            child: richMessage ?? Text(message!),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
