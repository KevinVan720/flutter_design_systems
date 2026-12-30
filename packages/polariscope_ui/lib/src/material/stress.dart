import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../theme/motion.dart';

/// How strong a press is.
const double kPolariscopePress = 1.25;

/// How much of the focus tint is on the row that Enter chooses before the
/// keyboard focus has moved there.
const double kPolariscopeMark = 0.45;

/// How strong the effect of a mouse is that is only over a component.
const double kPolariscopeHover = 0.15;

/// A press at one point of the plastic.
///
/// How many colours it shows depends on [PolariscopeEffects.orders].
@immutable
class PolariscopeLoad {
  /// A press at [position].
  const PolariscopeLoad(
    this.position,
    this.force,
    this.core, {
    this.tip = false,
  });

  /// Where it is, in the component's coordinates.
  final Offset position;

  /// How strong it is; 1 is a full press.
  final double force;

  /// How far it spreads, in logical pixels.
  final double core;

  /// Whether it comes from a pointer. It then has a clear edge and gets smaller
  /// when the pointer leaves, not fainter.
  final bool tip;

  /// The same press, moved by [offset].
  PolariscopeLoad shift(Offset offset) =>
      PolariscopeLoad(position + offset, force, core, tip: tip);

  /// How much of the press is felt under [box], from 0 to 1.
  double pressUnder(Rect box) {
    final hard =
        ((force.abs() - kPolariscopeHover) /
                (kPolariscopePress - kPolariscopeHover))
            .clamp(0.0, 1.0) *
        (tip ? (core / 6).clamp(0.0, 1.0) : 1.0);
    if (hard == 0) return 0;
    final away = Offset(
      math.max(0, math.max(box.left - position.dx, position.dx - box.right)),
      math.max(0, math.max(box.top - position.dy, position.dy - box.bottom)),
    ).distance;
    final t = ((away / core.abs() - 2) / 3).clamp(0.0, 1.0);
    return hard * (1 - t * t * (3 - 2 * t));
  }

  @override
  bool operator ==(Object other) =>
      other is PolariscopeLoad &&
      other.position == position &&
      other.force == force &&
      other.core == core &&
      other.tip == tip;

  @override
  int get hashCode => Object.hash(position, force, core, tip);

  @override
  String toString() =>
      'PolariscopeLoad(${position.dx.toStringAsFixed(1)}, '
      '${position.dy.toStringAsFixed(1)}, ${force.toStringAsFixed(2)})';
}

class _Live {
  _Live(this.position, double core, this.target, this.tip)
    : coreTarget = core,
      core = tip ? 0.0 : core,
      force = tip ? target : 0.0;

  Offset position;

  /// How far it spreads now.
  double core;
  double coreTarget;
  bool tip;
  double force;
  double target;
}

/// The presses on a component and its focus tint, as they change over time.
///
/// Nothing runs while nothing moves. With [reduceMotion] every change is
/// immediate.
class PolariscopeStress extends ChangeNotifier {
  /// Creates it with the ticker of [vsync].
  PolariscopeStress({required TickerProvider vsync}) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  final Map<Object, _Live> _loads = <Object, _Live>{};
  Duration _last = Duration.zero;
  double _focus = 0;
  double _focusTarget = 0;
  Rect? _focusBox;

  /// How fast a press comes and goes.
  PolariscopeMotion motion = const PolariscopeMotion();

  // The rise's and the relaxation's time constants, in milliseconds: a load
  // is nearly there after two or three of them.
  double get _riseMs => math.max(0.01, motion.press.inMicroseconds * 0.00045);
  double get _relaxMs =>
      math.max(0.01, motion.release.inMicroseconds * 0.00034);

  /// How fast the focus tint moves, in milliseconds.
  static const double focusMs = 60;

  /// Whether changes happen at once.
  bool get reduceMotion => _reduceMotion;
  bool _reduceMotion = false;
  set reduceMotion(bool value) {
    if (value == _reduceMotion) return;
    _reduceMotion = value;
    if (value) _settle();
  }

  /// The presses now, the strongest first.
  List<PolariscopeLoad> get loads {
    final out = <PolariscopeLoad>[
      for (final l in _loads.values)
        if (l.force > 0.004 && (!l.tip || l.core >= 0.6))
          PolariscopeLoad(l.position, l.force, l.core, tip: l.tip),
    ]..sort((a, b) => b.force.compareTo(a.force));
    return out;
  }

  /// How far the strongest press or the focus tint has come in, from 0 to 1.
  double get presence {
    var most = _focus;
    for (final l in _loads.values) {
      most = math.max(
        most,
        l.tip
            ? l.core / math.max(l.coreTarget, 0.6)
            : l.force / kPolariscopeHover,
      );
    }
    return most.clamp(0.0, 1.0);
  }

  /// How far the focus tint has come in, from 0 to 1.
  double get focus => _focus;

