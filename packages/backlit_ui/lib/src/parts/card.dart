import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The lamp behind a panel that stands for something running. On a dark wall it
/// has less power than a button's, so that the largest thing on a page doesn't
/// shine the most.
BacklitLamp backlitRunningLamp(BacklitColors colors) =>
    BacklitLamp(power: colors.isDark ? 0.16 : 0.24, gap: 15);

/// A panel that hangs in front of the page, for the one thing on it that stands
/// apart. The other sections of a page stand on the wall itself, without a card.
///
/// With [running] it stands for something that goes on now, such as a timer: it
/// has a lamp behind it. One on a page. Without light it has a line round it, so
/// give what runs words too.
///
/// With [onTap] the whole panel is pressed. It is a [BacklitWall] for the light
/// of what stands on it.
///
/// ```dart
/// BacklitCard(
///   running: timer.isRunning,
///   child: TimerPanel(timer),
/// )
/// ```
///
/// {@category Containers}
class BacklitCard extends StatelessWidget {
  /// A panel round [child].
  const BacklitCard({
    super.key,
    required this.child,
    this.onTap,
    this.running = false,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// What stands on it.
  final Widget child;

  /// Called on a press on the panel; null for one that is not pressed.
  final VoidCallback? onTap;

  /// Whether it stands for something that goes on now.
  final bool running;

  /// What a screen reader says in place of what is on it.
  final String? semanticLabel;

  /// Its focus when it is pressed; its own when null.
  final FocusNode? focusNode;

  /// Its states when it is pressed, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.cardStyle]: the light, the panel, the
  /// corner, the padding and the cursor.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).cardStyle];
    final tap = onTap;
    if (tap == null) return _panel(BacklitPart(context, layers, const {}));
    return RawButton(
      onPressed: tap,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: BacklitPart.cursor(layers),
      builder: (context, states, _) =>
          BacklitPressable(child: _panel(BacklitPart(context, layers, states))),
    );
  }

  Widget _panel(BacklitPart part) {
    final c = part.colors;
    final over = part.isOver && part.fillSaysOver;
    return BacklitSurface(
      states: part.states,
      effects: part.effects,
      isWall: true,
      face: part.face(
        BacklitFace(
          fill: over
              ? Color.lerp(c.panel, c.ink, part.isPressed ? 0.12 : 0.06)!
              : c.panel,
          radius: 26,
          gap: 15,
          touch: onTap == null ? 0 : 1,
          lamp: running && !part.isPlain ? backlitRunningLamp(c) : null,
          edge: running && part.isPlain ? c.ink : null,
        ),
      ),
      child: Padding(
        padding: part.padding(
          const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
        ),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('running', value: running, ifTrue: 'running'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
