/// A ruler and a dial picker, headless: a value picked on a scrolling scale
/// of ticks or round an arc, its keys and screen reader a slider's
/// ([RawValueHandle]).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'chart_scale.dart' show RawLinearScale, RawScaleTick;
import 'form_field.dart' show RawInputDecorator;
import 'gauge.dart' show RawGauge;
import 'haptics.dart';
import 'internal/drags.dart';
import 'localizations.dart';
import 'motion.dart';
import 'value_handle.dart';

/// A tick of a [RawRulerPicker], as its tick builder draws it.
///
/// {@category Forms & fields}
@immutable
class RawRulerTickDetails {
  /// A tick's details; the ruler makes them.
  const RawRulerTickDetails({
    required this.value,
    required this.isMajor,
    required this.label,
    required this.distance,
    required this.isSelected,
  });

  /// The value the tick stands for.
  final double value;

  /// Whether it is a major tick, every [RawRulerPicker.majorEvery] steps from
  /// [RawRulerPicker.min]: a longer line, labelled.
  final bool isMajor;

  /// The value written ([RawRulerPicker.format]).
  final String label;

  /// How far it stands from the picked value, in logical pixels along the
  /// scale (0 under the indicator): a builder fades the far ticks by it.
  final double distance;

  /// Whether it is the picked value.
  final bool isSelected;
}

/// A [RawRulerPicker] as its builder draws the frame round the scale.
///
/// {@category Forms & fields}
@immutable
class RawRulerDetails {
  /// A ruler's details; the ruler makes them.
  const RawRulerDetails({
    required this.value,
    required this.min,
    required this.max,
    required this.label,
    required this.axis,
    required this.states,
  });

  /// The picked value.
  final double value;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The picked value written ([RawRulerPicker.format]).
  final String label;

  /// Which way the scale runs.
  final Axis axis;

  /// Its states: focused while the keyboard is on it (shown after a key),
  /// hovered, dragged while a pointer moves the scale, disabled without
  /// [RawRulerPicker.onChanged], error inside a field in error.
  final Set<WidgetState> states;
}

/// Draws a tick of a [RawRulerPicker].
///
/// {@category Forms & fields}
typedef RawRulerTickBuilder = Widget Function(
  BuildContext context,
  RawRulerTickDetails tick,
);

/// Draws the frame round a [RawRulerPicker]'s scale: the indicator over its
/// middle, the value, the edges' fade.
///
/// {@category Forms & fields}
typedef RawRulerBuilder = Widget Function(
  BuildContext context,
  RawRulerDetails details,
  Widget scale,
);

String _defaultFormat(double v, RawWidgetsLocalizations l) =>
    l.formatDecimal(v);

double _snap(double v, double min, double max, double step) {
  final steps = ((v - min) / step).round();
  return min + steps.clamp(0, _lastStep(min, max, step)) * step;
}

// How many whole steps fit between [min] and [max]: the last value, as a
// browser's range input has it (90 in steps of 30 up to 100).
int _lastStep(double min, double max, double step) =>
    ((max - min) / step + 1e-6).floor();

// A key's or a screen reader's move from [value] to [to], on the last step on
// the way.
double _stepTowards(
  double to,
  double value,
  double min,
  double max,
  double step,
) {
  if (to == value) return value;
  final steps = (to - min) / step;
  return to > value
      ? math.max(
          value,
          _snap(min + (steps + 1e-6).floor() * step, min, max, step),
        )
      : math.min(
          value,
          _snap(min + (steps - 1e-6).ceil() * step, min, max, step),
        );
}

