import 'dart:ui' show PathMetric, SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show hyperAccentFace;
import 'common.dart';
import 'field.dart';

/// The face of a round box that is on or off. Not exported.
HyperFace hyperMarkFace(HyperPart part, {required bool on}) {
  final c = part.colors;
  if (on) {
    return hyperAccentFace(
      part,
      radius: 13,
      color: part.isError ? c.danger : null,
    );
  }
  return HyperFace(
    fill: part.isDisabled ? c.off.withValues(alpha: c.off.a * 0.6) : c.off,
    radius: 13,
    edge: part.isError ? c.danger : null,
    edgeWidth: part.isError ? 2 : 0,
  );
}

/// The round box of a checkbox, with its tick drawn as it comes. Not exported.
class HyperMarkBox extends StatelessWidget {
  /// The box of [part].
  const HyperMarkBox({
    super.key,
    required this.part,
    required this.on,
    this.mixed = false,
  });

  /// The checkbox.
  final HyperPart part;

  /// Whether it is on, or [mixed].
  final bool on;

  /// Whether it is neither: a bar in place of the tick.
  final bool mixed;

  @override
  Widget build(BuildContext context) => part.surface(
    hyperMarkFace(part, on: on),
    sink: 0.85,
    washes: false,
    child: SizedBox.square(
      dimension: 26,
      child: Center(
        child: HyperTick(
          shown: on,
          mixed: mixed,
          color: part.look.iconColor ?? part.onAccent,
        ),
      ),
    ),
  );
}

/// A tick that is drawn as it comes, from its short end. Not exported.
class HyperTick extends StatefulWidget {
  /// A tick in [color], [size] wide.
  const HyperTick({
    super.key,
    required this.shown,
    required this.color,
    this.mixed = false,
    this.size = 16,
    this.weight = 2,
  });

  /// Whether it is there.
  final bool shown;

  /// Whether it is a bar.
  final bool mixed;

  /// Its colour.
  final Color color;

  /// How wide it is.
  final double size;

  /// How thick its line is.
  final double weight;

  @override
  State<HyperTick> createState() => _HyperTickState();
}

class _HyperTickState extends State<HyperTick>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drawn = AnimationController(
    vsync: this,
    value: widget.shown ? 1 : 0,
  );

  @override
  void didUpdateWidget(HyperTick old) {
    super.didUpdateWidget(old);
    if (old.shown != widget.shown) {
      HyperMotion.tick.drive(
        _drawn,
        widget.shown ? 1 : 0,
        mode: RawMotionScope.of(context),
        effects: true,
      );
    }
  }

  @override
  void dispose() {
    _drawn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(widget.size),
    painter: _TickPainter(_drawn, widget),
  );
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.drawn, this.tick) : super(repaint: drawn);

  final Animation<double> drawn;
  final HyperTick tick;

  // In a box of 24, as the icons are.
  static final PathMetric _check =
      (Path()
            ..moveTo(3.5, 12.8)
            ..lineTo(9.6, 19)
            ..lineTo(20.5, 5.5))
          .computeMetrics()
          .first;
  static final PathMetric _bar =
      (Path()
            ..moveTo(4.5, 12)
            ..lineTo(19.5, 12))
          .computeMetrics()
          .first;

  @override
  void paint(Canvas canvas, Size size) {
    final t = drawn.value;
    if (t <= 0) return;
    final line = tick.mixed ? _bar : _check;
    final unit = size.width / 24;
    canvas
      ..save()
      ..scale(unit)
      ..drawPath(
        line.extractPath(0, line.length * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = tick.weight / unit
          ..color = tick.color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      tick.color != old.tick.color ||
      tick.mixed != old.tick.mixed ||
      tick.weight != old.tick.weight;
}

// A radio's mark: a tick in the accent when it is chosen, and its empty room
// when it is not.
Widget _tick(HyperPart part, {required bool on}) => part.surface(
  HyperFace(fill: part.colors.card.withValues(alpha: 0), radius: 8, lineGap: 1),
  rim: false,
  washes: false,
  child: SizedBox.square(
    dimension: 26,
    child: Center(
      child: HyperTick(
        shown: on,
        size: 22,
        color: part.isDisabled
            ? part.colors.fade(part.accent)
            : part.isError
            ? part.colors.danger
            : part.look.iconColor ?? part.accent,
      ),
    ),
  ),
);

// A box, a ring or a switch with its [label] beside it: a press on the words
// reaches it.
Widget _labelled(
  HyperPart part,
  Widget? label,
  Widget control, {
  double size = 26,
  Color? ink,
}) {
  if (label == null) return HyperPressable(child: control);
  final style = part.text(
    part.theme.textTheme.bodyStrong,
    part.ink(ink ?? part.colors.ink),
  );
  return HyperPressable(
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Beside the first line, whatever its height.
        Builder(
          builder: (context) {
            final line =
                MediaQuery.textScalerOf(context).scale(style.fontSize!) *
                style.height!;
            return ConstrainedBox(
              constraints: BoxConstraints(minHeight: line),
              child: Center(widthFactor: 1, heightFactor: 1, child: control),
            );
          },
        ),
        const SizedBox(width: 14),
        Flexible(
          child: Builder(
            builder: (context) {
              final line =
                  MediaQuery.textScalerOf(context).scale(style.fontSize!) *
                  style.height!;
              return Padding(
                padding: EdgeInsets.only(
                  top: line < size ? (size - line) / 2 : 0,
                ),
                child: HyperWords(style: style, child: label),
              );
            },
          ),
        ),
      ],
    ),
  );
}

