/// Confirmations nobody gives by accident: a knob slid along a track, and a
/// button held until it has filled.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../parts/cap_label.dart';
import '../../parts/corners.dart';
import '../../parts/measure.dart';
import '../../parts/relief.dart';
import '../../parts/sizes.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../feedback/spinner.dart';
import '../icon/icon.dart';
import '../pressable/pressable.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// The track of a slide, a switch's grown to be slid by hand, and the room
// round the knob in it.
const double _track = 40, _inset = 4;

// The least width of a button that is held.
const double _holdWidth = 152;

/// Slide to confirm: a knob on a track, for a step that should never happen by
/// accident, like paying. The knob goes with the finger or the mouse and fills
/// the track behind it. At the end it confirms; let go before, it goes back.
///
/// [onConfirm] may return a Future: the knob shows the work, then a check, or
/// it goes back when it fails. Done stays done; to start again, give it a new
/// key.
///
/// Without sliding: press the knob, then the place that opens at the end of
/// the track. With the keyboard, the arrow keys and End move the knob and
/// Enter confirms at the end. In a right-to-left page it runs to the left.
///
/// ```dart
/// Fluent2SlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class Fluent2SlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const Fluent2SlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The words on the track: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The icon on the knob; null: a chevron.
  final Widget? icon;

  /// Whether it deletes something: what the knob leaves behind it is in the
  /// danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// This slide's style, over `components.confirm`.
  /// It reads `fill` (what the knob leaves behind it), `foreground` (the
  /// words), `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`,
  /// `depth` and `shadows`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    final height = fluent2GrownHeight(context, _track);
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: height,
      builder: (context, details) => _draw(context, details, height),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final states = details.states;
    final look = Fluent2StyleOf([style, t.components.confirm], states);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final over = states.contains(WidgetState.hovered) && !settled;
    final (run, onRun) = _runOf(
      t,
      look,
      settled ? const {} : states,
      danger: isDestructiveAction,
    );
    final outline =
        look.outline(t, RawCorner.full) ??
        t.shapeScheme.corners.border(RawCorner.full);
    final inner = fluent2Within(outline, const EdgeInsets.all(_inset));
    final knob = height - 2 * _inset;
    final words = t.body1Strong.merge(look.textStyle);
    final own = off
        ? c.neutralStrokeDisabled
        : over
        ? c.neutralStrokeAccessibleHover
        : c.neutralStrokeAccessible;
    return Fluent2Plate(
      fill: off ? c.neutralBackgroundDisabled : c.neutralBackground1,
      side: fluent2Border(t, look, own),
      radius: BorderRadius.zero,
      shape: outline,
      shadows: fluent2Shadows(look, null),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: LayoutBuilder(
          builder: (context, box) {
            final at = (box.maxWidth - height) * details.progress;
            // In the middle, clear of the knob at both ends; words longer than
            // that take the room up to the end the knob isn't at.
            final clear = height + t.spacing.xs;
            final armed = details.isArmed;
            final atEnd = settled || armed && details.progress > 0.5;
            // Armed, the knob has stepped forward.
            final start = clear + (armed && !atEnd ? at : 0);
            final long =
                fluent2TextWidth(context, [
                      details.label,
                    ], DefaultTextStyle.of(context).style.merge(words)) +
                    (failed ? _signRoom : 0) >
                box.maxWidth - 2 * start;
            final before = !long
                ? clear
                : atEnd
                ? t.spacing.l
                : start;
            final after = long && !atEnd && !armed ? t.spacing.l : clear;
            Widget line(Color color) => Padding(
              padding: EdgeInsetsDirectional.only(
                start: before,
                end: after,
                top: t.spacing.xs,
                bottom: t.spacing.xs,
              ),
              child: ExcludeSemantics(
                child: _Words(
                  details.label,
                  style: words.c(color),
                  failed: failed,
                  room: box.maxWidth - before - after,
                ),
              ),
            );
            return Stack(
              alignment: Alignment.center,
              children: [
                line(
                  off
                      ? c.neutralForegroundDisabled
                      : failed
                      ? t.danger
                      : look.foregroundColor ?? c.neutralForeground1,
                ),
                if (details.progress > 0)
                  Positioned.fill(
                    child: ClipPath(
                      clipper: _RunShape(
                        outline,
                        at + height,
                        Directionality.of(context),
                      ),
                      // The same words on the run, where it has come.
                      child: ColoredBox(
                        color: run,
                        child: Center(child: line(onRun)),
                      ),
                    ),
                  ),
                if (armed)
                  PositionedDirectional(
                    end: _inset,
                    width: knob,
                    height: knob,
                    child: _EndPlace(shape: inner),
                  ),
                PositionedDirectional(
                  start: _inset + at,
                  width: knob,
                  height: knob,
                  child: _Knob(
                    shape: inner,
                    fill: off ? c.neutralForegroundDisabled : run,
                    edge: off ? c.neutralForegroundDisabled : c.neutralStroke1,
                    child: switch (details.state) {
                      RawWorkState.working => const ExcludeSemantics(
                        child: Fluent2Spinner(
                          size: Fluent2SpinnerSize.extraTiny,
                          inverted: true,
                        ),
                      ),
                      final state => fluent2IconSlot(
                        state == RawWorkState.done
                            ? const Icon(Fluent2Icons.checkmark16Filled)
                            : icon ?? const Icon(Fluent2Icons.chevronRight16),
                        size: MediaQuery.textScalerOf(context).scale(16),
                        color: off ? c.neutralBackground1 : onRun,
                      ),
                    },
                  ),
                ),
                if (states.contains(WidgetState.focused))
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Fluent2FocusRing(shape: outline),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a button that fills from its start while it is held, for a
/// step that should never happen by accident, like deleting. Full, it confirms.
/// Let go before, it empties again and says to keep holding.
///
/// [onConfirm] may return a Future: the button shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// Fluent2HoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class Fluent2HoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const Fluent2HoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.duration = const Duration(milliseconds: 1100),
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The words on the button: what holding does.
  final String label;

  /// Called once it is full; null turns it off. While the Future it returns
  /// runs, it can't be held again.
  final RawConfirmCallback? onConfirm;

  /// How long it is held.
  final Duration duration;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The icon before the words; null: none.
  final Widget? icon;

  /// Whether it deletes something: its words, and what fills it, are in the
  /// danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// This button's style, over `components.confirm`.
  /// It reads `fill` (what fills it), `foreground` (its icon and words),
  /// `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`, `depth`
  /// and `shadows`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => RawHoldToConfirm(
    label: label,
    workingLabel: workingLabel,
    doneLabel: doneLabel,
    duration: duration,
    onConfirm: onConfirm,
    onError: onError,
    focusNode: focusNode,
    autofocus: autofocus,
    builder: _draw,
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final t = context.fluent2Theme;
    final states = details.states;
    final look = Fluent2StyleOf([style, t.components.confirm], states);
    final state = details.state;
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    // A secondary button; while it fills it keeps its resting colours.
    final button = Fluent2ButtonLook(
      t,
      touch: Fluent2Layout.padded(context),
      minTapTargetSize: Fluent2Layout.hitTargetOf(context),
      growth: fluent2GrownHeight(context, 0),
      appearance: Fluent2ButtonAppearance.secondary,
      size: Fluent2ButtonSize.medium,
    );
    final own = button.colors({
      for (final one in states)
        if (one == WidgetState.disabled ||
            one == WidgetState.hovered && share == 0)
          one,
    });
    final (run, onRun) = _runOf(t, look, const {}, danger: isDestructiveAction);
    final outline =
        look.outline(t, RawCorner.small) ??
        t.shapeScheme.corners.border(RawCorner.small);
    final color = states.contains(WidgetState.disabled)
        ? own.foreground
        : look.foregroundColor ??
              (isDestructiveAction || state == RawWorkState.failed
                  ? t.danger
                  : own.foreground);

    // The mark and the words, as wide as the words at rest, so that a word of
    // help in their place moves nothing beside the button.
    Widget content(Color color) {
      final words = button.type(states, color).merge(look.textStyle).c(color);
      final size = MediaQuery.textScalerOf(context).scale(16);
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon == null
              ? null
              : fluent2IconSlot(icon!, size: size, color: color),
        RawWorkState.done => Icon(
          Fluent2Icons.checkmark16Filled,
          size: size,
          color: color,
        ),
        RawWorkState.failed => Icon(
          Fluent2Icons.errorCircle,
          size: size,
          color: color,
        ),
        _ => const Fluent2Spinner(
          size: Fluent2SpinnerSize.extraTiny,
          inverted: true,
        ),
      };
      Widget line(Widget? sign, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: t.spacing.sNudge,
        children: [
          ?sign,
          Flexible(child: _Words(text, style: words)),
        ],
      );
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: button.sidePadding,
          vertical: t.spacing.xs,
        ),
        child: ExcludeSemantics(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(
                visible: false,
                child: line(icon == null ? null : SizedBox(width: size), label),
              ),
              line(sign, details.label),
            ],
          ),
        ),
      );
    }

    return Fluent2Plate(
      fill: own.fill,
      side: fluent2Border(
        t,
        look,
        share > 0 && !states.contains(WidgetState.disabled) ? run : own.stroke,
      ),
      radius: BorderRadius.zero,
      shape: outline,
      shadows: fluent2Shadows(look, null),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: _holdWidth,
          minHeight: button.height,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            content(color),
            if (share > 0)
              Positioned.fill(
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: outline,
                    textDirection: Directionality.of(context),
                  ),
                  child: LayoutBuilder(
                    builder: (context, box) => ClipRect(
                      clipper: _Upto(
                        box.maxWidth * share,
                        Directionality.of(context),
                      ),
                      child: ColoredBox(
                        color: run,
                        child: Center(child: content(onRun)),
                      ),
                    ),
                  ),
                ),
              ),
            if (states.contains(WidgetState.focused))
              Positioned.fill(
                child: IgnorePointer(child: Fluent2FocusRing(shape: outline)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: const Duration(milliseconds: 1100),
        ),
      )
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