/// A value picked on a scale of ticks that scrolls under a fixed indicator:
/// an age, a weight, a portion, a tempo, a temperature.
///
/// ## Anatomy
///
/// The scale runs along [axis] with a tick every [step], [spacing] apart,
/// a major tick (labelled) every [majorEvery] steps; [tickBuilder] draws
/// each tick in view. The picked value stands in the middle; [builder]
/// draws the frame round the scale: the indicator, the value written large,
/// a fade at the ends.
///
/// ## Behaviour
///
/// - A drag moves the scale with the pointer; letting go flings it on and
///   it settles on a step. A mouse wheel or a trackpad moves it too.
///   Each step crossed plays [RawHaptics.selectionChanged] when
///   [enableFeedback].
/// - Along a horizontal scale the values grow towards the reading end (to
///   the left right to left); along a vertical one, upwards.
/// - The keyboard works it as a slider ([RawValueHandle]): the arrows a step (Right
///   and Up raise it; Left in right to left), Page Up and Page Down a major
///   step, Home and End the ends. A key's change glides the scale there;
///   under Reduce Motion it moves without overshoot.
/// - Inside a field in error ([RawInputDecorator.isErrorOf]) it carries
///   [WidgetState.error] and reads as invalid.
///
/// ## Screen reader
///
/// A slider: [semanticLabel], the value as [format] writes it, and the
/// values increase and decrease reach.
///
/// No Material part matches; it follows a slider's behaviour (Material's
/// `Slider`, WAI-ARIA's slider) on the scrolling scale of iOS's and Wear
/// OS's ruler pickers.
///
/// ```dart
/// RawRulerPicker(
///   value: 72,
///   min: 30,
///   max: 200,
///   onChanged: (kg) {},
///   semanticLabel: 'Weight',
///   tickBuilder: (context, tick) => Container(
///     width: 1,
///     height: tick.isMajor ? 24 : 12,
///     color: const Color(0xFF000000),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawRulerPicker extends StatefulWidget {
  /// A ruler picking [value] between [min] and [max].
  const RawRulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.tickBuilder,
    this.builder,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.majorEvery = 10,
    this.spacing = 12,
    this.axis = Axis.horizontal,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.enableFeedback = true,
    this.motion,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max, 'min is below max'),
       assert(step > 0),
       assert(majorEvery > 0),
       assert(spacing > 0);

  /// The picked value, between [min] and [max].
  final double value;

  /// Called with each new value: a step crossed while the scale moves, a
  /// key, a screen reader's increase or decrease.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<double>? onChanged;

  /// Draws each tick in view.
  final RawRulerTickBuilder tickBuilder;

  /// Draws the frame round the scale; null: the scale alone.
  final RawRulerBuilder? builder;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The values it settles on: every [step] from [min].
  final double step;

  /// How many steps from one major tick to the next.
  final int majorEvery;

  /// The room between two ticks, in logical pixels.
  final double spacing;

  /// Which way the scale runs.
  final Axis axis;

  /// Writes a value for the ticks, the frame and a screen reader; null: the
  /// reader's numbers. The unit is the app's ("72 kg").
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// What a screen reader calls it ("Weight").
  final String? semanticLabel;

  /// Called as a drag or a key starts changing the value.
  final ValueChanged<double>? onChangeStart;

  /// Called once the value has settled after a drag, a fling, the wheel or
  /// a key.
  final ValueChanged<double>? onChangeEnd;

  /// Whether each step crossed while the scale moves plays a haptic. True
  /// by default.
  final bool enableFeedback;

  /// How the scale glides to a key's value and settles after a fling; null:
  /// a critically damped spring (ζ 1, k 500).
  final RawMotion? motion;

  /// The node through which it takes the keyboard focus.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<RawRulerPicker> createState() => _RawRulerPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<RawRulerTickBuilder>.has('tickBuilder', tickBuilder),
      )
      ..add(ObjectFlagProperty<RawRulerBuilder>.has('builder', builder))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(IntProperty('majorEvery', majorEvery, defaultValue: 10))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 12.0))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(
        ObjectFlagProperty<
          String Function(double, RawWidgetsLocalizations)
        >.has('format', format),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        FlagProperty(
          'enableFeedback',
          value: enableFeedback,
          ifFalse: 'no haptics',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawRulerPickerState extends State<RawRulerPicker>
    with SingleTickerProviderStateMixin {
  // Where the scale stands: the distance in pixels from min to the value
  // under the indicator, along the way the values grow.
  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: _positionOf(widget.value),
  )..addListener(_moved);
  // The value last sent (or given), so a step crossed is sent once.
  late double _sent = widget.value;
  bool _dragging = false;
  // A drag, a fling or the wheel is moving the scale.
  bool _moving = false;
  Timer? _wheelSettle;

  double _positionOf(double v) =>
      (v.clamp(widget.min, widget.max) - widget.min) /
      widget.step *
      widget.spacing;

  double get _limit =>
      _lastStep(widget.min, widget.max, widget.step) * widget.spacing;

  double _valueAt(double position) => _snap(
    widget.min + position / widget.spacing * widget.step,
    widget.min,
    widget.max,
    widget.step,
  );

  bool get _enabled => widget.onChanged != null;

  SpringDescription get _spring => RawMotionPolicy.of(context).springOf(
    widget.motion ?? const RawMotion.spring(dampingRatio: 1, stiffness: 500),
  );

  @override
  void didUpdateWidget(RawRulerPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_moving && !_enabled) {
      // Nothing moves it any more, a finger still on it neither.
      _wheelSettle?.cancel();
      _position.stop();
      _moving = _dragging = false;
    }
    final scale = widget.spacing / widget.step;
    final last = oldWidget.spacing / oldWidget.step;
    if (_moving) {
      if (scale != last) _position.value *= scale / last;
      return;
    }
    if (scale != last || widget.min != oldWidget.min) {
      // Another scale: the same value stands under the indicator.
      _sent = widget.value;
      _position.value = _positionOf(widget.value);
      return;
    }
    _glide();
  }

  // To the app's value: a key's, or its own.
  void _glide() {
    final target = _positionOf(widget.value);
    if ((target - _position.value).abs() < 1e-6) return;
    _sent = widget.value;
    unawaited(_position.springTo(target, _spring, velocity: 0));
  }

  @override
  void dispose() {
    _wheelSettle?.cancel();
    _position.dispose();
    super.dispose();
  }

  void _moved() {
    setState(() {});
    if (!_moving) return;
    final v = _valueAt(_position.value);
    if (v == _sent) return;
    _sent = v;
    if (widget.enableFeedback) RawHaptics.of(context).selectionChanged?.call();
    widget.onChanged?.call(v);
  }

  // The sign that turns a pointer's move along the axis into the way the
  // values grow: the scale follows the pointer.
  double get _sign {
    if (widget.axis == Axis.vertical) return 1;
    return Directionality.of(context) == TextDirection.rtl ? 1 : -1;
  }

  double _along(Offset delta) =>
      widget.axis == Axis.horizontal ? delta.dx : delta.dy;

  void _start() {
    _wheelSettle?.cancel();
    _position.stop();
    if (!_moving) widget.onChangeStart?.call(_sent);
    _moving = true;
  }

  void _moveBy(double pixels) {
    _position.value = (_position.value + pixels).clamp(0.0, _limit);
  }

  Future<void> _settle(double velocity) async {
    final from = _position.value;
    final coast = FrictionSimulation(0.135, from, velocity).finalX;
    final target = _positionOf(_valueAt(coast.clamp(0.0, _limit)));
    const end = 10.0;
    if ((target - from) * velocity > 0 &&
        velocity.abs() > 5 * end &&
        !RawMotionPolicy.of(context).reduceMotion) {
      // Slower all the way until it stands on the step, as Flutter's wheel.
      await _position.animateWith(
        FrictionSimulation.through(from, target, velocity, velocity.sign * end),
      );
      if (!mounted) return;
      _position.value = target;
    } else {
      await _position.springTo(target, _spring, velocity: velocity);
      if (!mounted) return;
    }
    _moving = false;
    widget.onChangeEnd?.call(_sent);
    // Where the app did not take the value, back to its own.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_moving) _glide();
    });
  }

  void _onDragStart(DragStartDetails _) {
    if (!_enabled) return;
    _start();
    setState(() => _dragging = true);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_moving) return;
    _moveBy(_sign * _along(details.delta));
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_moving) return;
    setState(() => _dragging = false);
    unawaited(_settle(_sign * _along(details.velocity.pixelsPerSecond)));
  }

  // Whether a wheel over it has a page to scroll.
  bool get _pageScrolls {
    final page = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    return page != null &&
        page.hasContentDimensions &&
        page.maxScrollExtent > page.minScrollExtent;
  }

  void _onWheel(PointerSignalEvent event) {
    if (!_enabled || event is! PointerScrollEvent) return;
    final delta = event.scrollDelta;
    // A wheel's turn down (or a trackpad's swipe towards the reading start)
    // raises the value, as it scrolls a list on.
    final double pixels;
    if (widget.axis == Axis.vertical) {
      pixels = -delta.dy;
    } else if (delta.dx.abs() > delta.dy.abs()) {
      pixels = -_sign * delta.dx;
    } else if (HardwareKeyboard.instance.isShiftPressed || !_pageScrolls) {
      pixels = delta.dy;
    } else {
      // The page's, as over Flutter's horizontal lists.
      return;
    }
    // At its end the turn is the page's too.
    if ((_position.value + pixels).clamp(0.0, _limit) == _position.value) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      _start();
      _moveBy(pixels);
      _wheelSettle?.cancel();
      _wheelSettle = Timer(const Duration(milliseconds: 120), () {
        if (mounted) unawaited(_settle(0));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    String write(double v) => (widget.format ?? _defaultFormat)(v, l);
    final horizontal = widget.axis == Axis.horizontal;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final position = _position.value;
    final shown = _valueAt(position);
    Widget scale(Size size) {
      final half = (horizontal ? size.width : size.height) / 2;
      final slot = widget.spacing * widget.majorEvery;
      final first = math.max(
        0,
        ((position - half - slot) / widget.spacing).floor(),
      );
      final last = math.min(
        _lastStep(widget.min, widget.max, widget.step),
        ((position + half + slot) / widget.spacing).ceil(),
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = first; i <= last; i++)
            if ((i * widget.spacing - position, widget.min + i * widget.step)
                case (final distance, final v))
              Positioned(
                // A tick is itself wherever the scale stands.
                key: ValueKey<int>(i),
                left: horizontal
                    ? half + (rtl ? -distance : distance) - slot / 2
                    : 0,
                right: horizontal ? null : 0,
                top: horizontal ? 0 : half - distance - slot / 2,
                bottom: horizontal ? 0 : null,
                width: horizontal ? slot : null,
                height: horizontal ? null : slot,
                child: Center(
                  child: widget.tickBuilder(
                    context,
                    RawRulerTickDetails(
                      value: v,
                      isMajor: i % widget.majorEvery == 0,
                      label: write(v),
                      distance: distance,
                      isSelected: (v - shown).abs() < widget.step / 2,
                    ),
                  ),
                ),
              ),
        ],
      );
    }

    final track = ClipRect(
      child: CustomPaint(
        painter: const _FootLine(),
        child: LayoutBuilder(
          builder: (context, constraints) => scale(constraints.biggest),
        ),
      ),
    );
    // The pointer moves the scale anywhere on the picker, over the frame's
    // indicator and label too.
    Widget gestures(Widget child) => Listener(
      onPointerSignal: _onWheel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: horizontal ? _onDragStart : null,
        onHorizontalDragUpdate: horizontal ? _onDragUpdate : null,
        onHorizontalDragEnd: horizontal ? _onDragEnd : null,
        onVerticalDragStart: horizontal ? null : _onDragStart,
        onVerticalDragUpdate: horizontal ? null : _onDragUpdate,
        onVerticalDragEnd: horizontal ? null : _onDragEnd,
        child: ExcludeSemantics(child: child),
      ),
    );
    // The picker plays its own steps (a fling's and the wheel's too), so the
    // handle's are silenced; below it the app's table is back.
    final haptics = RawHaptics.of(context);
    return RawHapticsScope(
      haptics: const RawHaptics.silent(),
      child: RawValueHandle(
        value: widget.value.clamp(widget.min, widget.max),
        onChanged: widget.onChanged,
        min: widget.min,
        max: widget.max,
        step: widget.step,
        clampValue: (to) => _stepTowards(
          to,
          widget.value.clamp(widget.min, widget.max),
          widget.min,
          widget.max,
          widget.step,
        ),
        pageStep: widget.step * widget.majorEvery,
        axis: widget.axis,
        dragging: _dragging,
        onChangeStart: widget.onChangeStart,
        onChangeEnd: widget.onChangeEnd,
        semanticLabel: widget.semanticLabel,
        semanticFormatterCallback: write,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: _enabled
            ? (_dragging
                  ? SystemMouseCursors.grabbing
                  : SystemMouseCursors.grab)
            : SystemMouseCursors.basic,
        minimumSize: Size.zero,
        builder: (context, states) {
          final frame = widget.builder;
          return RawHapticsScope(
            haptics: haptics,
            child: gestures(
              frame == null
                  ? track
                  : frame(
                      context,
                      RawRulerDetails(
                        value: shown,
                        min: widget.min,
                        max: widget.max,
                        label: write(shown),
                        axis: widget.axis,
                        states: states,
                      ),
                      track,
                    ),
            ),
          );
        },
      ),
    );
  }
}

