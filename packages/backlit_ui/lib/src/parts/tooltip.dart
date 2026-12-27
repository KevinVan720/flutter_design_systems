import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'float.dart';
import 'select.dart' show backlitPlainEdge;

/// Words about [child] on a small panel over it: they come after a pointer has
/// rested on it for half a second, on a long press, and while it has keyboard
/// focus.
///
/// A [BacklitIconButton] says what it does to a screen reader by itself; a
/// tooltip says it to everybody else. Where both have the same words, a screen
/// reader hears them once.
///
/// ```dart
/// BacklitTooltip(
///   message: 'Start a timer',
///   child: BacklitIconButton(
///     icon: const BacklitIcon(BacklitIcons.timer),
///     semanticLabel: 'Start a timer',
///     onPressed: start,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class BacklitTooltip extends StatelessWidget {
  /// [child] with [message] over it, or [richMessage].
  const BacklitTooltip({
    super.key,
    this.message,
    this.richMessage,
    this.style,
    required this.child,
  }) : assert(
         message != null || richMessage != null,
         'A tooltip needs a message or a richMessage.',
       );

  /// The words; a screen reader reads them too, unless they are the
  /// [BacklitIconButton.semanticLabel] of [child].
  final String? message;

  /// What is shown in place of [message]: words in several styles, a key.
  final Widget? richMessage;

  /// Its look over [BacklitThemeData.tooltipStyle]: the light, the panel, the words, the
  /// corner and the padding.
  final BacklitStyle? style;

  /// What it is about.
  final Widget child;

  // The web joins a control's name and its tooltip: the same words would be
  // read twice.
  bool get _repeatsName => switch (child) {
    BacklitIconButton(:final semanticLabel) => semanticLabel == message,
    _ => false,
  };

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 9,
        matchAnchorWidth: false,
        maxWidth: 280,
        preferredExtent: 48,
      ),
      builder: (context, position) => RawTooltip(
        semanticsTooltip: _repeatsName ? null : message,
        hoverDelay: const Duration(milliseconds: 500),
        positionDelegate: position,
        tooltipBuilder: _build,
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  Widget _build(BuildContext context, Animation<double> animation) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).tooltipStyle,
    ], const {});
    final c = part.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: BacklitFloat(
        part: part,
        animation: animation,
        face: BacklitFace(
          fill: c.panel,
          radius: 15,
          touch: 0,
          lamp: part.isPlain ? null : const BacklitLamp(power: 0.16, gap: 12),
          edge: part.isPlain ? backlitPlainEdge(part) : null,
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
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
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