/// A checkbox: a grey disc that takes the accent, and has its tick drawn, when
/// it is on.
///
/// With [tristate], null is a third value, drawn as a bar. In a [HyperField]
/// with an error it is red.
///
/// ```dart
/// HyperCheckbox(
///   value: done,
///   label: const Text('Send a copy to the client'),
///   onChanged: (value) => setState(() => done = value!),
/// )
/// ```
///
/// {@category Inputs}
class HyperCheckbox extends StatelessWidget {
  /// A checkbox at [value].
  const HyperCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(tristate || value != null, 'null needs tristate');

  /// Whether it is on; null for neither, with [tristate].
  final bool? value;

  /// Called with the value a press asks for; null turns it off.
  final ValueChanged<bool?>? onChanged;

  /// Whether null is a value.
  final bool tristate;

  /// Whether what it says is wrong.
  final bool isError;

  /// Words beside it, part of what is pressed.
  final Widget? label;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [HyperThemeData.checkboxStyle]: the feel, the box,
  /// the tick ([HyperStyle.iconColor]), the words and the cursor.
  final HyperStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).checkboxStyle];
    final change = onChanged;
    final on = value != false;
    return RawButton(
      role: RawButtonRole.checkbox,
      onPressed: change == null ? null : () => change(_next),
      checked: value ?? false,
      mixed: tristate && value == null,
      selected: on,
      isError: isError || RawInputDecorator.isErrorOf(context),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = HyperPart(context, layers, states);
        return _labelled(
          part,
          label,
          HyperMarkBox(part: part, on: on, mixed: value == null),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// One of a group of choices: the one chosen has a tick before it and its words
/// in the accent; the others have neither a ring nor a box.
///
/// [HyperRadioGroup] gives a whole group its arrows and its name.
///
/// {@category Inputs}
class HyperRadio<T> extends StatelessWidget {
  /// The choice [value] of a group at [groupValue].
  const HyperRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// What it stands for.
  final T value;

  /// The group's choice.
  final T? groupValue;

  /// Called with [value] on a press; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Words beside it, part of what is pressed.
  final Widget? label;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [HyperThemeData.radioStyle]: the feel, the tick
  /// ([HyperStyle.iconColor]), the words and the cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).radioStyle];
    final change = onChanged;
    final on = value == groupValue;
    return RawButton(
      role: RawButtonRole.radio,
      onPressed: change == null ? null : () => change(value),
      checked: on,
      selected: on,
      isError: RawInputDecorator.isErrorOf(context),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = HyperPart(context, layers, states);
        return _labelled(
          part,
          label,
          ink: on ? part.accent : null,
          _tick(part, on: on),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A group of choices of which one holds: [HyperRadio]s with their words,
/// one stop for the keyboard, with the arrows moving in it.
///
/// {@category Inputs}
class HyperRadioGroup<T> extends StatelessWidget {
  /// The choices [options], at [groupValue].
  const HyperRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  });

  /// The choices, in order.
  final List<T> options;

  /// The one chosen.
  final T? groupValue;

  /// Each choice's words.
  final String Function(T value) labelOf;

  /// Called with the choice made; null turns the group off.
  final ValueChanged<T>? onChanged;

  /// Draws a choice's words in place of [labelOf]'s.
  final Widget Function(BuildContext context, T value)? itemBuilder;

  /// Whether a choice can be made; all can when null.
  final bool Function(T value)? isEnabled;

  /// Down the page, or along it.
  final Axis direction;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The name for a screen reader; null uses [labelText].
  final String? semanticLabel;

  /// Each choice's look over [HyperThemeData.radioStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final group = RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) change?.call(value);
      },
      child: RawRadioGroupTraversal<T>(
        child: RawChipGroup(
          direction: direction,
          spacing: direction == Axis.vertical ? 12 : 22,
          children: [
            for (final option in options)
              _GroupRadio<T>(
                option: option,
                chosen: option == groupValue,
                enabled: change != null && (isEnabled?.call(option) ?? true),
                label:
                    itemBuilder?.call(context, option) ?? Text(labelOf(option)),
                style: style,
              ),
          ],
        ),
      ),
    );
    return hyperField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      mergeSemantics: false,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: hyperUnderName(labelText, group),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged));
  }
}

// One radio of the RadioGroup above it: the group moves the focus and the
// choice with the arrow keys.
class _GroupRadio<T> extends StatefulWidget {
  const _GroupRadio({
    required this.option,
    required this.chosen,
    required this.enabled,
    required this.label,
    required this.style,
  });

  final T option;
  final bool chosen;
  final bool enabled;
  final Widget label;
  final HyperStyle? style;

