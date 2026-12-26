/// Confirmations nobody gives by accident: a block slid across a strip, and a
/// button held until it has filled.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/button_paint.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/face.dart';
import '../helpers/kit_paint.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../shapes.dart';
import '../theme.dart';
import 'feedback.dart';
import 'tag.dart' show MinimalTone;

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// The strip of a slide, and the room round the block in it; the least width of
// a button that is held.
const double _strip = MinimalChromeMetrics.controlLg, _inset = 3;
const double _holdWidth = 152;

/// Slide to confirm: a block in a strip, for a step that should never happen by
/// accident, like paying. The block goes with the finger or the mouse and fills
/// the strip behind it. At the end it confirms; let go before, it goes back.
///
/// [onConfirm] may return a Future: the block shows the work, then a check, or
/// it goes back when it fails. Done stays done; to start again, give it a new
/// key.
///
/// Without sliding: press the block, then the place that opens at the end of
/// the strip. With the keyboard, the arrow keys and End move the block and
/// Enter confirms at the end. In a right-to-left page it runs to the left.
///
/// ```dart
/// MinimalSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class MinimalSlideToConfirm extends StatelessWidget {
  /// A strip that says [label] and calls [onConfirm] at its end.
  const MinimalSlideToConfirm({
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

  /// The words in the strip: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The glyph on the block; null: a chevron.
  final Widget? icon;

  /// Whether it deletes something: what the block leaves behind it is in the
  /// destructive colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// This slide's style, over `components.confirm`.
  /// It reads `fill` (what the block leaves behind it), `foreground` (the
  /// words), `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`,
  /// `depth` and `shadows`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = minimalGrownHeight(context, _strip);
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
    final t = context.minimalTheme;
    final states = details.states;
    final so = RawStyleOf([style, t.components.confirm], states);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final (run, onRun) = _runOf(t, so, destructive: isDestructiveAction);
    final outline = so.outline(t, RawCorner.small);
    final inner = MinimalShapes.inset(outline, _inset);
    final block = height - 2 * _inset;
    final words = _confirmWords(t, so);
    final duration = MinimalMotion.of(context).base;
    return MinimalAnimatedBox(
      constraints: BoxConstraints(minHeight: height),
      decoration: minimalFrame(
        outline,
        fill: off ? t.muted : t.card,
        side: so.borderSide(
          states.contains(WidgetState.hovered) && !settled
              ? t.borderStrong
              : t.border,
          t.borderWidth,
        ),
        shadows: so.lift(t, null),
      ),
      foregroundDecoration: minimalRingFrame(
        outline,
        ring: states.contains(WidgetState.focused) ? t.ring : null,
        gapColor: minimalBackgroundColor(context),
        width: t.focusWidth,
      ),
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final at = (box.maxWidth - height) * details.progress;
          // In the middle, clear of the block at both ends; words longer than
          // that take the room up to the end the block isn't at.
          final clear = height + MinimalSpacing.s4;
          final armed = details.isArmed;
          final atEnd = settled || armed && details.progress > 0.5;
          // Armed, the block has stepped forward.
          final start = clear + (armed && !atEnd ? at : 0);
          final long =
              _widest(context, details.label, words, whole: true) +
                  (failed ? _signRoom : 0) >
              box.maxWidth - 2 * start;
          final before = !long
              ? clear
              : atEnd
              ? MinimalSpacing.s12
              : start;
          final after = long && !atEnd && !armed ? MinimalSpacing.s12 : clear;
          Widget line(Color ink) => Padding(
            padding: EdgeInsetsDirectional.only(
              start: before,
              end: after,
              top: MinimalSpacing.s4,
              bottom: MinimalSpacing.s4,
            ),
            child: ExcludeSemantics(
              child: _Words(
                details.label,
                style: words.c(ink),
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
                    ? t.textTertiary
                    : failed
                    ? t.destructiveText
                    : so.foregroundColor ?? t.foreground,
              ),
              if (details.progress > 0) ...[
                PositionedDirectional(
                  start: _inset,
                  top: _inset,
                  bottom: _inset,
                  width: at + block,
                  child: DecoratedBox(
                    decoration: minimalFrame(inner, fill: run),
                  ),
                ),
                // The same words in the run's own ink, where it has come.
                Positioned.fill(
                  child: ClipRect(
                    clipper: _Upto(at + height / 2, Directionality.of(context)),
                    child: Center(child: line(onRun)),
                  ),
                ),
              ],
              if (armed)
                PositionedDirectional(
                  end: _inset,
                  width: block,
                  height: block,
                  child: _EndPlace(shape: inner),
                ),
              PositionedDirectional(
                start: _inset + at,
                width: block,
                height: block,
                child: AnimatedContainer(
                  duration: duration,
                  decoration: minimalFrame(
                    inner,
                    fill: off ? t.muted : t.card,
                    side: minimalLineSide(off ? t.border : run, t.borderWidth),
                  ),
                  foregroundDecoration: minimalStateLayer(t, inner, {
                    if (!settled)
                      for (final state in states)
                        if (state == WidgetState.hovered ||
                            state == WidgetState.pressed)
                          state,
                  }, inside: true),
                  child: Center(child: _sign(context, t, details.state, off)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // What is on the block: which way, the work, and that it is done.
  Widget _sign(
    BuildContext context,
    MinimalThemeData t,
    RawWorkState state,
    bool off,
  ) => switch (state) {
    RawWorkState.working => const ExcludeSemantics(
      child: MinimalCircularProgressIndicator(
        size: MinimalIconSize.i16,
        tone: MinimalTone.neutral,
      ),
    ),
    _ => minimalGlyph(
      state == RawWorkState.done
          ? const MinimalGlyph(RawGlyph.check)
          : icon ?? const MinimalGlyph(RawGlyph.chevronEnd),
      size: MediaQuery.textScalerOf(context).scale(MinimalIconSize.i16),
      color: off ? t.textTertiary : t.foreground,
    ),
  };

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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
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
/// MinimalHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class MinimalHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const MinimalHoldToConfirm({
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

  /// The glyph before the words; null: none.
  final Widget? icon;

  /// Whether it deletes something: its words, and what fills it, are in the
  /// destructive colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// This button's style, over `components.confirm`.
  /// It reads `fill` (what fills it), `foreground` (its glyph and words),
  /// `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`, `depth`
  /// and `shadows`.
  final MinimalStyle? style;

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
    final t = context.minimalTheme;
    final states = details.states;
    final so = RawStyleOf([style, t.components.confirm], states);
    final off = states.contains(WidgetState.disabled);
    final state = details.state;
    final (run, onRun) = _runOf(t, so, destructive: isDestructiveAction);
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final outline = so.outline(t, RawCorner.small);
    final ink = off
        ? t.textTertiary
        : so.foregroundColor ??
              (isDestructiveAction || state == RawWorkState.failed
                  ? t.destructiveText
                  : t.foreground);
    final glyph = MediaQuery.textScalerOf(context).scale(MinimalIconSize.i16);
    final height = minimalGrownHeight(
      context,
      t.density.height(MinimalChromeMetrics.control),
    );

    // The mark and the words, as wide as the words at rest, so that a word of
    // help in their place moves nothing beside the button.
    Widget content(Color ink) {
      final words = _confirmWords(t, so).c(ink);
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon == null ? null : minimalGlyph(icon!, size: glyph, color: ink),
        RawWorkState.done => MinimalGlyph(
          RawGlyph.check,
          size: glyph,
          color: ink,
        ),
        RawWorkState.failed => MinimalGlyph(
          RawGlyph.error,
          size: glyph,
          color: ink,
        ),
        _ => MinimalCircularProgressIndicator(
          size: MinimalIconSize.i16,
          style: MinimalStyle(
            foregroundColor: WidgetStatePropertyAll(ink),
            backgroundColor: WidgetStatePropertyAll(ink.withValues(alpha: 0.3)),
          ),
        ),
      };
      Widget line(Widget? sign, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sign != null) ...[
            sign,
            const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
          ],
          Flexible(child: _Words(text, style: words)),
        ],
      );
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MinimalSpacing.s12,
          vertical: MinimalSpacing.s4,
        ),
        child: ExcludeSemantics(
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
              line(sign, details.label),
            ],
          ),
        ),
      );
    }

    return MinimalTapBand(
      childHeight: height,
      child: MinimalAnimatedBox(
        constraints: BoxConstraints(minWidth: _holdWidth, minHeight: height),
        decoration: minimalFrame(
          outline,
          fill: off ? t.muted : t.card,
          side: so.borderSide(
            share > 0 && !off ? run : t.border,
            t.borderWidth,
          ),
          shadows: so.lift(t, null),
        ),
        foregroundDecoration: minimalStateLayer(t, outline, {
          for (final own in states)
            if (own != WidgetState.pressed &&
                (own != WidgetState.hovered || share == 0))
              own,
        }, gapColor: minimalBackgroundColor(context)),
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            content(ink),
            if (share > 0)
              Positioned.fill(
                child: minimalClip(
                  outline,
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

TextStyle _confirmWords(MinimalThemeData t, RawStyleOf so) =>
    t.body.medium.merge(so.textStyle);

// What fills the strip or the button, and the ink on it.
(Color, Color) _runOf(
  MinimalThemeData t,
  RawStyleOf so, {
  required bool destructive,
}) {
  final (own, onOwn) = destructive
      ? minimalDangerFill(t)
      : (t.primary, t.primaryForeground);
  final given = so.backgroundColor;
  return given == null
      ? (own, onOwn)
      : (given, RawPalette.readableTone(onOwn, on: [given], ratio: 4.5));
}

// The place at the end that confirms, once the block was pressed.
class _EndPlace extends StatelessWidget {
  const _EndPlace({required this.shape});

  final OutlinedBorder shape;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MinimalMotion.of(context).slow,
      curve: MinimalMotion.of(context).curve,
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
      child: DecoratedBox(
        decoration: minimalFrame(
          shape,
          fill: t.muted,
          side: minimalLineSide(t.foreground, t.borderWidth),
        ),
        child: Center(
          child: MinimalGlyph(
            RawGlyph.check,
            size: MediaQuery.textScalerOf(context).scale(MinimalIconSize.i16),
            color: t.foreground,
          ),
        ),
      ),
    );
  }
}

// What the sign of a failed step takes beside the words.
const double _signRoom = MinimalIconSize.i16 + MinimalChromeMetrics.iconGap;

// How wide [text]'s widest word is as it is drawn; with [whole], all of it.
double _widest(
  BuildContext context,
  String text,
  TextStyle style, {
  bool whole = false,
}) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  );
  final drawn = DefaultTextStyle.of(context).style.merge(style);
  var widest = 0.0;
  for (final word in whole ? [text] : text.split(RegExp(r'\s+'))) {
    painter
      ..text = TextSpan(text: word, style: drawn)
      ..layout();
    widest = math.max(widest, painter.width);
  }
  painter.dispose();
  return widest;
}

// The words in the middle of a strip or a button, on as many lines as large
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
    final scaler = MediaQuery.textScalerOf(context);
    var fitted = scaler;
    if (room case final room?) {
      final widest = _widest(context, text, style);
      final most = room - (failed ? _signRoom : 0) - 1;
      final size = style.fontSize ?? 14;
      if (widest > most && most > 1) {
        fitted = TextScaler.linear(scaler.scale(size) / size * most / widest);
      }
    }
    final words = minimalCapLabel(
      Text(text, textAlign: TextAlign.center, textScaler: fitted, style: style),
    );
    if (!failed) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MinimalGlyph(
          RawGlyph.error,
          size: MinimalIconSize.i16,
          color: style.color,
        ),
        const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
        Flexible(child: words),
      ],
    );
  }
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
