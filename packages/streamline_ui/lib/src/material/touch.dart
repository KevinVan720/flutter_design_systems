// The live state a Streamline part paints from. Internal.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Where a mouse is over a component and how far its reflection has faded in, 0
/// to 1: in within 80 ms, out within 150 ms, at once with Reduce Motion. Only a
/// mouse shows it, not a finger.
class Touch extends ChangeNotifier {
  /// The mouse over a component that ticks on [vsync].
  Touch(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;

  /// Where the pointer is, in the component's coordinates.
  Offset pos = Offset.zero;

  /// How far the reflection has faded in.
  double hover = 0;

  /// Whether the reflection comes and goes at once, for Reduce Motion.
  bool still = false;

  /// The component this one lies on, as a field under its button. It shows no
  /// reflection while the pointer is over this one, so there is only ever one.
  Touch? behind;

  bool _inside = false;
  int _covers = 0;
  Duration? _last;

  bool get _shown => _inside && _covers == 0;

  void _cover(int by) {
    _covers += by;
    if (_inside) _kick();
  }

  /// The pointer came over the component.
  void enter(PointerEvent e) {
    if (e.kind != PointerDeviceKind.mouse) return;
    aim(e.localPosition);
  }

  /// The pointer moved over the component.
  void move(PointerEvent e) {
    if (!_inside) return;
    aim(e.localPosition);
  }

  /// The pointer left the component.
  void exit(PointerEvent e) => leave();

  /// Shows the reflection at [local], in the component's coordinates: a mouse
  /// is over it, or over the control round it.
  void aim(Offset local) {
    pos = local;
    if (_inside) {
      notifyListeners();
      return;
    }
    _inside = true;
    behind?._cover(1);
    _kick();
  }

  /// The mouse left the component and the control round it.
  void leave() {
    if (!_inside) return;
    _inside = false;
    behind?._cover(-1);
    _kick();
  }

  void _kick() {
    if (still) {
      _ticker.stop();
      hover = _shown ? 1 : 0;
      notifyListeners();
      return;
    }
    if (!_ticker.isActive) {
      _last = null;
      _ticker.start();
    }
  }

  void _tick(Duration now) {
    final dt = _last == null ? 1 / 60 : (now - _last!).inMicroseconds / 1e6;
    _last = now;
    hover = _shown
        ? math.min(1.0, hover + dt / 0.08)
        : math.max(0.0, hover - dt / 0.15);
    if (hover == (_shown ? 1.0 : 0.0)) _ticker.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    if (_inside) behind?._cover(-1);
    _ticker.dispose();
    super.dispose();
  }
}

/// The state a painter reads, each value animated from 0 to 1.
@immutable
class PV {
  /// A state with the given values.
  const PV({
    this.press = 0,
    this.focus = 0,
    this.on = 0,
    this.enabled = true,
    this.touch,
  });

  /// How far it is pressed, by a pointer or the keyboard.
  final double press;

  /// How far the focus light is on.
  final double focus;

  /// How far it is on or chosen.
  final double on;

  /// Whether it can be used.
  final bool enabled;

  /// The mouse over it, for its reflection; null when it has none.
  final Touch? touch;

  /// Nothing pressed, focused or on.
  static const rest = PV();
}