  @override
  State<_GroupRadio<T>> createState() => _GroupRadioState<T>();
}

class _GroupRadioState<T> extends State<_GroupRadio<T>> {
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, HyperTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.option,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (_) =>
              HyperPart.cursor(layers, enabled: widget.enabled) ??
              (widget.enabled
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic),
        ),
        toggleable: false,
        focusNode: _node,
        autofocus: false,
        groupRegistry: group,
        enabled: widget.enabled && group != null,
        builder: (context, radio) {
          final part = HyperPart(context, layers, {
            ...radio.states,
            if (radio.downPosition != null) WidgetState.pressed,
            if (widget.chosen) WidgetState.selected,
            if (wrong) WidgetState.error,
          });
          return Semantics(
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            // The mark, its words and the room between them take the press.
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: _labelled(
                part,
                widget.label,
                ink: widget.chosen ? part.accent : null,
                _tick(part, on: widget.chosen),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A switch: a grey track that takes the accent when it is on. A press turns
/// it, and so does a drag of its knob.
///
/// {@category Inputs}
class HyperSwitch extends StatefulWidget {
  /// A switch at [value].
  const HyperSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the value a press asks for; null turns it off.
  final ValueChanged<bool>? onChanged;

  /// Words beside it, part of what is pressed.
  final Widget? label;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [HyperThemeData.switchStyle]: the feel, the track, the
  /// knob ([HyperStyle.iconColor]), the words and the cursor.
  final HyperStyle? style;

  @override
  State<HyperSwitch> createState() => _HyperSwitchState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperSwitchState extends State<HyperSwitch> {
  // Where a finger holds the knob, 0 (off) to 1 (on); null when none does.
  double? _held;

  // How far the knob goes.
  static const double _way = 21;

  void _drop() {
    final held = _held;
    if (held == null) return;
    setState(() => _held = null);
    final on = held >= 0.5;
    if (on != widget.value) widget.onChanged?.call(on);
  }

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, HyperTheme.of(context).switchStyle];
    final change = widget.onChanged;
    final value = widget.value;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      onPressed: change == null ? null : () => change(!value),
      checked: value,
      selected: value,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      semanticLabel: widget.semanticLabel,
      statesController: widget.statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = HyperPart(context, layers, states);
        return _labelled(part, widget.label, size: 28, _track(part));
      },
    );
  }

  Widget _track(HyperPart part) {
    final c = part.colors;
    // Its round ends say what it is, whatever the theme's corners.
    const ends = 100.0;
    final value = widget.value;
    final toEnd = part.direction == TextDirection.ltr ? 1.0 : -1.0;
    final track = part.surface(
      value
          ? hyperAccentFace(
              part,
              radius: ends,
              color: part.feel.accent ?? c.switchOn,
            )
          : HyperFace(
              fill: part.isDisabled
                  ? c.off.withValues(alpha: c.off.a * 0.6)
                  : c.off,
              radius: ends,
            ),
      washes: false,
      child: SizedBox(
        width: 49,
        height: 28,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: HyperSprung(
              value: _held ?? (value ? 1 : 0),
              motion: _held == null ? HyperMotion.knob : RawMotion.none,
              builder: (context, t, child) => Transform.translate(
                offset: Offset(_way * t * toEnd, 0),
                child: child,
              ),
              child: HyperKnob(
                grown: !part.isDisabled && (part.isOver || _held != null),
                color:
                    (part.look.iconColor ??
                            (value ? hyperKnobOn(part) : c.knob))
                        .withValues(alpha: part.isDisabled ? 0.85 : 1),
              ),
            ),
          ),
        ),
      ),
    );
    if (part.isDisabled) return track;
    return GestureDetector(
      excludeFromSemantics: true,
      onHorizontalDragStart: (_) => setState(() => _held = value ? 1 : 0),
      onHorizontalDragUpdate: (details) => setState(
        () => _held = ((_held ?? 0) + details.delta.dx * toEnd / _way).clamp(
          0.0,
          1.0,
        ),
      ),
      onHorizontalDragEnd: (_) => _drop(),
      onHorizontalDragCancel: () => setState(() => _held = null),
      child: track,
    );
  }
}

/// The knob on what is filled with the accent: white, or on a white accent, and
/// with more contrast, the colour of its words. Not exported.
Color hyperKnobOn(HyperPart part) =>
    part.isStrong || part.accent == part.colors.knob
    ? part.onAccent
    : part.colors.knob;

/// The white knob of a switch and a slider: it grows a little under a finger
/// or a pointer. Not exported.
class HyperKnob extends StatelessWidget {
  /// A knob.
  const HyperKnob({
    super.key,
    required this.grown,
    required this.color,
    this.size = 20,
  });

  /// Whether it is held.
  final bool grown;

  /// Its colour.
  final Color color;

  /// How wide it is.
  final double size;

  @override
  Widget build(BuildContext context) => HyperSprung(
    value: grown ? 1.127 : 1,
    motion: HyperMotion.grow,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: SizedBox.square(dimension: size),
    ),
  );
}
