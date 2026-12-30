import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/motion.dart';

// Not exported.

/// The light where a finger presses glass, which also shows on the glass around
/// it.
class HyperLight extends ChangeNotifier {
  /// Its position in the window.
  Offset at = Offset.zero;

  /// How bright it is, from 0 to 1.
  double strength = 0;

  /// How far it reaches.
  static const double reach = 150;

  void _set(double value) {
    strength = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  /// Moves it to [place].
  void move(Offset place) {
    at = place;
    notifyListeners();
  }
}

/// Holds the light for the glass in [child].
class HyperLightScope extends StatefulWidget {
  /// One light for all of [child].
  const HyperLightScope({super.key, required this.child});

  /// The content.
  final Widget child;

  /// The light at [context], or null.
  static HyperLightState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LightScope>()?.state;

  @override
  State<HyperLightScope> createState() => HyperLightState();
}

/// Turns the light of a [HyperLightScope] on and off.
class HyperLightState extends State<HyperLightScope>
    with SingleTickerProviderStateMixin {
  /// The light.
  final HyperLight light = HyperLight();

  late final Ticker _ticker = createTicker(_tick);
  SpringSimulation? _way;
  double _to = 0;
  bool _still = false;

  /// Turns it on at [place]. With [still], for the system setting for less
  /// motion, it doesn't fade.
  void press(Offset place, {required bool still}) {
    light.at = place;
    _still = still;
    _go(1, HyperMotion.pressIn);
  }

  /// Turns it off where it is.
  void release() {
    if (light.strength == 0 && _way == null) return;
    _go(0, HyperMotion.lightOut);
  }

  void _go(double to, RawMotion motion) {
    if (_still) {
      _way = null;
      _ticker.stop();
      light._set(to);
      return;
    }
    final spring = switch (motion) {
      RawSpringMotion(:final spring) => spring,
      _ => SpringDescription.withDampingRatio(mass: 1, stiffness: 400),
    };
    _to = to;
    _way = SpringSimulation(spring, light.strength, to, 0);
    if (_ticker.isActive) _ticker.stop();
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final way = _way;
    if (way == null) return;
    final t = elapsed.inMicroseconds / 1e6;
    final done = way.isDone(t);
    light._set(done ? _to : way.x(t));
    if (done) {
      _way = null;
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _LightScope(state: this, child: widget.child);
}

class _LightScope extends InheritedWidget {
  const _LightScope({required this.state, required super.child});

  final HyperLightState state;

  @override
  bool updateShouldNotify(_LightScope old) => state != old.state;
}