  /// The area of the item with the focus; null for the whole component.
  Rect? get focusBox => _focusBox;

  /// Whether the focused item has a printed background, so that its text isn't
  /// on the clear plastic.
  bool get focusInked => _focusInked;
  bool _focusInked = false;
  set focusInked(bool value) {
    if (value == _focusInked) return;
    _focusInked = value;
    notifyListeners();
  }

  /// Whether something still moves.
  bool get isMoving => _ticker.isActive;

  /// Starts the press [id] at [position], or changes it, up to the strength
  /// [force].
  void press(
    Object id,
    Offset position, {
    required double force,
    required double core,
    bool tip = false,
  }) {
    final live = _loads[id];
    if (live == null) {
      _loads[id] = _Live(position, core, force, tip);
    } else {
      if (live.tip != tip || !tip) live.core = core;
      live
        ..position = position
        ..coreTarget = core
        ..tip = tip
        ..target = force;
    }
    _changed();
  }

  /// Moves the press [id] to [position].
  void move(Object id, Offset position) {
    final live = _loads[id];
    if (live == null || live.position == position) return;
    live.position = position;
    notifyListeners();
  }

  /// Moves the press [id] to [position] without telling the listeners, while
  /// painting.
  void place(Object id, Offset position) {
    _loads[id]?.position = position;
  }

  /// Called just before the presses are painted, so that they can be moved to
  /// where the pointer is.
  VoidCallback? beforePaint;

  /// Ends the press [id].
  void release(Object id) {
    final live = _loads[id];
    if (live == null || live.target == 0) return;
    live.target = 0;
    _changed();
  }

  /// Ends every press.
  void releaseAll() {
    var any = false;
    for (final l in _loads.values) {
      if (l.target != 0) {
        l.target = 0;
        any = true;
      }
    }
    if (any) _changed();
  }

  /// Whether the press [id] is still held.
  bool holds(Object id) => (_loads[id]?.target ?? 0) > 0;

  /// Shows the focus tint over [box], or over the whole component when null; or
  /// hides it. [share] is how much of it shows.
  void setFocus(bool on, {Rect? box, double share = 1}) {
    final target = on ? share : 0.0;
    final boxChanged = on && box != _focusBox;
    if (on) _focusBox = box;
    if (target == _focusTarget && !boxChanged) return;
    _focusTarget = target;
    _changed();
  }

  void _changed() {
    if (_reduceMotion) {
      _settle();
      return;
    }
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
    notifyListeners();
  }

  void _settle() {
    _loads.removeWhere((_, l) => l.target == 0);
    for (final l in _loads.values) {
      l.force = l.target;
      l.core = l.coreTarget;
    }
    _focus = _focusTarget;
    if (_focus == 0) _focusBox = null;
    if (_ticker.isActive) _ticker.stop();
    notifyListeners();
  }

  void _tick(Duration elapsed) {
    // The first tick counts one frame, as slow as the app's animations run.
    final dt = _last == Duration.zero
        ? 16.0 / timeDilation
        : math.min(64.0, (elapsed - _last).inMicroseconds / 1000);
    _last = elapsed;
    var moving = false;
    _loads.removeWhere((_, l) {
      if (l.tip) {
        // A fingertip's field reaches out from the pointer and draws back
        // into it: it never weakens through the first order's glow. Held,
        // its force eases between a hover and a press.
        final held = l.target > 0;
        final goal = held ? l.coreTarget : 0.0;
        final nc =
            l.core +
            (goal - l.core) *
                (1 - math.exp(-dt / (goal > l.core ? _riseMs : _relaxMs)));
        if ((nc - goal).abs() > 0.05) {
          moving = true;
          l.core = nc;
        } else {
          l.core = goal;
        }
        if (held) {
          final tf = l.target > l.force ? _riseMs : _relaxMs;
          final nf = l.force + (l.target - l.force) * (1 - math.exp(-dt / tf));
          if ((nf - l.target).abs() > 0.002) {
            moving = true;
            l.force = nf;
          } else {
            l.force = l.target;
          }
        }
        return !held && l.core < 0.6;
      }
      final tau = l.target > l.force ? _riseMs : _relaxMs;
      final next = l.force + (l.target - l.force) * (1 - math.exp(-dt / tau));
      if ((next - l.target).abs() > 0.002) {
        moving = true;
        l.force = next;
      } else {
        l.force = l.target;
      }
      return l.target == 0 && l.force < 0.03;
    });
    final nf = _focus + (_focusTarget - _focus) * (1 - math.exp(-dt / focusMs));
    if ((nf - _focusTarget).abs() > 0.003) {
      moving = true;
      _focus = nf;
    } else {
      _focus = _focusTarget;
      if (_focus == 0) _focusBox = null;
    }
    if (!moving) _ticker.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