// Nothing to see, along the foot of the scale. Most frames fade the scale out
// with a mask, and in a browser a masked layer ends where its lowest words are
// measured to end, a pixel above where they are drawn: a "g" lost its foot. A
// gradient, as the browser's engine leaves a clear colour out.
class _FootLine extends CustomPainter {
  const _FootLine();

  @override
  void paint(Canvas canvas, Size size) {
    const clear = Color(0x00000000);
    final line = Rect.fromLTWH(0, size.height - 1, size.width, 1);
    canvas.drawRect(
      line,
      Paint()
        ..shader = const LinearGradient(colors: [clear, clear])
            .createShader(line),
    );
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_FootLine oldDelegate) => false;
}

/// A [RawDialPicker] as its builder draws it. Angles are in radians as a
/// [Canvas] takes them: 0 at three o'clock, growing clockwise.
///
/// {@category Forms & fields}
@immutable
class RawDialDetails {
  /// A dial's details; the dial makes them.
  const RawDialDetails({
    required this.value,
    required this.min,
    required this.max,
    required this.startAngle,
    required this.sweepAngle,
    required this.ticks,
    required this.label,
    required this.states,
  });

  /// The picked value.
  final double value;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// Where the arc starts: [min].
  final double startAngle;

  /// How far the arc runs to [max]: positive clockwise, negative the other
  /// way (mirrored right to left).
  final double sweepAngle;

