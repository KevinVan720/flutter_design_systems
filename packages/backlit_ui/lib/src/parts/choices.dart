import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/lamps.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';

/// The opening of a box or a ring: full of light when it is on.
BacklitFace backlitMarkFace(
  BacklitPart part, {
  required bool on,
  required double radius,
}) {
  final c = part.colors;
  return BacklitFace.opening(
    fill: part.isOver && part.fillSaysOver
        ? Color.lerp(c.open, c.ink, part.isPressed ? 0.24 : 0.14)!
        : c.open,
    radius: radius,
    gap: 7,
    level: on ? 1 : 0,
    lamps: part.isError ? BacklitLamps.danger : null,
    // What is wrong has a red line round it: light would read as on.
    edge: part.isError ? c.danger : null,
    rim: c.rim,
  );
}

/// What stands on an opening that is full.
Color backlitMarkInk(BacklitPart part) =>
    part.look.iconColor ??
    (part.isPlain ? part.colors.onValue : part.colors.onLight);

// A mark that comes and goes with its box.
class _Mark extends StatelessWidget {
  const _Mark({required this.shown, required this.builder});

  final bool shown;
  final Widget Function(double opacity) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: shown ? 1 : 0),
    duration: RawMotionScope.of(context) == RawMotionMode.off
        ? Duration.zero
        : const Duration(milliseconds: 90),
    builder: (context, t, _) => t == 0 ? const SizedBox.shrink() : builder(t),
  );
}

// How wide a box and a ring are.
const double _mark = 24;

// A radio's ring, with its dot when it is chosen.
Widget _ring(BacklitPart part, {required bool on}) => part.surface(
  backlitMarkFace(part, on: on, radius: _mark / 2),
  child: SizedBox.square(
    dimension: _mark,
    child: Center(
      child: _Mark(
        shown: on,
        builder: (t) => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: backlitMarkInk(part).withValues(alpha: t),
          ),
          child: const SizedBox.square(dimension: 9),
        ),
      ),
    ),
  ),
);

// A box, a ring or a switch with its [label] beside it: a press on the words
// reaches it, and lights it where the pointer is.
Widget _labelled(
  BacklitPart part,
  Widget? label,
  Widget control, {
  required double size,
}) {
  if (label == null) return BacklitPressable(child: control);
  final style = part.text(part.theme.textTheme.body, part.ink(part.colors.ink));
  return BacklitPressable(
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
        const SizedBox(width: 12),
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
                child: backlitWords(label, style: style),
              );
            },
          ),
        ),
      ],
    ),
  );
}

