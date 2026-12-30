import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../components/pressable/pressable.dart';
import '../theme.dart';
import 'face.dart';
import 'pointer_wash.dart';

/// Shows a press and the focus on a control as [LedgerPressable] does, for one that gets its states from elsewhere.
class LedgerStateSurface extends StatelessWidget {
  /// Shows [states] on [child].
  const LedgerStateSurface({
    required this.states,
    required this.borderRadius,
    required this.child,
    this.ringInsets = EdgeInsets.zero,
    this.sinks = true,
    this.showsOverlay = true,
    super.key,
  });

  /// The states of the control.
  final Set<WidgetState> states;

  /// The corners of [child].
  final BorderRadiusGeometry borderRadius;

  /// How far inside [child] its background is.
  final EdgeInsetsGeometry ringInsets;

  /// Whether a press makes it darker. If false, show the press yourself.
  final bool sinks;

  /// Whether a press makes the background darker too, and not only what is on it.
  final bool showsOverlay;

  /// The control.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>('borderRadius', borderRadius),
      )
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('ringInsets', ringInsets))
      ..add(FlagProperty('sinks', value: sinks, ifTrue: 'sinks'))
      ..add(
        FlagProperty('showsOverlay', value: showsOverlay, ifTrue: 'washes'),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final held = states.contains(WidgetState.pressed);
    final face = LedgerPressStates(states: states, child: child);
    return LedgerFocusRing(
      borderRadius: borderRadius,
      insets: ringInsets,
      color: t.textPrimary,
      shown: states.contains(WidgetState.focused),
      child: sinks
          ? LedgerEase(
              // A press goes its own depth past where the pointer left the
              // surface.
              value: held
                  ? LedgerImpression.pressed +
                        (states.contains(WidgetState.hovered)
                            ? LedgerPointerWash.depth
                            : 0)
                  : LedgerPointerWash.shows(states)
                  ? LedgerPointerWash.depth
                  : 0,
              builder: (context, depth, face) => LedgerImpression(
                color: t.textPrimary,
                depth: depth,
                borderRadius: showsOverlay
                    ? borderRadius.resolve(Directionality.of(context))
                    : null,
                child: face,
              ),
              child: face,
            )
          : face,
    );
  }
}
