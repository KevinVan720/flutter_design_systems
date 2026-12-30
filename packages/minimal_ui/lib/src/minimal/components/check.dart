import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/field.dart' show MinimalFieldErrorScope;
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../theme.dart';
import 'pressable.dart';
import '../helpers/pointer_tint.dart';

/// A checkbox, for a choice or a fact, such as agreeing or picking rows. Use a
/// [MinimalSwitch] for a setting that changes at once.
///
/// Without a label beside it, give it a [semanticLabel]. To only show a tick,
/// use a [MinimalCheckMark].
///
/// ```dart
/// MinimalCheckbox(value: done, semanticLabel: 'Meditate', onChanged: (v) => setState(() => done = v))
/// ```
class MinimalCheckbox extends StatelessWidget {
  /// A checkbox that is checked when [value] is true.
  const MinimalCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 16,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.invalid = false,
    this.mixed = false,
  });

  /// Whether it is checked.
  final bool value;

  /// Whether it is partly checked, as for "Select all" with some selected.
  /// Pressing it calls [onChanged] with the opposite of [value].
  final bool mixed;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Its width and height.
  final double size;

  /// The name for a screen reader. Leave it null in a [MinimalFormField], whose
  /// label is read.
  final String? semanticLabel;

  /// Its style, over [MinimalComponentThemes.checkbox]. `foregroundColor` is
  /// the tick's colour.
  ///
  /// Doesn't use `padding`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Whether its value is wrong: the border is red. A [MinimalFormField] around
  /// it does this for you and shows the error text.
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final onChanged = this.onChanged;
    final wrong = invalid || MinimalFieldErrorScope.of(context);
    final layers = <MinimalStyle?>[style, t.components.checkbox];
    final rest = RawStyleOf(layers, const {});
    final box = rest.boxSize(Size.square(size));
    return MinimalStillUnderPointer(
      child: MinimalPressable(
        onPressed: onChanged == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onChanged(!value);
              },
        enabled: onChanged != null,
        shape: _outline(t, rest, box),
        // A bare mark stands on its start keyline, its target growing
        // toward the end (a list row's trailing slot says the end).
        tapAlignment:
            MinimalTapAlignment.maybeOf(context) ??
            AlignmentDirectional.centerStart,
        style: rest.press,
        semanticLabel: semanticLabel,
        checked: value && !mixed,
        mixed: mixed,
        focusNode: focusNode,
        autofocus: autofocus,
        invalid: wrong,
        builder: (context, states) => _CheckFace(
          value: value || mixed,
          mixed: mixed,
          box: box,
          layers: layers,
          states: {...states, if (value || mixed) WidgetState.selected},
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DoubleProperty('size', size, defaultValue: 16))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'));
  }
}

/// The box of a checkbox that can't be pressed, for a row that is itself the
/// control.
///
/// ```dart
/// MinimalCheckMark(value: picked)
/// ```
class MinimalCheckMark extends StatelessWidget {
  /// A box that is checked when [value] is true.
  const MinimalCheckMark({
    super.key,
    required this.value,
    this.size = 16,
    this.semanticLabel,
    this.style,
  });

  /// Whether it is checked.
  final bool value;

  /// Its width and height.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MinimalComponentThemes.checkbox].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
  /// `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final layers = <MinimalStyle?>[style, t.components.checkbox];
    return Semantics(
      checked: value,
      label: semanticLabel,
      child: _CheckFace(
        value: value,
        box: RawStyleOf(layers, const {}).boxSize(Size.square(size)),
        layers: layers,
        states: {if (value) WidgetState.selected},
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(DoubleProperty('size', size, defaultValue: 16))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The shape of the box, its corners at most 5 so that it doesn't look like a
/// radio.
OutlinedBorder _outline(MinimalThemeData t, RawStyleOf so, Size box) =>
    so.shape ??
    so.radiusOutline(t) ??
    minimalScaled(
      so.corners == null
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(math.min(t.smallRadius, 5)),
            )
          : minimalCornersOutline(t, so.corners, RawCorner.extraSmall),
      box.shortestSide / 16,
    );

/// The box and its tick.
class _CheckFace extends StatelessWidget {
  const _CheckFace({
    required this.value,
    this.mixed = false,
    required this.box,
    required this.layers,
    required this.states,
  });

  final bool value;
  final bool mixed;
  final Size box;
  final List<MinimalStyle?> layers;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final duration = MinimalMotion.of(context).fast;
    final so = RawStyleOf(layers, states);
    return AnimatedContainer(
      duration: duration,
      curve: MinimalMotion.of(context).curve,
      width: box.width,
      height: box.height,
      decoration: minimalFrame(
        _outline(t, so, box),
        fill: so.backgroundColor ?? (value ? t.primary : t.card),
        // The edge keeps its width in both states so the square never
        // changes size as it fills. Idle, it is the control edge (3:1 on
        // every ground), never a hairline an empty box would vanish into.
        side: so.borderSide(
          states.contains(WidgetState.error)
              ? t.destructive
              : value
              ? t.primary
              : t.input,
          t.borderWidth,
        ),
      ),
      child: AnimatedOpacity(
        opacity: value ? 1 : 0,
        duration: duration,
        curve: MinimalMotion.of(context).curve,
        child: CustomPaint(
          painter: _TickPainter(
            so.foregroundColor ?? t.primaryForeground,
            t.iconStroke,
            mixed: mixed,
          ),
          size: box,
        ),
      ),
    );
  }
}

/// Paints the tick, or the dash of a partly checked box.
class _TickPainter extends CustomPainter {
  const _TickPainter(this.color, this.stroke, {this.mixed = false});

  final Color color;
  final double stroke;

  // A dash across the middle (Lucide's minus) instead of the tick.
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = mixed
        ? (Path()
            ..moveTo(w * 0.3, h * 0.5)
            ..lineTo(w * 0.7, h * 0.5))
        : (Path()
            ..moveTo(w * 0.26, h * 0.52)
            ..lineTo(w * 0.43, h * 0.68)
            ..lineTo(w * 0.75, h * 0.34));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        // Lucide's 1.75 stroke is drawn on a 24 grid; a 16 px square wants
        // it at about that weight, so it scales with the side.
        ..strokeWidth = stroke * w / 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.color != color || old.stroke != stroke || old.mixed != mixed;
}