// What fills the track or the button, a primary button's colour, and the
// words' on it.
(Color, Color) _runOf(
  Fluent2ThemeData t,
  Fluent2StyleOf look,
  Set<WidgetState> states, {
  required bool danger,
}) {
  final own = Fluent2ButtonColors.of(
    t,
    Fluent2ButtonAppearance.primary,
    ({...states}..remove(WidgetState.disabled)).press,
    danger: danger,
  );
  final given = look.backgroundColor;
  return given == null
      ? (own.fill, own.foreground)
      : (
          given,
          RawPalette.readableTone(own.foreground, on: [given], ratio: 4.5),
        );
}

// The knob: a slider's thumb, a disc of the run's colour in the page's own.
class _Knob extends StatelessWidget {
  const _Knob({
    required this.shape,
    required this.fill,
    required this.edge,
    required this.child,
  });

  final OutlinedBorder shape;
  final Color fill, edge;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    const rim = EdgeInsets.all(3);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.colors.neutralBackground1,
        shape: shape.copyWith(
          side: BorderSide(color: edge, width: t.strokes.thin),
        ),
      ),
      child: Padding(
        padding: rim,
        child: AnimatedContainer(
          duration: Fluent2Motion.of(context, t.motion.faster),
          curve: t.motion.easyEase,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: fill,
            shape: fluent2Within(shape, rim),
          ),
          child: child,
        ),
      ),
    );
  }
}

