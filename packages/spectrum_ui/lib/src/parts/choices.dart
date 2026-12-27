import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';

// The colour of what is on, of the edge of what is off, and the ring of focus,
// alike for a box, a ring and a switch.
({Color on, Color edge}) _tones(SpectrumPart part, {required bool emphasized}) {
  final c = part.colors;
  if (part.isDisabled) return (on: c.gray[400], edge: c.gray[400]);
  final black = part.isActive ? c.heading : c.body;
  if (part.isError) {
    final red = part.step(c.negative, 900);
    return (on: red, edge: red);
  }
  return (on: emphasized ? part.step(c.accent, 900) : black, edge: black);
}

/// The box of a check box at [value]. Not exported.
Widget spectrumCheckFace(
  SpectrumPart part, {
  required bool? value,
  required bool emphasized,
}) {
  final on = value != false;
  final tones = _tones(part, emphasized: emphasized);
  final mark = part.iconInk(part.colors.gray[25]);
  final (tick, dash) = switch (part.size) {
    SpectrumSize.xs || SpectrumSize.s => (
      (SpectrumMarks.checkmark50, 10.0),
      (SpectrumMarks.dash50, 8.0),
    ),
    SpectrumSize.m => (
      (SpectrumMarks.checkmark75, 10.0),
      (SpectrumMarks.dash75, 8.0),
    ),
    SpectrumSize.l => (
      (SpectrumMarks.checkmark100, 10.0),
      (SpectrumMarks.dash100, 10.0),
    ),
    SpectrumSize.xl => (
      (SpectrumMarks.checkmark200, 12.0),
      (SpectrumMarks.dash200, 12.0),
    ),
  };
  final (sign, wide) = value == null ? dash : tick;
  return part.surface(
    SpectrumFace(
      fill: on ? tones.on : part.colors.gray[25],
      line: on ? tones.on.withValues(alpha: 0) : tones.edge,
      lineWidth: 2,
      radius: SpectrumCorners.at(part.corners.box, part.size),
    ),
    child: SizedBox.square(
      dimension: part.box,
      child: on
          ? Center(
              child: IconTheme.merge(
                data: const IconThemeData(applyTextScaling: false),
                child: SpectrumMark(sign, width: part.px(wide), color: mark),
              ),
            )
          : null,
    ),
  );
}

/// The ring of a radio. Not exported.
Widget spectrumRadioFace(
  SpectrumPart part, {
  required bool on,
  required bool emphasized,
}) {
  final tones = _tones(part, emphasized: emphasized);
  return part.surface(
    SpectrumFace(
      fill: part.iconInk(part.colors.gray[25]),
      line: on ? part.look.backgroundColor ?? tones.on : tones.edge,
      // What is chosen leaves a hole of 4.
      lineWidth: on ? (part.box - 4) / 2 : 2,
      radius: double.infinity,
    ).copyWith(),
    child: SizedBox.square(dimension: part.box),
  );
}

