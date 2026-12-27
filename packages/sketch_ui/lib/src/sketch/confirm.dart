/// Confirmations nobody gives by accident: a knob pushed along its track, the way
/// behind it hatched stroke by stroke, and a key that is hatched full while it is
/// held.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'parts/dashed_box.dart';
import 'parts/hatching.dart';
import 'parts/spring.dart';
import 'parts/styled.dart';
import 'parts/whole_words.dart';
import 'parts/words.dart';
import 'pencil.dart';
import 'theme.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// A slide's height, the paper left round its knob, and the least width of a key
// that is held.
const double _track = 52, _rim = 4, _holdWidth = 170;

/// Slide to confirm: a knob on a track of paper, for a step that should never
/// happen by accident, like paying. The knob goes with the finger or the mouse,
/// and the way behind it is hatched in [SketchColors.accent] stroke by stroke. At
/// the end it confirms; let go before, it runs back and the strokes with it.
///
/// [onConfirm] may return a Future: the knob shows the work, then a tick, or it
/// runs back when it fails. Done stays done; to start again, give it a new key.
///
/// Without sliding: press the knob, then the dashed place at the end of the
/// track. With the keyboard, the arrow keys and End move the knob and Enter
/// confirms at the end. In a right-to-left page it runs to the left.
///
/// ```dart
/// SketchSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
///
/// {@category Forms}
class SketchSlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const SketchSlideToConfirm({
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

  /// The glyph on the knob; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: the knob and the strokes behind it are danger
  /// red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes the keyboard's focus when it is first shown.
  final bool autofocus;

  /// Overrides, over [SketchThemeData.confirmStyle]: `fill` the knob and the
  /// strokes behind it, `foreground` the words.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `textStyle` and `shadows`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = sketchGrownHeight(context, _track);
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
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final focused = states.contains(WidgetState.focused);
    final done = details.state == RawWorkState.done;
    final failed = details.state == RawWorkState.failed;
    final seed = sketchSeed(label);
    final ink = done
        ? c.success
        : layered.backgroundColor ??
              (isDestructiveAction ? c.danger : c.accent);
    final paper = off ? c.disabledFill : c.sunk;
    final track = sketchDecoration(
      theme,
      layered,
      SketchDecoration(
        edge: off
            ? c.disabledLine
            : done
            ? c.success
            : focused
            ? c.accent
            : c.pencil,
        stroke: theme.stroke,
        emphasis: focused && !off ? 1 : 0,
        radii: BorderRadius.circular(height / 2),
      ),
      corners: const RawCorners.all(RawCorner.full),
      size: Size(height * 5, height),
    ).copyWith(fill: paper);
    final knob = height - 2 * _rim;
    final words = theme.textTheme.label
        .merge(layered.textStyle)
        .copyWith(
          color: off
              ? c.disabledText
              : failed
              ? c.danger
              : layered.foregroundColor ?? c.text,
        );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: SketchFrame(
        seed: seed,
        decoration: track,
        child: LayoutBuilder(
          builder: (context, box) {
            final at = (box.maxWidth - height) * details.progress;
            final armed = details.isArmed;
            final atEnd =
                done ||
                details.state == RawWorkState.working ||
                armed && details.progress > 0.5;
            // In the middle, clear of the knob at both ends; words longer than
            // that take the room up to the end the knob isn't at.
            final clear = height + _rim;
            final start = clear + (armed && !atEnd ? at : 0);
            final long =
                _width(context, details.label, words) +
                    (failed ? _signRoom(context) : 0) >
                box.maxWidth - 2 * start;
            return SketchSpringValue(
              value: done ? 1 : 0,
              spring: theme.motion.stateSpring,
              // Done, the rest of the track is hatched as well.
              builder: (context, all, child) => SketchHatching(
                decoration: track,
                color: ink,
                seed: seed,
                share: details.progress <= 0
                    ? 0
                    : _between(
                        SketchHatching.shareAt(
                          at + height,
                          Size(box.maxWidth, height),
                        ),
                        1,
                        all,
                      ),
                // No stroke gets past the knob that lays it.
                end: _between(at + height / 2, box.maxWidth, all),
                child: child,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: !long
                          ? clear
                          : atEnd
                          ? SketchSpacing.regular
                          : start,
                      end: long && !atEnd && !armed
                          ? SketchSpacing.regular
                          : clear,
                      top: SketchSpacing.small,
                      bottom: SketchSpacing.small,
                    ),
                    child: ExcludeSemantics(
                      child: SketchSpared(
                        color: paper,
                        seed: seed,
                        shown: details.progress > 0,
                        child: _Words(
                          details.label,
                          style: words,
                          failed: failed,
                        ),
                      ),
                    ),
                  ),
                  if (armed)
                    PositionedDirectional(
                      end: _rim,
                      width: knob,
                      height: knob,
                      child: _Place(ink: ink, seed: seed),
                    ),
                  PositionedDirectional(
                    start: _rim + at,
                    width: knob,
                    height: knob,
                    child: _knob(context, details, ink, seed),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // A disc filled in with the pencil; paper again once there is work to show.
  Widget _knob(
    BuildContext context,
    RawConfirmDetails details,
    Color ink,
    int seed,
  ) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final off = states.contains(WidgetState.disabled);
    final pushed = states.contains(WidgetState.pressed);
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final scaler = MediaQuery.textScalerOf(context);
    return SketchFrame(
      seed: seed ^ 0x6b6e6f62,
      spring: pushed ? theme.motion.pressSpring : theme.motion.releaseSpring,
      decoration: SketchDecoration(
        round: true,
        fill: off
            ? c.disabledFill
            : settled
            ? c.surface
            : ink,
        edge: off ? c.disabledLine : ink,
        stroke: theme.stroke,
        emphasis: off ? 0 : 1,
        overlay: off || settled
            ? null
            : pushed
            ? c.pressOverlay
            : states.contains(WidgetState.hovered)
            ? c.hoverOverlay
            : null,
      ),
      child: Center(
        child: details.state == RawWorkState.done
            ? sketchGlyph(
                context,
                RawGlyph.check,
                size: scaler.scale(22),
                color: ink,
              )
            : settled
            ? SketchWorkMark(
                state: details.state,
                size: scaler.scale(22),
                semanticLabel: '',
              )
            : sketchIconAt(
                icon ?? sketchGlyph(context, RawGlyph.forward),
                size: scaler.scale(20),
                color: off
                    ? c.disabledText
                    : isDestructiveAction
                    ? c.onDanger
                    : c.onAccent,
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
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a key that is hatched full while it is held, stroke by
/// stroke from its start, for a step that should never happen by accident, like
/// deleting. Full, it confirms. Let go before, the strokes go again and it says
/// to keep holding.
///
/// [onConfirm] may return a Future: the key shows the work, then a tick, or says
/// that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// SketchHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
///
/// {@category Forms}
class SketchHoldToConfirm extends StatelessWidget {
  /// A key that says [label] and calls [onConfirm] once it is full.
  const SketchHoldToConfirm({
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

  /// The words on the key: what holding does.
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

  /// The glyph before the words; null: none.
  final Widget? icon;

  /// Whether it deletes something: its line, its words and the strokes that
  /// fill it are danger red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes the keyboard's focus when it is first shown.
  final bool autofocus;

  /// Overrides, over [SketchThemeData.confirmStyle]: `fill` the strokes that
  /// fill it, `foreground` its glyph and words.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `textStyle` and `shadows`.
  final SketchStyle? style;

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
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final state = details.state;
    final held =
        states.contains(WidgetState.pressed) || state == RawWorkState.working;
    final done = state == RawWorkState.done;
    final red = isDestructiveAction || state == RawWorkState.failed;
    final seed = sketchSeed(label);
    final height = sketchGrownHeight(context, theme.controlHeight);
    final box = Size(_holdWidth, height);
    final paper = off ? c.disabledFill : c.surface;
    final face = sketchDecoration(
      theme,
      layered,
      SketchDecoration(
        edge: off
            ? c.disabledLine
            : done
            ? c.success
            : red
            ? SketchColors.mix(c.danger, held ? 1 : 0.7, c.surface)
            : c.pencil,
        stroke: theme.stroke,
        // Held, the line is gone over once more.
        emphasis: held || done ? 1 : 0,
        overlay: states.contains(WidgetState.hovered) && !held && !done && !off
            ? c.hoverOverlay
            : null,
        radii: theme.radiiFor(const RawCorners.all(RawCorner.small), box),
      ),
      corners: const RawCorners.all(RawCorner.small),
      size: box,
    ).copyWith(fill: paper);
    final words = theme.textTheme.label
        .merge(layered.textStyle)
        .copyWith(
          color: off
              ? c.disabledText
              : layered.foregroundColor ?? (red && !done ? c.danger : c.text),
        );
    final glyph = MediaQuery.textScalerOf(context).scale(18);
    final sign = switch (state) {
      RawWorkState.waiting =>
        icon == null
            ? null
            : sketchIconAt(icon!, size: glyph, color: words.color),
      _ => SketchWorkMark(state: state, size: glyph, semanticLabel: ''),
    };
    Widget line(Widget? sign, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sign != null) ...[sign, const SizedBox(width: SketchSpacing.small)],
        Flexible(child: _Words(text, style: words)),
      ],
    );
    return RawTapTargetPadding(
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: _holdWidth, minHeight: height),
        child: SketchFrame(
          seed: seed,
          spring: held ? theme.motion.pressSpring : theme.motion.releaseSpring,
          decoration: face,
          child: SketchHatching(
            decoration: face,
            color: done
                ? c.success
                : layered.backgroundColor ??
                      (isDestructiveAction ? c.danger : c.accent),
            seed: seed,
            share: switch (state) {
              RawWorkState.waiting => details.progress,
              RawWorkState.working || RawWorkState.done => 1,
              _ => 0,
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: SketchSpacing.small,
              ),
              child: ExcludeSemantics(
                // As wide as the words at rest, so that a word of help in their
                // place moves nothing beside the key.
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Visibility.maintain(
                      visible: false,
                      child: line(
                        icon == null ? null : SizedBox(width: glyph),
                        label,
                      ),
                    ),
                    SketchSpared(
                      color: paper,
                      seed: seed,
                      shown: details.progress > 0,
                      child: SketchScribble(
                        shown: states.contains(WidgetState.focused),
                        seed: seed,
                        gap: 0.5,
                        band: 3,
                        color: red ? c.danger : null,
                        child: line(sign, details.label),
                      ),
                    ),
                  ],
                ),
              ),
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
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

// The place at the end that confirms: the knob's outline in dashes, and a tick.
class _Place extends StatelessWidget {
  const _Place({required this.ink, required this.seed});

  final Color ink;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 160),
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
      child: CustomPaint(
        painter: SketchDashedBox(
          color: ink,
          stroke: theme.stroke,
          roughness: theme.effects.line,
          fill: theme.colors.surface,
          seed: seed,
          round: true,
        ),
        child: Center(
          child: sketchGlyph(
            context,
            RawGlyph.check,
            size: MediaQuery.textScalerOf(context).scale(20),
            color: ink,
          ),
        ),
      ),
    );
  }
}

double _between(double a, double b, double t) => a + (b - a) * t;

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(18) + SketchSpacing.small;

double _width(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// The words on a track or a key, on as many lines as large text takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.failed = false});

  final String text;
  final TextStyle style;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final words = SketchWholeWords(
      child: RawCapCenter(
        capHeightFactor: SketchTheme.of(context).textTheme.handCapHeightFactor,
        child: Text(
          text,
          textAlign: TextAlign.center,
          textWidthBasis: TextWidthBasis.longestLine,
          style: style,
        ),
      ),
    );
    if (!failed) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        sketchGlyph(
          context,
          RawGlyph.error,
          size: MediaQuery.textScalerOf(context).scale(18),
          color: style.color,
        ),
        const SizedBox(width: SketchSpacing.small),
        Flexible(child: words),
      ],
    );
  }
}
