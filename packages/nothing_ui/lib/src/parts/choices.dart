import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'list_tile.dart';

/// The face of a round box that is on or off.
NothingFace nothingMarkFace(NothingPart part, {required bool on}) {
  final c = part.colors;
  return NothingFace(
    fill: on ? part.overSolid(c.main) : c.main.withValues(alpha: 0),
    line: part.isError
        ? part.danger
        : on
        ? c.main
        : part.isOver
        ? c.inkMuted
        : c.inkFaint,
    radius: double.infinity,
  );
}

/// What stands on a round box that is on.
Color nothingMarkInk(NothingPart part) =>
    part.look.iconColor ?? part.colors.onMain;

// A tick that grows into its box.
class _Mark extends StatelessWidget {
  const _Mark({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: shown ? 1 : 0),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240),
    child: child,
    builder: (context, t, child) => t == 0
        ? const SizedBox.shrink()
        : Opacity(
            opacity: (t * 1.5).clamp(0, 1),
            child: Transform.scale(
              scale: 0.4 + 0.6 * nothingEase.transform(t),
              child: child,
            ),
          ),
  );
}

// A radio: a thin ring, and a thick one with a hole when it is chosen. It
// changes at once.
Widget _ring(NothingPart part, {required bool on}) {
  final c = part.colors;
  final own = part.look.backgroundColor ?? c.pick;
  final ring = SizedBox.square(
    dimension: 20,
    child: CustomPaint(
      painter: _RingPainter(
        color:
            (part.isError
                    ? part.danger
                    : on
                    ? own
                    : part.isOver
                    ? c.inkMuted
                    : c.inkFaint)
                .withValues(alpha: part.isDisabled ? 0.38 : 1),
        width: on ? 6 : 1,
        focus: part.isFocused && !part.isDisabled ? c.ink : null,
      ),
    ),
  );
  final look = part.look;
  if (look.side == null && look.sideColor == null && look.shadows == null) {
    return ring;
  }
  return NothingSurface(
    face: part.rimmed(
      NothingFace(fill: c.pick.withValues(alpha: 0), radius: double.infinity),
    ),
    child: ring,
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.color,
    required this.width,
    required this.focus,
  });

  final Color color;
  final double width;
  final Color? focus;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas.drawCircle(middle, size.width / 2 - width / 2, paint);
    if (focus case final ink?) {
      canvas.drawCircle(
        middle,
        size.width / 2 + 3,
        paint
          ..strokeWidth = 2
          ..color = ink,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.width != width || old.focus != focus;
}

// A box, a ring or a switch with its [label] beside it: a press on the words
// reaches it.
Widget _labelled(
  NothingPart part,
  Widget? label,
  Widget control, {
  required double size,
}) {
  if (label == null) return NothingPressable(child: control);
  final style = part.text(part.type.body, part.ink(part.colors.ink));
  return NothingPressable(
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
        const SizedBox(width: 13),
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
                child: nothingWords(label, style: style),
              );
            },
          ),
        ),
      ],
    ),
  );
}

/// A checkbox: a thin ring that fills and gets a tick when it is on.
///
/// With [tristate], null is a third value, drawn as a bar. In a [NothingField]
/// with an error its ring is red.
///
/// ```dart
/// NothingCheckbox(
///   value: done,
///   label: const Text('Send a copy to the client'),
///   onChanged: (value) => setState(() => done = value!),
/// )
/// ```
///
/// {@category Inputs}
class NothingCheckbox extends StatelessWidget {
  /// A checkbox at [value].
  const NothingCheckbox({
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

  /// Its look over [NothingThemeData.checkboxStyle]: the box, the tick
  /// ([NothingStyle.iconColor]), the words, the corner and the cursor.
  final NothingStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).checkboxStyle];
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
      mouseCursor: NothingPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = NothingPart(context, layers, states);
        return _labelled(
          part,
          label,
          size: 24,
          part.surface(
            nothingMarkFace(part, on: on),
            child: SizedBox.square(
              dimension: 24,
              child: Center(
                child: _Mark(
                  shown: on,
                  child: NothingIcon(
                    value == null ? NothingIcons.remove : NothingIcons.check,
                    size: 15,
                    weight: 2.3,
                    applyTextScaling: false,
                    color: nothingMarkInk(part),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// One of a group of choices: a thin ring, and a thick one when it is chosen.
///
/// [NothingRadioGroup] gives a whole group its arrows and its name.
///
/// {@category Inputs}
class NothingRadio<T> extends StatelessWidget {
  /// The choice [value] of a group at [groupValue].
  const NothingRadio({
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

  /// Its look over [NothingThemeData.radioStyle]: the ring
  /// ([NothingStyle.backgroundColor]), the words and the cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).radioStyle];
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
      mouseCursor: NothingPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = NothingPart(context, layers, states);
        return _labelled(part, label, size: 20, _ring(part, on: on));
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// A group of choices of which one holds: [NothingRadio]s with their words,
/// one stop for the keyboard, with the arrows moving in it.
///
/// {@category Inputs}
class NothingRadioGroup<T> extends StatelessWidget {
  /// The choices [options], at [groupValue].
  const NothingRadioGroup({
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

  /// Each choice's look over [NothingThemeData.radioStyle].
  final NothingStyle? style;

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
    return nothingField(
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
    required this.style,
  });

  final T option;
  final bool chosen;
  final bool enabled;
  final Widget label;
  final NothingStyle? style;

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
    final layers = [widget.style, NothingTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.option,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (_) =>
              NothingPart.cursor(layers, enabled: widget.enabled) ??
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
          final part = NothingPart(context, layers, {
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
                size: 20,
                _ring(part, on: widget.chosen),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The track and the knob of a switch at [value]. Not exported.
Widget nothingSwitchFace(
  BuildContext context,
  NothingPart part, {
  required bool value,
}) {
  final c = part.colors;
  final calm = rawReduceMotionOf(context);
  final knob = part.look.iconColor ?? (value ? c.knobOn : c.knob);
  // Held, the knob grows toward the middle.
  final held = part.isPressed && !part.isDisabled && !calm;
  final fill = value ? c.trackOn : c.track;
  return part.surface(
    NothingFace(
      fill: part.isHovered && !part.isDisabled
          ? Color.lerp(fill, value ? c.page : c.ink, 0.07)!
          : fill,
      radius: double.infinity,
    ),
    child: SizedBox(
      width: 40,
      height: 28,
      child: AnimatedAlign(
        duration: calm ? Duration.zero : const Duration(milliseconds: 240),
        curve: nothingEase,
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: AnimatedContainer(
            duration: calm ? Duration.zero : const Duration(milliseconds: 160),
            width: held ? 29 : 26,
            height: 26,
            decoration: BoxDecoration(
              color: knob,
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A switch: a grey track with a knob nearly as high; the track is dark when it
/// is on (pale on a dark page).
///
/// For a row of a list that switches take a [NothingListTile.toggle].
///
/// {@category Inputs}
class NothingSwitch extends StatelessWidget {
  /// A switch at [value].
  const NothingSwitch({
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

  /// Its look over [NothingThemeData.switchStyle]: the track, the knob
  /// ([NothingStyle.iconColor]), the words and the cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).switchStyle];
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
      mouseCursor: NothingPart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final part = NothingPart(context, layers, states);
        return _labelled(
          part,
          label,
          nothingSwitchFace(context, part, value: value),
          size: 28,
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