  /// The scale's ticks, each at its angle ([RawScaleTick.position]) and
  /// labelled.
  final List<RawScaleTick> ticks;

  /// The value written ([RawDialPicker.format]).
  final String label;

  /// Its states, as a [RawRulerDetails]': focused, hovered, dragged,
  /// disabled, error.
  final Set<WidgetState> states;

  /// The angle of [v] on the arc, held between the ends.
  double angleOf(double v) =>
      startAngle + sweepAngle * ((v.clamp(min, max) - min) / (max - min));

  /// The angle of the value: where the knob's mark points.
  double get valueAngle => angleOf(value);
}

/// Draws a [RawDialPicker].
///
/// {@category Forms & fields}
typedef RawDialBuilder = Widget Function(
  BuildContext context,
  RawDialDetails details,
);

/// A value picked round an arc: a thermostat, a volume knob, a timer. The
/// same picking as a [RawRulerPicker] on a dial: a pointer turns it round
/// its centre, settling on a [step]; the keyboard and the screen reader
/// work it as a slider.
///
/// [builder] draws the dial from the [RawDialDetails] (angles as a
/// [RawGauge]'s). A press or drag anywhere on it points the value at the
/// pointer's angle; past either end of the arc it holds the nearer end.
/// Each step crossed plays [RawHaptics.selectionChanged] when
/// [enableFeedback]. With [matchTextDirection] (the default) the arc runs
/// from the reading start, the other way right to left.
///
/// ```dart
/// RawDialPicker(
///   value: 21,
///   min: 10,
///   max: 30,
///   step: 0.5,
///   onChanged: (celsius) {},
///   semanticLabel: 'Temperature',
///   builder: (context, dial) => SizedBox.square(
///     dimension: 160,
///     child: Center(child: Text(dial.label)),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawDialPicker extends StatefulWidget {
  /// A dial picking [value] between [min] and [max].
  const RawDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.builder,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.pageStep,
    this.startAngle = 3 * math.pi / 4,
    this.sweepAngle = 3 * math.pi / 2,
    this.matchTextDirection = true,
    this.tickCount = 5,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.enableFeedback = true,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max, 'min is below max'),
       assert(step > 0);

  /// The picked value, between [min] and [max].
  final double value;

  /// Called with each new value.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<double>? onChanged;

  /// Draws the dial.
  final RawDialBuilder builder;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The values it settles on: every [step] from [min].
  final double step;

  /// A page key's change; null: a tenth of the range, at least a [step].
  final double? pageStep;

  /// Where the arc starts, in radians from three o'clock, clockwise, as
  /// drawn left to right. Defaults to the lower left (135°).
  final double startAngle;

  /// How far the arc runs, clockwise as drawn left to right. Defaults to
  /// three quarters of a turn.
  final double sweepAngle;

  /// Whether the arc runs from the reading start, mirrored right to left.
  final bool matchTextDirection;

  /// About how many ticks the scale has.
  final int tickCount;

  /// Writes a value for the ticks, the label and a screen reader; null: the
  /// reader's numbers.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called as a drag or a key starts changing the value.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends, or after a key changed the value.
  final ValueChanged<double>? onChangeEnd;

  /// Whether each step crossed while dragged plays a haptic. True by
  /// default.
  final bool enableFeedback;

  /// The node through which it takes the keyboard focus.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<RawDialPicker> createState() => _RawDialPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(ObjectFlagProperty<RawDialBuilder>.has('builder', builder))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(
        DoubleProperty('startAngle', startAngle, defaultValue: 3 * math.pi / 4),
      )
      ..add(
        DoubleProperty('sweepAngle', sweepAngle, defaultValue: 3 * math.pi / 2),
      )
      ..add(
        FlagProperty(
          'matchTextDirection',
          value: matchTextDirection,
          ifFalse: 'same arc right to left',
          defaultValue: true,
        ),
      )
      ..add(IntProperty('tickCount', tickCount, defaultValue: 5))
      ..add(
        ObjectFlagProperty<
          String Function(double, RawWidgetsLocalizations)
        >.has('format', format),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        FlagProperty(
          'enableFeedback',
          value: enableFeedback,
          ifFalse: 'no haptics',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawDialPickerState extends State<RawDialPicker> {
  bool _dragging = false;
  // A tap was given up: over, unless a drag goes on from it.
  bool _tapGone = false;
  late double _sent = widget.value;
  // How far round from the arc's start the pointer is, the way the arc runs:
  // less than nothing before the start, more than the arc past its end.
  double? _along;

  bool get _enabled => widget.onChanged != null;

  (double, double) _arc() {
    final mirrored =
        widget.matchTextDirection &&
        Directionality.of(context) == TextDirection.rtl;
    return mirrored
        ? (math.pi - widget.startAngle, -widget.sweepAngle)
        : (widget.startAngle, widget.sweepAngle);
  }

  // The value the pointer at [local] points at, in a box of [size].
  double _valueAt(Offset local, Size size) {
    final (start, sweep) = _arc();
    final spoke = local - size.center(Offset.zero);
    const turn = 2 * math.pi;
    final at = ((spoke.direction - start) * sweep.sign) % turn;
    final reach = sweep.abs();
    final last = _along;
    double along;
    if (last == null ||
        reach >= turn ||
        spoke.distance < size.shortestSide / 8) {
      // Past the arc: the nearer end.
      along = at <= reach || at - reach < turn - at ? at : at - turn;
    } else {
      // On from where it was. An end holds it until it turns back: through the
      // gap it does not get to the other one.
      along = last + (at - last + math.pi) % turn - math.pi;
      if (along > turn + reach) along -= turn;
      if (along < -turn) along += turn;
    }
    _along = along;
    return _snap(
      widget.min + (along / reach).clamp(0, 1) * (widget.max - widget.min),
      widget.min,
      widget.max,
      widget.step,
    );
  }

  void _point(Offset local) {
    final box = context.findRenderObject()! as RenderBox;
    final v = _valueAt(local, box.size);
    if (v == _sent) return;
    _sent = v;
    if (widget.enableFeedback) RawHaptics.of(context).selectionChanged?.call();
    widget.onChanged?.call(v);
  }

  // A press, or a drag that starts without one or goes on from it.
  void _hold(Offset local) {
    _tapGone = false;
    if (!_dragging) {
      _along = null;
      widget.onChangeStart?.call(widget.value.clamp(widget.min, widget.max));
      setState(() => _dragging = true);
    }
    _point(local);
  }

  void _letGo() {
    _tapGone = false;
    if (!_dragging) return;
    setState(() => _dragging = false);
    widget.onChangeEnd?.call(_sent);
  }

  void _tapCancelled() {
    _tapGone = true;
    scheduleMicrotask(() {
      if (mounted && _tapGone) _letGo();
    });
  }

  @override
  void didUpdateWidget(RawDialPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Nobody holds what is disabled, a finger still on it neither.
    if (!_enabled) _dragging = false;
    if (!_dragging) _sent = widget.value;
  }

  // A press points where it is, as on a slider. A drag round the ring is the
  // dial's; any other is the page's, where it scrolls.
  Map<Type, GestureRecognizerFactory> _gestures(BuildContext context) {
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    return {
      TapGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            () => TapGestureRecognizer(debugOwner: this),
            (tap) => tap
              ..onTapDown = ((details) => _hold(details.localPosition))
              ..onTapUp = ((_) => _letGo())
              ..onTapCancel = _tapCancelled
              ..gestureSettings = settings,
          ),
      RingPanRecognizer:
          GestureRecognizerFactoryWithHandlers<RingPanRecognizer>(
            () => RingPanRecognizer(debugOwner: this),
            (drag) => drag
              ..onDown = ((_) => drag.size =
                  (this.context.findRenderObject()! as RenderBox).size)
              ..onStart = ((details) => _hold(details.localPosition))
              ..onUpdate = ((details) => _point(details.localPosition))
              ..onEnd = ((_) => _letGo())
              ..onCancel = _letGo
              ..gestureSettings = settings,
          ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    String write(double v) => (widget.format ?? _defaultFormat)(v, l);
    final (start, sweep) = _arc();
    final scale = RawLinearScale(
      min: widget.min,
      max: widget.max,
      start: start,
      end: start + sweep,
    );
    final ticks = [
      for (final t in scale.ticks(l, count: widget.tickCount))
        RawScaleTick(
          value: t.value,
          position: t.position,
          label: write(t.value),
          fractionDigits: t.fractionDigits,
        ),
    ];
    final value = widget.value.clamp(widget.min, widget.max);
    // The dial plays its own steps; the handle's are silenced.
    final haptics = RawHaptics.of(context);
    return RawHapticsScope(
      haptics: const RawHaptics.silent(),
      child: RawValueHandle(
        value: value,
        onChanged: widget.onChanged,
        min: widget.min,
        max: widget.max,
        step: widget.step,
        clampValue: (to) =>
            _stepTowards(to, value, widget.min, widget.max, widget.step),
        pageStep: widget.pageStep,
        dragging: _dragging,
        onChangeStart: widget.onChangeStart,
        onChangeEnd: widget.onChangeEnd,
        semanticLabel: widget.semanticLabel,
        semanticFormatterCallback: write,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        minimumSize: Size.zero,
        builder: (context, states) => RawHapticsScope(
          haptics: haptics,
          child: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            gestures: _enabled ? _gestures(context) : const {},
            child: ExcludeSemantics(
              child: widget.builder(
                context,
                RawDialDetails(
                  value: value,
                  min: widget.min,
                  max: widget.max,
                  startAngle: start,
                  sweepAngle: sweep,
                  ticks: ticks,
                  label: write(value),
                  states: states,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
