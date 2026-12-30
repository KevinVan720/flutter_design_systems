import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'list_group.dart';
import 'list_tile.dart';
import 'row_face.dart';
import 'row_place.dart';

/// A round tick: a thin ring while it is off, green with a white tick on it
/// while it is on, with a bar for neither. Not exported.
class WeTick extends StatelessWidget {
  /// The tick of [part].
  const WeTick({
    super.key,
    required this.part,
    required this.on,
    this.mixed = false,
  });

  /// The part it belongs to.
  final WePart part;

  /// Whether it is on.
  final bool on;

  /// Whether some of what it stands for are on.
  final bool mixed;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final filled = on || mixed;
    return Opacity(
      opacity: part.isDisabled ? weOffShare : 1,
      child: CustomPaint(
        size: const Size.square(24),
        painter: _TickPainter(
          ground: filled ? part.look.backgroundColor ?? c.accent : null,
          ring: part.isError
              ? c.danger
              : filled
              ? null
              : part.look.sideColor ?? (part.isOver ? c.inkMuted : c.inkFaint),
          mark: part.look.iconColor ?? c.onAccent,
          mixed: mixed,
          focus: part.isFocused && !part.isDisabled ? c.ink : null,
        ),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter({
    required this.ground,
    required this.ring,
    required this.mark,
    required this.mixed,
    required this.focus,
  });

  final Color? ground;
  final Color? ring;
  final Color mark;
  final bool mixed;
  final Color? focus;

  @override
  void paint(Canvas canvas, Size size) {
    const middle = Offset(12, 12);
    if (ground case final color?) {
      canvas.drawCircle(middle, 12, Paint()..color = color);
      final paint = Paint()..color = mark;
      if (mixed) {
        canvas.drawRRect(
          RRect.fromLTRBR(7, 11.33, 17, 12.67, const Radius.circular(0.3)),
          paint,
        );
      } else {
        canvas.drawPath(
          Path()
            ..moveTo(9.7712, 16.2899)
            ..lineTo(6, 12.5187)
            ..lineTo(6.9428, 11.5759)
            ..lineTo(10.2426, 14.8757)
            ..lineTo(17.7851, 7.3333)
            ..lineTo(18.7279, 8.2761)
            ..lineTo(10.714, 16.2899)
            ..cubicTo(10.4537, 16.5503, 10.0316, 16.5503, 9.7712, 16.2899)
            ..close(),
          paint,
        );
      }
    }
    if (ring case final color?) {
      canvas.drawCircle(
        middle,
        11.4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color,
      );
    }
    if (focus case final color?) {
      canvas.drawCircle(
        middle,
        15,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.ground != ground ||
      old.ring != ring ||
      old.mark != mark ||
      old.mixed != mixed ||
      old.focus != focus;
}

/// The plain green tick at the end of the one row that is chosen; the others
/// keep its room. Not exported.
class WeChosenTick extends StatelessWidget {
  /// The tick of [part].
  const WeChosenTick({super.key, required this.part, required this.on});

  /// The part it belongs to.
  final WePart part;

  /// Whether it is there.
  final bool on;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 24,
    child: on
        ? Opacity(
            opacity: part.isDisabled ? weOffShare : 1,
            child: WeIcon(
              WeIcons.doneFilled,
              applyTextScaling: false,
              color: part.look.iconColor ?? part.colors.accent,
            ),
          )
        : null,
  );
}

// A control with its [label] beside it, before it or after it: a press on the
// words reaches it. As a row of a group it has the row's room and its ground.
Widget _labelled(
  BuildContext context,
  List<WeStyle?> layers,
  Set<WidgetState> states,
  Widget? label,
  Widget Function(WePart part) mark, {
  double size = 24,
  bool after = false,
}) {
  final part = WePart(context, layers, states);
  if (label == null) return WePressable(child: mark(part));
  if (WeRowPlace.maybeOf(context) != null) {
    // The row shows the pointer, the press and the focus.
    final control = mark(
      WePart(
        context,
        layers,
        states.difference(const {
          WidgetState.focused,
          WidgetState.hovered,
          WidgetState.pressed,
        }),
      ),
    );
    return WePressable(
      child: weRow(
        context,
        WePart(context, [WeTheme.of(context).listTileStyle], states),
        lead: after ? null : control,
        title: DefaultTextStyle.merge(
          style: TextStyle(color: part.look.foregroundColor),
          child: label,
        ),
        end: after ? control : null,
      ),
    );
  }
  final style = part.text(
    part.type.body,
    part.look.foregroundColor ??
        (part.isDisabled ? part.colors.inkFaint : part.colors.ink),
  );
  double line(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
  // Beside the first line, whatever its height.
  final Widget control = Builder(
    builder: (context) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: line(context)),
      child: Center(widthFactor: 1, heightFactor: 1, child: mark(part)),
    ),
  );
  final Widget words = Flexible(
    child: Builder(
      builder: (context) {
        final own = line(context);
        return Padding(
          padding: EdgeInsets.only(top: own < size ? (size - own) / 2 : 0),
          child: weWords(label, style: style),
        );
      },
    ),
  );
  return WePressable(
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: after ? [words, control] : [control, words],
    ),
  );
}

/// A checkbox: a thin round ring, green with a white tick when it is on.
///
/// With [tristate], null is a third value, drawn as a bar. In a [WeField]
/// with an error its ring is red.
///
/// ```dart
/// WeCheckbox(
///   value: done,
///   label: const Text('Send a copy to the client'),
///   onChanged: (value) => setState(() => done = value!),
/// )
/// ```
///
/// {@category Inputs}
class WeCheckbox extends StatelessWidget {
  /// A checkbox at [value].
  const WeCheckbox({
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

  /// Its look over [WeThemeData.checkboxStyle]: the ground, the ring, the tick
  /// ([WeStyle.iconColor]), the words and the cursor.
  final WeStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).checkboxStyle];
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
      mouseCursor: WePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) => _labelled(
        context,
        layers,
        states,
        label,
        (part) => WeTick(part: part, on: value ?? false, mixed: value == null),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// One of a group of choices: its words, and a green tick after them when it is
/// chosen. Without words it is a round tick, as a checkbox.
///
/// [WeRadioGroup] gives a whole group its rows, its arrows and its name.
///
/// {@category Inputs}
class WeRadio<T> extends StatelessWidget {
  /// The choice [value] of a group at [groupValue].
  const WeRadio({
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

  /// Its look over [WeThemeData.radioStyle]: the tick ([WeStyle.iconColor]),
  /// the words and the cursor.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).radioStyle];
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
      mouseCursor: WePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) {
        final row = WeRowPlace.maybeOf(context) != null;
        final control = _labelled(
          context,
          layers,
          states,
          label,
          (part) => label == null
              ? WeTick(part: part, on: on)
              : WeChosenTick(part: part, on: on),
          after: true,
        );
        return label == null || row
            ? control
            : WePart(
                context,
                layers,
                states,
              ).surface(const WeFace(), child: control);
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A group of choices of which one holds: rows with a green tick at the end of
/// the chosen one, one stop for the keyboard, with the arrows moving in it.
///
/// Along the page (a [direction] of [Axis.horizontal]) they are words with a
/// round tick before them.
///
/// {@category Inputs}
class WeRadioGroup<T> extends StatelessWidget {
  /// The choices [options], at [groupValue].
  const WeRadioGroup({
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

  /// Each choice's look over [WeThemeData.radioStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final down = direction == Axis.vertical;
    final choices = [
      for (final option in options)
        _GroupRadio<T>(
          option: option,
          chosen: option == groupValue,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: itemBuilder?.call(context, option) ?? Text(labelOf(option)),
          row: down,
          style: style,
        ),
    ];
    final group = RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) change?.call(value);
      },
      child: RawRadioGroupTraversal<T>(
        child: down
            ? WePanel(
                part: WePart(context, [
                  WeTheme.of(context).listGroupStyle,
                ], const {}),
                children: choices,
              )
            : WeRowPlace.none(
                child: RawChipGroup(spacing: 24, children: choices),
              ),
      ),
    );
    return weField(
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
    required this.row,
    required this.style,
  });

  final T option;
  final bool chosen;
  final bool enabled;
  final Widget label;
  final bool row;
  final WeStyle? style;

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
    final layers = [widget.style, WeTheme.of(context).radioStyle];
    final group = RadioGroup.maybeOf<T>(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.option,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (_) =>
              WePart.cursor(layers, enabled: widget.enabled) ??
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
          final states = {
            ...radio.states,
            if (radio.downPosition != null) WidgetState.pressed,
            if (widget.chosen) WidgetState.selected,
            if (wrong) WidgetState.error,
          };
          return Semantics(
            validationResult: wrong
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            // The tick, its words and the room between them take the press.
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: _labelled(
                context,
                layers,
                states,
                widget.label,
                (part) => widget.row
                    ? WeChosenTick(part: part, on: widget.chosen)
                    : WeTick(part: part, on: widget.chosen),
                after: widget.row,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The track and the knob of a switch at [value]. Not exported.
Widget weSwitchFace(BuildContext context, WePart part, {required bool value}) {
  final c = part.colors;
  final calm = rawReduceMotionOf(context);
  return Opacity(
    opacity: part.isDisabled ? 0.1 : 1,
    child: part.surface(
      WeFace(
        fill: value ? c.accent : c.line,
        veil: part.isPressed ? null : part.mask,
        radius: double.infinity,
      ),
      duration: calm ? Duration.zero : const Duration(milliseconds: 100),
      child: SizedBox(
        width: 52,
        height: 32,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: value ? 1 : 0),
          duration: calm ? Duration.zero : const Duration(milliseconds: 350),
          // Past its place and back.
          curve: const Cubic(0.4, 0.4, 0.25, 1.35),
          builder: (context, at, knob) => Stack(
            children: [
              PositionedDirectional(top: 2, start: 2 + 20 * at, child: knob!),
            ],
          ),
          child: DecoratedBox(
            decoration: RawBoxDecoration(
              color: part.look.iconColor ?? const Color(0xFFFFFFFF),
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F000000),
                  offset: Offset(0, 2),
                  blurRadius: 3,
                ),
              ],
            ),
            child: const SizedBox.square(dimension: 28),
          ),
        ),
      ),
    ),
  );
}

/// A switch: a grey track with a white knob; the track is green when it is on.
/// Its [label] stands before it.
///
/// For a row of a list that switches take a [WeListTile.toggle].
///
/// {@category Inputs}
class WeSwitch extends StatelessWidget {
  /// A switch at [value].
  const WeSwitch({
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

  /// Its look over [WeThemeData.switchStyle]: the track, the knob
  /// ([WeStyle.iconColor]), the words and the cursor.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).switchStyle];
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
      mouseCursor: WePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) => _labelled(
        context,
        layers,
        states,
        label,
        (part) => weSwitchFace(context, part, value: value),
        size: 32,
        after: true,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