/// A checkbox: a small opening in the wall, dark while it is off and full of
/// light, with a tick, when it is on.
///
/// With [tristate], null is a third value, drawn as a bar. In an
/// [BacklitField] with an error it has a red line round it.
///
/// ```dart
/// BacklitCheckbox(
///   value: done,
///   label: const Text('Send a copy to the client'),
///   onChanged: (value) => setState(() => done = value!),
/// )
/// ```
///
/// {@category Inputs}
class BacklitCheckbox extends StatelessWidget {
  /// A checkbox at [value].
  const BacklitCheckbox({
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

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.checkboxStyle]: the light, the box, the
  /// tick ([BacklitStyle.iconColor]), the words, the corner and the cursor.
  final BacklitStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).checkboxStyle];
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
      mouseCursor: BacklitPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = BacklitPart(context, layers, states);
        return _labelled(
          part,
          label,
          size: _mark,
          part.surface(
            backlitMarkFace(part, on: on, radius: 8),
            child: SizedBox.square(
              dimension: _mark,
              child: Center(
                child: _Mark(
                  shown: on,
                  builder: (t) => BacklitIcon(
                    value == null ? BacklitIcons.remove : BacklitIcons.check,
                    size: 16,
                    weight: 2.4,
                    applyTextScaling: false,
                    color: backlitMarkInk(part).withValues(alpha: t),
                  ),
                ),
              ),
            ),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// One of a group of choices: a round opening, full of light with a dot in it
/// when it is the one chosen.
///
/// [BacklitRadioGroup] gives a whole group its arrows and its name.
///
/// {@category Inputs}
class BacklitRadio<T> extends StatelessWidget {
  /// The choice [value] of a group at [groupValue].
  const BacklitRadio({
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

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.radioStyle]: the light, the ring, the dot
  /// ([BacklitStyle.iconColor]), the words and the cursor.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).radioStyle];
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
      mouseCursor: BacklitPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = BacklitPart(context, layers, states);
        return _labelled(part, label, size: _mark, _ring(part, on: on));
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// A group of choices of which one holds: [BacklitRadio]s with their words,
/// one stop for the keyboard, with the arrows moving in it.
///
/// {@category Inputs}
class BacklitRadioGroup<T> extends StatelessWidget {
  /// The choices [options], at [groupValue].
  const BacklitRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.legendText,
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

  /// The group's name over it.
  final String? legendText;

  /// A line under it.
  final String? helperText;

  /// What is wrong, under it in place of [helperText].
  final String? errorText;

  /// What a screen reader calls it; [legendText] when null.
  final String? semanticLabel;

  /// Each choice's look over [BacklitThemeData.radioStyle].
  final BacklitStyle? style;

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
          spacing: direction == Axis.vertical ? 14 : 24,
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
    return backlitField(
      labelText: legendText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      mergeSemantics: false,
      gap: 12,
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
    required this.style,
  });

  final T option;
  final bool chosen;
  final bool enabled;
  final Widget label;
  final BacklitStyle? style;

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
    final layers = [widget.style, BacklitTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.option,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (_) =>
              BacklitPart.cursor(layers, enabled: widget.enabled) ??
              (widget.enabled ? SystemMouseCursors.click : MouseCursor.defer),
        ),
        toggleable: false,
        focusNode: _node,
        autofocus: false,
        groupRegistry: group,
        enabled: widget.enabled && group != null,
        builder: (context, radio) {
          final part = BacklitPart(context, layers, {
            ...radio.states,
            if (radio.downPosition != null) WidgetState.pressed,
            if (widget.chosen) WidgetState.selected,
            if (wrong) WidgetState.error,
          });
          return Semantics(
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            // The ring, its words and the room between them take the press.
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: _labelled(
                part,
                widget.label,
                size: _mark,
                _ring(part, on: widget.chosen),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A switch: a long opening with a knob in it, full of light when it is on.
///
/// {@category Inputs}
class BacklitSwitch extends StatelessWidget {
  /// A switch at [value].
  const BacklitSwitch({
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

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.switchStyle]: the light, the track, the
  /// knob ([BacklitStyle.iconColor]), the words and the cursor.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).switchStyle];
    final change = onChanged;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      onPressed: change == null ? null : () => change(!value),
      checked: value,
      selected: value,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: BacklitPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = BacklitPart(context, layers, states);
        return _labelled(part, label, _track(context, part), size: 30);
      },
    );
  }

  Widget _track(BuildContext context, BacklitPart part) {
    final c = part.colors;
    final knob =
        part.look.iconColor ??
        (!value ? c.knob : (part.isPlain ? c.onValue : c.eclipse));
    final moves = RawMotionScope.of(context) == RawMotionMode.full;
    return part.surface(
      BacklitFace.opening(
        fill: part.isOver && part.fillSaysOver
            ? Color.lerp(c.open, c.ink, part.isPressed ? 0.24 : 0.14)!
            : c.open,
        radius: 15,
        gap: 7,
        rim: c.rim,
        level: value ? 1 : 0,
      ),
      child: SizedBox(
        width: 52,
        height: 30,
        child: AnimatedAlign(
          duration: moves ? const Duration(milliseconds: 190) : Duration.zero,
          curve: Curves.easeOutCubic,
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: BacklitSurface(
              face: BacklitFace(
                fill: knob,
                radius: 11,
                touch: 0,
                opacity: part.isDisabled ? 0.6 : 1,
              ),
              child: const SizedBox.square(dimension: 22),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
