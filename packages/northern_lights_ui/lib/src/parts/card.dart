import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The light of a panel that stands for something running.
const AuroraFlare auroraRunningFlare = AuroraFlare(
  width: 0.90,
  height: 104,
  fold: 0.34,
  curtain: 26,
);

/// A section of a page on a quiet grey panel.
///
/// With [running] it stands for something that goes on now, such as a timer:
/// a curtain of colours hangs over its lower edge and drifts slowly. One on a
/// page. Without light it has a white edge, so give what runs words too.
///
/// With [onTap] the whole panel is pressed.
///
/// ```dart
/// AuroraCard(
///   running: timer.isRunning,
///   child: TimerPanel(timer),
/// )
/// ```
///
/// {@category Containers}
class AuroraCard extends StatelessWidget {
  /// A panel round [child].
  const AuroraCard({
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

  /// Its look over [AuroraThemeData.cardStyle]: the light, the panel, the
  /// corner, the padding and the cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).cardStyle];
    final tap = onTap;
    if (tap == null) return _panel(AuroraPart(context, layers, const {}));
    return RawButton(
      onPressed: tap,
      semanticLabel: semanticLabel,
      // A control on the card is reached apart from it.
      mergeSemantics: false,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: AuroraPart.cursor(layers),
      builder: (context, states, _) =>
          AuroraTouch(child: _panel(AuroraPart(context, layers, states))),
    );
  }

  Widget _panel(AuroraPart part) {
    final c = part.colors;
    final Color fill;
    if (part.isOver) {
      fill = part.isPlain && part.isPressed ? part.raisedOver : c.piece;
    } else {
      fill = c.panel;
    }
    return AuroraSurface(
      states: part.states,
      effects: part.effects,
      running: running,
      face: part.face(
        AuroraFace(
          fill: fill,
          hairline: running ? (part.isPlain ? 0.30 : 0.05) : 0,
          radius: 20,
          reach: onTap == null ? 0 : 1,
          flare: running && !part.isPlain ? auroraRunningFlare : null,
        ),
      ),
      child: Padding(
        padding: part.padding(
          const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