/// The track and the knob of a switch at [value]. Not exported.
Widget spectrumSwitchFace(
  BuildContext context,
  SpectrumPart part, {
  required bool value,
  required bool emphasized,
}) {
  final tones = _tones(part, emphasized: emphasized);
  final width = part.em * 26 / 14;
  final height = part.box;
  // The knob is 8 smaller than the track, and 6 once it is on.
  final knob = value ? height - 6 : height - 8;
  final duration = rawReduceMotionOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 150);
  final room = height - 4;
  return part.surface(
    SpectrumFace(
      fill: value ? tones.on : part.colors.gray[25],
      line: value ? tones.on.withValues(alpha: 0) : tones.edge,
      lineWidth: 2,
      radius: double.infinity,
    ),
    sinks: false,
    child: SizedBox(
      width: width,
      height: height,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: AnimatedAlign(
          duration: duration,
          curve: spectrumEase,
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: SizedBox.square(
            dimension: room,
            child: SpectrumSink(
              pressed: part.isPressed && !part.isDisabled,
              child: Center(
                child: AnimatedContainer(
                  duration: duration,
                  curve: spectrumEase,
                  width: knob,
                  height: knob,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: part.iconInk(
                      value ? part.colors.gray[25] : tones.edge,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A box, a ring or a switch with its [label] beside it: a press on the words
/// reaches it. Not exported.
Widget spectrumLabelled(SpectrumPart part, Widget? label, Widget control) {
  if (label == null) return SpectrumPressable(child: control);
  final style = part.text(part.words, part.ink(part.inkOwn));
  return SpectrumPressable(
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Beside the first line, whatever its height.
        Builder(
          builder: (context) => SizedBox(
            height: MediaQuery.textScalerOf(context).scale(part.line),
            child: OverflowBox(
              fit: OverflowBoxFit.deferToChild,
              minHeight: 0,
              maxHeight: double.infinity,
              child: control,
            ),
          ),
        ),
        SizedBox(width: part.boxGap),
        Flexible(
          child: SpectrumWords(style: style, child: label),
        ),
      ],
    ),
  );
}

/// A check box: a box with a black edge that fills and gets a tick when it is
/// on.
///
/// With [tristate], null is a third value, drawn as a dash. In a
/// `SpectrumField` with an error its edge is red.
///
/// ```dart
/// SpectrumCheckbox(
///   value: done,
///   label: const Text('Send a copy to the client'),
///   onChanged: (value) => setState(() => done = value!),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumCheckbox extends StatelessWidget {
  /// A check box at [value].
  const SpectrumCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.label,
    this.size,
    this.emphasized,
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

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Whether it is in the accent while it is on, where it matters more than
  /// what is round it; its form's when null.
  final bool? emphasized;

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.checkboxStyle]: the box, the tick
  /// ([SpectrumStyle.iconColor]), the words, the corner and the cursor.
  final SpectrumStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).checkboxStyle];
    final change = onChanged;
    final own = SpectrumFormScope.sizeOf(context, size);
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
      mouseCursor: SpectrumPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states, size: own);
        return spectrumLabelled(
          part,
          label,
          spectrumCheckFace(
            part,
            value: value,
            emphasized: SpectrumFormScope.emphasizedOf(context, emphasized),
          ),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// One of a group of choices: a ring with a black edge, and a thick one when it is
/// chosen.
///
/// [SpectrumRadioGroup] gives a whole group its arrows and its name.
///
/// {@category Inputs}
class SpectrumRadio<T> extends StatelessWidget {
  /// The choice [value] of a group at [groupValue].
  const SpectrumRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.size,
    this.emphasized,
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

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Whether it is in the accent while it is on, where it matters more than
  /// what is round it; its form's when null.
  final bool? emphasized;

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.radioStyle]: the ring
  /// ([SpectrumStyle.backgroundColor]), the words and the cursor.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).radioStyle];
    final change = onChanged;
    final own = SpectrumFormScope.sizeOf(context, size);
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
      mouseCursor: SpectrumPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states, size: own);
        return spectrumLabelled(
          part,
          label,
          spectrumRadioFace(
            part,
            on: on,
            emphasized: SpectrumFormScope.emphasizedOf(context, emphasized),
          ),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A group of choices of which one holds: [SpectrumRadio]s with their words,
/// one stop for the keyboard, with the arrows moving in it.
///
/// {@category Inputs}
class SpectrumRadioGroup<T> extends StatelessWidget {
  /// The choices [options], at [groupValue].
  const SpectrumRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.size,
    this.emphasized,
    this.required = false,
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

  /// How large they are; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Whether the one chosen is in the accent; its form's when null.
  final bool? emphasized;

  /// Whether one has to be chosen.
  final bool required;

  /// The group's name over it.
  final String? labelText;

  /// A line under it.
  final String? helperText;

  /// What is wrong, under it in place of [helperText].
  final String? errorText;

  /// What a screen reader calls it; [labelText] when null.
  final String? semanticLabel;

  /// Each choice's look over [SpectrumThemeData.radioStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final own = SpectrumFormScope.sizeOf(context, size);
    final part = SpectrumPart(context, const [], const {}, size: own);
    final group = RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) change?.call(value);
      },
      child: RawRadioGroupTraversal<T>(
        child: RawChipGroup(
          direction: direction,
          spacing: direction == Axis.vertical ? part.height - part.line : 16,
          children: [
            for (final option in options)
              _GroupRadio<T>(
                option: option,
                chosen: option == groupValue,
                enabled: change != null && (isEnabled?.call(option) ?? true),
                label:
                    itemBuilder?.call(context, option) ?? Text(labelOf(option)),
                size: own,
                emphasized: SpectrumFormScope.emphasizedOf(context, emphasized),
                style: style,
              ),
          ],
        ),
      ),
    );
    return spectrumField(
      size: own,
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
    required this.size,
    required this.emphasized,
    required this.style,
  });

  final T option;
  final bool chosen;
  final bool enabled;
  final Widget label;
  final SpectrumSize size;
  final bool emphasized;
  final SpectrumStyle? style;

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
    final layers = [widget.style, SpectrumTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.option,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (_) => SpectrumPart.cursor(layers, enabled: widget.enabled),
        ),
        toggleable: false,
        focusNode: _node,
        autofocus: false,
        groupRegistry: group,
        enabled: widget.enabled && group != null,
        builder: (context, radio) {
          final part = SpectrumPart(context, layers, {
            // A ring for the keyboard alone, and a pointer's look at once, also
            // before the first click.
            ...radio.states.difference(const {
              WidgetState.hovered,
              WidgetState.focused,
            }),
            if (_over && widget.enabled) WidgetState.hovered,
            if (_ring.value) WidgetState.focused,
            if (radio.downPosition != null) WidgetState.pressed,
            if (widget.chosen) WidgetState.selected,
            if (wrong) WidgetState.error,
          }, size: widget.size);
          return Semantics(
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            // The ring, its words and the room between them take the press.
            child: MouseRegion(
              onEnter: (_) => setState(() => _over = true),
              onExit: (_) => setState(() => _over = false),
              hitTestBehavior: HitTestBehavior.opaque,
              child: spectrumLabelled(
                part,
                widget.label,
                spectrumRadioFace(
                  part,
                  on: widget.chosen,
                  emphasized: widget.emphasized,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A switch: a pill with a black edge and a knob that grows as it goes over;
/// the pill is black when it is on (white on a dark page).
///
/// {@category Inputs}
class SpectrumSwitch extends StatelessWidget {
  /// A switch at [value].
  const SpectrumSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.size,
    this.emphasized,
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

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Whether it is in the accent while it is on, where it matters more than
  /// what is round it; its form's when null.
  final bool? emphasized;

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.switchStyle]: the track, the knob
  /// ([SpectrumStyle.iconColor]), the words and the cursor.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).switchStyle];
    final change = onChanged;
    final own = SpectrumFormScope.sizeOf(context, size);
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      onPressed: change == null ? null : () => change(!value),
      checked: value,
      selected: value,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: SpectrumPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states, size: own);
        return spectrumLabelled(
          part,
          label,
          spectrumSwitchFace(
            context,
            part,
            value: value,
            emphasized: SpectrumFormScope.emphasizedOf(context, emphasized),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
