import 'dart:math' as math;
import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../surface/wave.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'compact.dart';
import 'field.dart';
import 'spin.dart';

// The box of a check box, 14 or 16 wide with the words beside it.
double _box(AntPart part) => part.type.base.fontSize! >= 14 ? 16 : 14;

// The words of a control, not heard where it has a [name] in place of them.
Widget? _unsaid(Widget? words, String? name) =>
    words == null || name == null ? words : ExcludeSemantics(child: words);

/// The box of a check box at [value]; null for neither. Not exported.
Widget antCheckFace(AntPart part, {required bool? value, AntWaveState? wave}) {
  final c = part.colors;
  final on = value ?? false;
  final tone = part.isError ? c.error : c.primary;
  if (part.isMobile) {
    return _phoneChoice(part, on: on, mixed: value == null);
  }
  final side = _box(part);
  final off = part.isDisabled;
  final face = AntFace(
    fill: off
        ? c.fillTertiary
        : on
        ? (part.isHovered ? tone.hover : tone.base)
        : c.container,
    line: off
        ? c.border
        : on
        ? null
        : part.isHovered || part.isError
        ? tone.base
        : c.border,
    radius: part.corners.sm,
  );
  final mark = part.iconInk(
    off
        ? c.textQuaternary
        : on
        ? c.onSolid
        : tone.base,
  );
  final box = part.surface(
    face,
    duration: antSlow,
    child: SizedBox.square(
      dimension: side,
      child: value == null
          ? Center(
              child: SizedBox.square(
                dimension: side / 2,
                child: ColoredBox(color: mark),
              ),
            )
          : _Growing(
              grown: on,
              builder: (scale) => CustomPaint(
                painter: _Tick(
                  scale: scale,
                  color: mark,
                  mirrored: part.direction == TextDirection.rtl,
                ),
              ),
            ),
    ),
  );
  return wave == null
      ? box
      : wave.round(color: tone.base, corners: part.cornersOf(face), child: box);
}