// The place at the end that confirms, once the knob was pressed.
class _EndPlace extends StatelessWidget {
  const _EndPlace({required this.shape});

  final OutlinedBorder shape;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Fluent2Motion.of(context, t.motion.normal),
      curve: t.motion.easyEase,
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.neutralBackground3,
          shape: shape.copyWith(
            side: BorderSide(
              color: c.neutralStrokeAccessible,
              width: t.strokes.thin,
            ),
          ),
        ),
        child: Center(
          child: Icon(
            Fluent2Icons.checkmark16,
            size: MediaQuery.textScalerOf(context).scale(16),
            color: c.neutralForeground1,
          ),
        ),
      ),
    );
  }
}

// What the sign of a failed step takes beside the words.
const double _signRoom = 16 + 6;

// The words in the middle of a track or a button, on as many lines as large
// text takes. Where a word is wider than [room] all of them are drawn smaller,
// before one is broken in two.
class _Words extends StatelessWidget {
  const _Words(
    this.text, {
    required this.style,
    this.failed = false,
    this.room,
  });

  final String text;
  final TextStyle style;
  final bool failed;
  final double? room;

  @override
  Widget build(BuildContext context) {
    final most = (room ?? double.infinity) - (failed ? _signRoom : 0) - 1;
    final scale = most > 1
        ? fluent2FitScale(context, text.split(RegExp(r'\s+')), style, most)
        : 1.0;
    final words = fluent2CapCentred(
      Text(
        text,
        textAlign: TextAlign.center,
        textScaler: TextScaler.linear(scale),
        style: style,
      ),
    );
    if (!failed) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(Fluent2Icons.errorCircle, size: 16, color: style.color),
        Flexible(child: words),
      ],
    );
  }
}

// The track's own shape from the start up to [at], round the knob.
class _RunShape extends CustomClipper<Path> {
  const _RunShape(this.shape, this.at, this.direction);

  final OutlinedBorder shape;
  final double at;
  final TextDirection direction;

  @override
  Path getClip(Size size) => shape.getOuterPath(
    _Upto(at, direction).getClip(size),
    textDirection: direction,
  );

  @override
  bool shouldReclip(_RunShape old) =>
      old.shape != shape || old.at != at || old.direction != direction;
}

// What is from the start up to [at].
class _Upto extends CustomClipper<Rect> {
  const _Upto(this.at, this.direction);

  final double at;
  final TextDirection direction;

  @override
  Rect getClip(Size size) => direction == TextDirection.rtl
      ? Rect.fromLTRB(size.width - at, 0, size.width, size.height)
      : Rect.fromLTRB(0, 0, at, size.height);

  @override
  bool shouldReclip(_Upto old) => old.at != at || old.direction != direction;
}