/// The ring of a radio. Not exported.
Widget antRadioFace(AntPart part, {required bool on, AntWaveState? wave}) {
  final c = part.colors;
  if (part.isMobile) return _phoneChoice(part, on: on, mixed: false);
  final tone = part.isError ? c.error : c.primary;
  final off = part.isDisabled;
  final face = AntFace(
    fill: off
        ? c.fillTertiary
        : on
        ? (part.isHovered ? tone.hover : tone.base)
        : c.container,
    line: off
        ? c.border
        : on
        ? null
        : part.isHovered || part.isError
        ? tone.base
        : c.border,
    radius: double.infinity,
  );
  final side = _box(part);
  final ring = part.surface(
    face,
    child: SizedBox.square(
      dimension: side,
      child: _Growing(
        grown: on,
        duration: antSlow,
        curve: antEaseInOutCirc,
        builder: (scale) => Center(
          child: Transform.scale(
            scale: scale,
            child: SizedBox.square(
              dimension: side - 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: part.iconInk(off ? c.textQuaternary : c.onSolid),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return wave == null
      ? ring
      : wave.round(
          color: tone.base,
          corners: part.cornersOf(face),
          child: ring,
        );
}

// A phone's box and ring are one thing: a circle of 22 with a tick.
Widget _phoneChoice(AntPart part, {required bool on, required bool mixed}) {
  final c = part.colors;
  final off = part.isDisabled;
  final tone = part.isError ? c.error : c.primary;
  return part.surface(
    AntFace(
      fill: off
          ? c.fillTertiary
          : on
          ? tone.base
          : c.container.withValues(alpha: mixed ? null : 0),
      line: off || !on ? (part.isError ? tone.base : c.textQuaternary) : null,
      radius: double.infinity,
    ),
    child: SizedBox.square(
      dimension: 22,
      child: Center(
        child: mixed
            ? SizedBox.square(
                dimension: 11,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: part.iconInk(off ? c.textQuaternary : tone.base),
                  ),
                ),
              )
            : on
            ? AntIcon(
                AntMarks.tick,
                size: 20,
                applyTextScaling: false,
                color: part.iconInk(off ? c.textQuaternary : c.onSolid),
              )
            : null,
      ),
    ),
  );
}

// A mark that comes past its size and back, and goes at once.
class _Growing extends StatelessWidget {
  const _Growing({
    required this.grown,
    required this.builder,
    this.duration,
    this.curve,
  });

  final bool grown;
  final Duration? duration;
  final Curve? curve;
  final Widget Function(double scale) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: grown ? 1 : 0),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : duration ?? (grown ? antSlow : antFast),
    // The box fills for a third of the time before its tick comes.
    curve:
        curve ??
        (grown
            ? const Interval(1 / 3, 1, curve: antEaseOutBack)
            : Curves.linear),
    builder: (context, scale, _) => builder(scale),
  );
}

// Two edges of a box 5 by 8, turned by an eighth.
class _Tick extends CustomPainter {
  const _Tick({
    required this.scale,
    required this.color,
    required this.mirrored,
  });

  final double scale;
  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    if (scale <= 0) return;
    final k = size.width / 14;
    final w = 5 * k, h = 8 * k;
    // Where a browser's transform leaves the middle of that box.
    final middle = Offset(
      size.width / 4 + w / 2 + (h - w) / 2 * math.sqrt1_2,
      size.width / 2 + h / 2 - (h + w) / 2 * math.sqrt1_2,
    );
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(math.pi / 4)
      ..scale(scale);
    final edges = Path()
      ..addPolygon([
        Offset(w / 2 - 2, -h / 2),
        Offset(w / 2, -h / 2),
        Offset(w / 2, h / 2),
        Offset(-w / 2, h / 2),
        Offset(-w / 2, h / 2 - 2),
        Offset(w / 2 - 2, h / 2 - 2),
      ], true);
    canvas
      ..drawPath(
        edges,
        Paint()..color = color.withValues(alpha: color.a * scale.clamp(0, 1)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Tick old) =>
      old.scale != scale || old.color != color || old.mirrored != mirrored;
}

/// A box or a ring with its [label] beside it: a press on the words reaches
/// it. Not exported.
Widget antLabelled(AntPart part, Widget? label, Widget control) {
  if (label == null) return AntPressable(child: control);
  final phone = part.isMobile;
  final own = phone
      ? part.type.large.copyWith(height: 22 / 17)
      : part.type.base;
  final style = part.text(
    own,
    part.ink(phone ? part.colors.text : part.inkOwn),
  );
  final words = AntWords(style: style, child: label);
  return AntPressable(
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Beside the first line, whatever its height.
        SizedBox(
          height: MediaQuery.textScalerOf(part.context)
              .scale(own.fontSize! * own.height!),
          child: OverflowBox(
            fit: OverflowBoxFit.deferToChild,
            minHeight: 0,
            maxHeight: double.infinity,
            child: control,
          ),
        ),
        Flexible(
          child: Padding(
            padding: phone
                ? const EdgeInsetsDirectional.only(start: 8)
                : EdgeInsets.symmetric(horizontal: part.metrics.xs),
            child: phone && part.isDisabled
                ? Opacity(opacity: antOffShare, child: words)
                : words,
          ),
        ),
      ],
    ),
  );
}

/// A check box: a small box that turns blue and gets a tick when it is on; on
/// a phone a circle.
///
/// With [tristate], null is a third value, drawn as a smaller box in it.
///
/// ```dart
/// AntCheckbox(
///   value: billable,
///   label: const Text('Billable'),
///   onChanged: (value) => setState(() => billable = value!),
/// )
/// ```
///
/// {@category Inputs}
class AntCheckbox extends StatelessWidget {
  /// A check box at [value].
  const AntCheckbox({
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

  /// Its look over [AntThemeData.checkboxStyle]: the box, its line, the tick
  /// ([AntStyle.iconColor]), the words, the corner and the cursor.
  final AntStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).checkboxStyle];
    final change = onChanged;
    return AntWave(
      quick: true,
      builder: (context, wave) => RawButton(
        role: RawButtonRole.checkbox,
        onPressed: change == null
            ? null
            : () {
                if (_next ?? false) wave.play();
                change(_next);
              },
        checked: value ?? false,
        mixed: tristate && value == null,
        selected: value != false,
        isError: isError || RawInputDecorator.isErrorOf(context),
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: AntPart.cursor(layers, enabled: change != null),
        builder: (context, states, _) {
          final part = AntPart(context, layers, states);
          return antLabelled(
            part,
            _unsaid(label, semanticLabel),
            antCheckFace(part, value: value, wave: wave),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// One of a group of choices: a ring that turns blue with a white dot in it
/// when it is chosen; on a phone a circle with a tick.
///
/// [AntRadioGroup] gives a whole group its arrows and its name.
///
/// {@category Inputs}
class AntRadio<T> extends StatelessWidget {
  /// The choice [value] of a group at [groupValue].
  const AntRadio({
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

  /// Its look over [AntThemeData.radioStyle]: the ring, its line, the dot
  /// ([AntStyle.iconColor]), the words and the cursor.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).radioStyle];
    final change = onChanged;
    final on = value == groupValue;
    return AntWave(
      quick: true,
      builder: (context, wave) => RawButton(
        role: RawButtonRole.radio,
        onPressed: change == null
            ? null
            : () {
                wave.play();
                change(value);
              },
        checked: on,
        selected: on,
        isError: RawInputDecorator.isErrorOf(context),
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: AntPart.cursor(layers, enabled: change != null),
        builder: (context, states, _) {
          final part = AntPart(context, layers, states);
          return antLabelled(
            part,
            _unsaid(label, semanticLabel),
            antRadioFace(part, on: on, wave: wave),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A group of choices of which one holds: [AntRadio]s with their words, one
/// stop for the keyboard, with the arrows moving in it.
///
/// ```dart
/// AntRadioGroup<Repeat>(
///   labelText: 'Repeat',
///   options: Repeat.values,
///   labelOf: (value) => value.name,
///   groupValue: repeat,
///   onChanged: (value) => setState(() => repeat = value),
/// )
/// ```
///
/// {@category Inputs}
class AntRadioGroup<T> extends StatelessWidget {
  /// The choices [options], at [groupValue].
  const AntRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.direction = Axis.horizontal,
    this.required = false,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  }) : _buttons = false,
       solid = false,
       size = null;

  /// The choices as buttons joined into one, with the chosen one's line in
  /// blue, or the whole of it when [solid].
  const AntRadioGroup.buttons({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.solid = false,
    this.size,
    this.required = false,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  }) : _buttons = true,
       direction = Axis.horizontal;

  final bool _buttons;

  /// Whether the chosen button is blue as a whole.
  final bool solid;

  /// How large the buttons are; their form's size when null, and the middle one
  /// outside one.
  final AntSize? size;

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

  /// Along the page, or down it.
  final Axis direction;

  /// Whether one has to be chosen.
  final bool required;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The name for a screen reader; null uses [labelText].
  final String? semanticLabel;

  /// Each choice's look over [AntThemeData.radioStyle].
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final part = AntPart(context, const [], const {});
    final own = AntFormScope.sizeOf(context, size);
    final choices = [
      for (final option in options)
        _GroupRadio<T>(
          option: option,
          chosen: option == groupValue,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: itemBuilder?.call(context, option) ?? Text(labelOf(option)),
          button: _buttons ? (own, solid) : null,
          style: style,
        ),
    ];
    final group = RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) change?.call(value);
      },
      child: RawRadioGroupTraversal<T>(
        child: _buttons
            ? antJoined(
                [
                  // Where they do not fit, each gives way by its length.
                  for (final (i, choice) in choices.indexed)
                    Flexible(
                      flex: labelOf(options[i]).length + 4,
                      child: choice,
                    ),
                ],
                top: groupValue == null
                    ? null
                    : options.indexOf(groupValue as T),
              )
            : RawChipGroup(
                direction: direction,
                spacing: part.isMobile
                    ? (direction == Axis.vertical ? 8 : 16)
                    : part.metrics.xs,
                children: choices,
              ),
      ),
    );
    return antField(
      group: true,
      required: required,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      mergeSemantics: false,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: group,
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
    required this.button,
    required this.style,
  });

  final T option;
  final bool chosen;
  final bool enabled;
  final Widget label;

  // Its size and whether it is solid, where it is a button.
  final (AntSize, bool)? button;
  final AntStyle? style;

  @override
  State<_GroupRadio<T>> createState() => _GroupRadioState<T>();
}

class _GroupRadioState<T> extends State<_GroupRadio<T>> {
  final FocusNode _node = FocusNode();
  late final RawFocusShown _ring;
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _ring = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
    _node.addListener(_moved);
  }

  void _moved() => _ring.onFocusChange(_node.hasFocus);

  @override
  void dispose() {
    _node.removeListener(_moved);
    _ring.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, AntTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: AntWave(
        quick: true,
        builder: (context, wave) => RawRadio<T>(
          value: widget.option,
          mouseCursor: WidgetStateMouseCursor.resolveWith(
            (_) => AntPart.cursor(layers, enabled: widget.enabled),
          ),
          toggleable: false,
          focusNode: _node,
          autofocus: false,
          groupRegistry: group,
          enabled: widget.enabled && group != null,
          builder: (context, radio) {
            final part = AntPart(context, layers, {
              // A ring for the keyboard alone, and a pointer's look at once,
              // also before the first click.
              ...radio.states.difference(const {
                WidgetState.hovered,
                WidgetState.focused,
              }),
              if (_over && widget.enabled) WidgetState.hovered,
              if (_ring.value) WidgetState.focused,
              if (radio.downPosition != null) WidgetState.pressed,
              if (widget.chosen) WidgetState.selected,
              if (wrong) WidgetState.error,
            }, size: widget.button?.$1 ?? AntSize.middle);
            return Semantics(
              validationResult: wrong
                  ? SemanticsValidationResult.invalid
                  : SemanticsValidationResult.none,
              // The ring, its words and the room between them take the press.
              child: MouseRegion(
                onEnter: (_) => setState(() => _over = true),
                onExit: (_) => setState(() => _over = false),
                hitTestBehavior: HitTestBehavior.opaque,
                child: Listener(
                  onPointerUp: widget.enabled ? (_) => wave.play() : null,
                  child: widget.button != null
                      ? _asButton(part, wave)
                      : antLabelled(
                          part,
                          widget.label,
                          antRadioFace(part, on: widget.chosen, wave: wave),
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _asButton(AntPart part, AntWaveState wave) {
    final c = part.colors;
    final on = widget.chosen;
    final solid = on && widget.button!.$2;
    final tone = part.toneOf(c.primary);
    final face = AntJoint.faceOf(
      part,
      part.isDisabled
          ? AntFace(
              fill: on ? c.fill : c.fillTertiary,
              line: c.border,
              radius: part.radius,
            )
          : AntFace(
              fill: solid ? tone : c.container,
              line: on ? tone : c.border,
              radius: part.radius,
            ),
    );
    final Color ink;
    if (part.isDisabled) {
      ink = c.textQuaternary;
    } else if (solid) {
      ink = c.onSolid;
    } else {
      ink = on || part.isHovered || part.isPressed ? tone : c.text;
    }
    final line = part.em * part.words.height!;
    return AntPressable(
      child: wave.round(
        color: tone,
        corners: part.cornersOf(face),
        child: part.surface(
          face,
          curve: antEaseInOut,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: AntJoint.leastOf(context),
              minHeight: part.height,
            ),
            child: Padding(
              padding: part.padding(
                EdgeInsets.symmetric(
                  horizontal: switch (part.size) {
                    AntSize.small => part.metrics.xs,
                    _ => part.metrics.base,
                  },
                  vertical: (part.height - line).clamp(0, 99) / 2,
                ),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: AntWords(
                  style: part.text(part.words, part.ink(ink)),
                  curve: antEaseInOut,
                  maxLines: 1,
                  child: widget.label,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A switch: a grey track that turns blue as its white knob goes over. The knob
/// gets longer while it is held.
///
/// ```dart
/// AntSwitch(
///   value: reminds,
///   semanticLabel: 'Reminders',
///   onChanged: (value) => setState(() => reminds = value),
/// )
/// ```
///
/// {@category Inputs}
class AntSwitch extends StatelessWidget {
  /// A switch at [value].
  const AntSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.checkedChild,
    this.uncheckedChild,
    this.size = AntSize.middle,
    this.loading = false,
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

  /// A short word or an icon in the track while it is on.
  final Widget? checkedChild;

  /// A short word or an icon in the track while it is off.
  final Widget? uncheckedChild;

  /// How large it is; there is no large one.
  final AntSize size;

  /// Whether the change is still being made: a press does nothing.
  final bool loading;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [AntThemeData.switchStyle]: the track, the knob
  /// ([AntStyle.iconColor]), the words in it and the cursor.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).switchStyle];
    final change = loading ? null : onChanged;
    return AntWave(
      builder: (context, wave) => RawButton(
        role: RawButtonRole.toggleSwitch,
        onPressed: change == null
            ? null
            : () {
                wave.play();
                change(!value);
              },
        checked: value,
        selected: value,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        semanticValue: loading
            ? RawWidgetsLocalizations.of(context).loadingLabel
            : null,
        statesController: statesController,
        mouseCursor: AntPart.cursor(layers, enabled: change != null),
        builder: (context, states, _) {
          final part = AntPart(context, layers, states, size: size);
          return AntPressable(
            child: part.isMobile ? _phone(part) : _track(part, wave),
          );
        },
      ),
    );
  }

  Widget _track(AntPart part, AntWaveState wave) {
    final c = part.colors;
    final small = size == AntSize.small;
    const pad = 2.0;
    final own = small
        ? part.metrics.controlHeight / 2
        : (part.type.base.fontSize! * part.type.base.height!).roundToDouble();
    final words = part.type.small.copyWith(color: part.ink(c.onSolid));
    // As high as its words where a reader has them large.
    final height = checkedChild == null && uncheckedChild == null
        ? own
        : math.max(
            own,
            MediaQuery.textScalerOf(part.context).scale(words.fontSize!) * 1.2,
          );
    final knob = height - pad * 2;
    final width = knob * 2 + pad * (small ? 2 : 4);
    Color ground({required bool on}) => on
        ? (part.isHovered ? c.primary.hover : c.primary.base)
        : (part.isHovered ? c.textTertiary : c.textQuaternary);
    final face = AntFace(
      fill: ground(on: value),
      radius: double.infinity,
    );
    final still = rawReduceMotionOf(part.context);
    // Both words take their room, so that it is as wide on as off.
    Widget inside(Widget words, {required bool shows}) => ExcludeSemantics(
      excluding: !shows,
      child: AnimatedOpacity(
        opacity: shows ? 1 : 0,
        duration: still ? Duration.zero : antMid,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: value ? knob / 2 : knob + pad * 3,
            end: value ? knob + pad * 3 : knob / 2,
          ),
          child: SizedBox(
            height: height,
            child: Center(widthFactor: 1, child: words),
          ),
        ),
      ),
    );
    final track = part.surface(
      face,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: width),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              DefaultTextStyle(
                style: words,
                child: IconTheme.merge(
                  data: IconThemeData(color: words.color, size: words.fontSize),
                  child: Stack(
                    children: [
                      if (checkedChild case final on?) inside(on, shows: value),
                      if (uncheckedChild case final off?)
                        inside(off, shows: !value),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: AnimatedPadding(
                  duration: still ? Duration.zero : antMid,
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.all(pad),
                  child: AnimatedAlign(
                    duration: still ? Duration.zero : antMid,
                    curve: Curves.easeInOut,
                    alignment: value
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: AnimatedContainer(
                      duration: still ? Duration.zero : antMid,
                      curve: Curves.easeInOut,
                      width: part.isPressed && !part.isDisabled
                          ? knob * 1.3
                          : knob,
                      height: knob,
                      decoration: RawBoxDecoration(
                        color: part.iconInk(const Color(0xFFFFFFFF)),
                        borderRadius: BorderRadius.circular(knob / 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 35, 11, 0.2),
                            offset: Offset(0, 2),
                            blurRadius: 2.6,
                          ),
                        ],
                      ),
                      child: loading
                          ? Center(
                              child: IconTheme.merge(
                                data: IconThemeData(
                                  size: small ? 9 : 12,
                                  applyTextScaling: false,
                                  color: value
                                      ? c.primary.base
                                      : c.textTertiary,
                                ),
                                child: const AntLoadingIcon(),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // The wave has the colour the switch had when it was pressed.
    final whole = wave.round(
      color: ground(on: !value),
      corners: part.cornersOf(face),
      child: track,
    );
    return part.isDisabled ? Opacity(opacity: 0.65, child: whole) : whole;
  }

  // The phone's: white in a grey edge, which grows inwards until all is blue.
  Widget _phone(AntPart part) {
    final c = part.colors;
    final still = rawReduceMotionOf(part.context);
    final duration = still ? Duration.zero : antMid;
    final inside = value ? checkedChild : uncheckedChild;
    final track = part.surface(
      AntFace(fill: value ? c.primary.base : c.border, radius: double.infinity),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 51),
        child: SizedBox(
          height: 31,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: AnimatedScale(
                    scale: value ? 0 : 1,
                    duration: duration,
                    curve: Curves.ease,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: c.container,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: value ? 8 : 34,
                  end: value ? 34 : 8,
                ),
                child: SizedBox(
                  height: 31,
                  child: inside == null
                      ? null
                      : Center(
                          widthFactor: 1,
                          child: DefaultTextStyle(
                            style: part.type.base.copyWith(
                              color: part.ink(
                                value ? c.onSolid : c.textTertiary,
                              ),
                            ),
                            child: inside,
                          ),
                        ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: AnimatedAlign(
                    duration: duration,
                    curve: Curves.ease,
                    alignment: value
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: SizedBox.square(
                      dimension: 27,
                      child: DecoratedBox(
                        decoration: RawBoxDecoration(
                          shape: BoxShape.circle,
                          color: part.iconInk(const Color(0xFFFFFFFF)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.2),
                              blurRadius: 0.87,
                            ),
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.08),
                              offset: Offset(0, 2),
                              blurRadius: 9.1,
                            ),
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.1),
                              offset: Offset(-1, 2),
                              blurRadius: 0.87,
                            ),
                          ],
                        ),
                        child: loading
                            ? Center(
                                child: AntRing(
                                  size: 14,
                                  color: value
                                      ? c.primary.base
                                      : c.textTertiary,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return antPale(part, track);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
