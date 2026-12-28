/// Slide to confirm and hold to confirm: a step that should not happen by accident.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'ink.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/cap_label.dart';
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/glyph.dart';
import 'parts/glyph_box.dart';
import 'parts/lettering.dart';
import 'parts/style_guard.dart';
import 'parts/track.dart';
import 'parts/whole_words.dart';
import 'press.dart';
import 'styled.dart';
import 'tell.dart';
import 'theme.dart';
import 'parts/geometry.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a knob pushed along a track to its end, for a step that should
/// not happen by accident. It draws speed lines behind it; let go before the end,
/// it runs back.
///
/// [onConfirm] may return a Future: the knob waits at the end, then shows a check, or runs back
/// with a word that it failed. Done stays
/// done; to start again, give it a new key.
///
/// Without sliding: press the knob, then its place at the end. With the
/// keyboard, the arrow keys and End move the knob and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// ComicSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class ComicSlideToConfirm extends StatelessWidget {
  /// A track that asks for [label].
  const ComicSlideToConfirm({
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

  /// The words in the track: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The icon on the knob; null: an arrow to the end.
  final Widget? icon;

  /// Whether it takes something away: what is behind the knob is the theme's
  /// danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  /// This part's style, over [ComicComponentThemes.confirmStyle].
  ///
  /// Reads only `fill` (behind the knob), `foreground` (the words), `edge`,
  /// `side`, `shape`, `borderRadius`, `corners`, `textStyle` and `depth`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final height = math.max(_track, _wordsHeight(context, t));
    final extent = height;
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: extent,
      builder: (context, details) => _draw(context, details, height),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final states = details.states;
    final look = comicStyleOf([style, t.components.confirmStyle], states);
    final direction = Directionality.of(context);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final rim = comicBorderSide(t, look, c.darkModeLine, 3);
    final behind =
        look.backgroundColor ??
        (isDestructiveAction ? c.tones.danger : c.primary);
    final onBehind = look.backgroundColor != null
        ? comicColorOn(behind, c.text, [c.card, c.onPaper, c.paper])
        : isDestructiveAction
        ? c.card
        : c.onPrimary;
    final words = _lettering(context, t, details.label, look);
    final track = AnimatedComicShape(
      shape: comicPartShape(t, look, RawCorner.small),
      builder: (context, shape) {
        final outline = (shape ?? const RoundedRectangleBorder());
        return ComicStateDecoration(
          decoration: ShapeDecoration(
            color: c.card,
            shape: outline.copyWith(side: rim),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: LayoutBuilder(
              builder: (context, box) {
                final at = (box.maxWidth - height) * details.progress;
                // In the middle, clear of the knob at both ends; words longer
                // than that take the room up to the end the knob isn't at.
                final clear = height + ComicSpace.tight;
                final armed = details.isArmed;
                final atEnd = settled || armed && details.progress > .5;
                final start = clear + (armed && !atEnd ? at : 0);
                final long =
                    _widthOf(context, words.$1, words.$2) +
                        (failed ? _sign + ComicSpace.close : 0) >
                    box.maxWidth - 2 * start;
                final before = !long
                    ? clear
                    : atEnd
                    ? ComicSpace.gap
                    : start;
                final after = long && !atEnd && !armed ? ComicSpace.gap : clear;
                Widget line(Color color) => Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: before,
                    end: after,
                    top: ComicSpace.close,
                    bottom: ComicSpace.close,
                  ),
                  child: ExcludeSemantics(
                    child: _Words(
                      words.$1,
                      style: words.$2.copyWith(color: color),
                      sign: failed
                          ? ComicGlyph(
                              RawGlyph.error,
                              size: _sign,
                              color: color,
                            )
                          : null,
                    ),
                  ),
                );
                // What is filled goes round the knob, to its far side; it grows
                // from the start as the knob leaves it.
                final reach = settled
                    ? box.maxWidth
                    : at + height * math.min(1, details.progress / .08);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    line(
                      failed ? c.tones.danger : look.foregroundColor ?? c.text,
                    ),
                    if (details.progress > 0)
                      Positioned.fill(
                        child: ClipPath(
                          clipper: ShapeBorderClipper(
                            shape: outline.copyWith(side: BorderSide.none),
                            textDirection: direction,
                          ),
                          child: ClipRect(
                            clipper: _Upto(reach, direction),
                            child: CustomPaint(
                              painter: _SpeedLines(
                                behind,
                                onBehind,
                                knob: at + height / 2,
                                strength: settled
                                    ? 0
                                    : math.min(1, details.progress * 4),
                                direction: direction,
                              ),
                              child: Center(child: line(onBehind)),
                            ),
                          ),
                        ),
                      ),
                    if (armed)
                      PositionedDirectional(
                        end: _inset,
                        top: _inset,
                        bottom: _inset,
                        width: height - 2 * _inset,
                        child: _place(context),
                      ),
                    PositionedDirectional(
                      start: at + _inset,
                      top: _inset,
                      bottom: _inset,
                      width: height - 2 * _inset,
                      child: Center(child: _knob(context, details, look)),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
    return ComicScreened(on: off, child: track);
  }

  // The place that confirms, once the knob was pressed: a round of printed dots
  // with a check in it.
  Widget _place(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    return Center(
      child: SizedBox.square(
        dimension: _disc,
        child: CustomPaint(
          painter: _Round(
            c.card,
            c.darkModeLine,
            c.shade,
            t.screen,
            MediaQuery.devicePixelRatioOf(context),
          ),
          child: Center(
            child: ComicGlyph(RawGlyph.check, size: _sign, color: c.text),
          ),
        ),
      ),
    );
  }

  // The slider's thumb, larger, on its hard print: pressed, it sinks onto it.
  Widget _knob(
    BuildContext context,
    RawConfirmDetails details,
    RawStyleOf look,
  ) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final states = details.states;
    final shape = t.shapes.full;
    final ink = c.onCaption;
    return ComicPlated(
      down:
          states.contains(WidgetState.pressed) ||
          details.state == RawWorkState.done,
      shape: shape,
      depth: look.depth,
      child: ComicHighlight(
        states: {if (states.contains(WidgetState.focused)) WidgetState.focused},
        shape: shape,
        printed: true,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: c.caption,
            shape: shape.copyWith(
              side: BorderSide(
                color: c.darkModeLine,
                width: t.borderWidth(2.5),
              ),
            ),
          ),
          child: SizedBox.square(
            dimension: _disc,
            child: Center(
              child: switch (details.state) {
                RawWorkState.working => ExcludeSemantics(
                  child: ComicCircularProgressIndicator(
                    size: _sign,
                    color: ink,
                  ),
                ),
                RawWorkState.done => ComicGlyph(
                  RawGlyph.check,
                  size: _sign,
                  color: ink,
                ),
                _ => ComicGlyphBox(
                  icon ?? const ComicGlyph(RawGlyph.forward),
                  size: _sign,
                  color: ink,
                ),
              },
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a button pressed down onto its print while printed dots swell
/// over it until they run together, for a step that takes something away. Let go
/// before, they shrink back.
///
/// [onConfirm] may return a Future: the button shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// ComicHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class ComicHoldToConfirm extends StatelessWidget {
  /// A button that asks for [label].
  const ComicHoldToConfirm({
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

  /// Whether it takes something away: its words, and what fills it, are the
  /// theme's danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  /// This part's style, over [ComicComponentThemes.confirmStyle].
  ///
  /// Reads only `fill` (what the button fills with), `foreground` (the words),
  /// `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final ComicStyle? style;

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
    final t = ComicTheme.of(context);
    final c = t.colors;
    final states = details.states;
    final state = details.state;
    final look = comicStyleOf([style, t.components.confirmStyle], states);
    final direction = Directionality.of(context);
    final off = states.contains(WidgetState.disabled);
    final danger = isDestructiveAction || state == RawWorkState.failed;
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final fill = look.backgroundColor ?? (danger ? c.tones.danger : c.primary);
    final onFill = look.backgroundColor != null
        ? comicColorOn(fill, c.text, [c.card, c.onPaper, c.paper])
        : danger
        ? c.card
        : c.onPrimary;
    final ink = look.foregroundColor ?? (danger ? c.tones.danger : c.text);
    final rim = comicBorderSide(t, look, c.darkModeLine, 3);

    Widget line(Color color) {
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon == null ? null : ComicGlyphBox(icon!, size: _sign, color: color),
        RawWorkState.done => ComicGlyph(
          RawGlyph.check,
          size: _sign,
          color: color,
        ),
        RawWorkState.failed => ComicGlyph(
          RawGlyph.error,
          size: _sign,
          color: color,
        ),
        _ => ComicCircularProgressIndicator(size: _sign, color: color),
      };
      final rest = _lettering(context, t, label, look);
      final now = _lettering(context, t, details.label, look);
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ComicSpace.gap,
          vertical: ComicSpace.close,
        ),
        child: ExcludeSemantics(
          // As wide as the words at rest, so that a word of help in their place
          // moves nothing beside the button.
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(
                visible: false,
                child: _Words(
                  rest.$1,
                  style: rest.$2,
                  sign: icon == null ? null : const SizedBox.square(),
                ),
              ),
              _Words(
                now.$1,
                style: now.$2.copyWith(color: color),
                sign: sign,
              ),
            ],
          ),
        ),
      );
    }

    return RawTapTargetPadding(
      minSize: comicTargetSizeOf(context, look),
      child: ComicScreened(
        on: off,
        child: AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.small),
          builder: (context, shape) {
            final outline = shape ?? const RoundedRectangleBorder();
            return ComicPlated(
              down: states.contains(WidgetState.pressed) || share > 0,
              shape: outline,
              depth: off ? 0 : look.depth,
              shadows: look.shadows,
              child: ComicHighlight(
                states: states,
                shape: outline,
                tint: !off && share == 0,
                printed: true,
                child: ComicStateDecoration(
                  decoration: ShapeDecoration(
                    color: c.card,
                    shape: outline.copyWith(side: rim),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: _holdWidth,
                      minHeight: ComicTrack.fieldHeight(context),
                    ),
                    child: Stack(
                      fit: StackFit.passthrough,
                      children: [
                        Center(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: line(ink),
                        ),
                        if (share > 0)
                          Positioned.fill(
                            child: Padding(
                              padding: EdgeInsets.all(rim.width),
                              child: ClipPath(
                                clipper: ShapeBorderClipper(
                                  shape: comicInsetShape(outline, rim.width),
                                  textDirection: direction,
                                ),
                                child: CustomPaint(
                                  painter: _Swell(
                                    fill,
                                    share,
                                    t.screen,
                                    MediaQuery.devicePixelRatioOf(context),
                                    direction,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (share > 0)
                          Positioned.fill(
                            child: ClipRect(
                              clipper: _Share(share, direction),
                              child: Center(child: line(onFill)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

// The track's height, the room round the knob in it, the knob, a sign's side, and
// the least width of a button that is held.
const double _track = 56;
const double _inset = 6;
const double _disc = 38;
const double _sign = 20;
const double _holdWidth = 160;

// [words] as a button letters them, and their style.
(String, TextStyle) _lettering(
  BuildContext context,
  ComicThemeData t,
  String words,
  RawStyleOf look,
) {
  final locale = Localizations.maybeLocaleOf(context);
  return (
    comicUpper(words, locale),
    comicDisplayFor(words, t.type.button, locale: locale).merge(look.textStyle),
  );
}

// How high the track is for its words at the reader's text size: on two lines
// where the text is large.
double _wordsHeight(BuildContext context, ComicThemeData t) {
  final style = t.type.button;
  final size = comicLetteringScaler(context, style).scale(style.fontSize ?? 18);
  return size * (style.height ?? 1) + 2 * ComicSpace.near;
}

// The words in the middle of a track or a button, on as many lines as large text
// takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = ComicWholeWords(
      child: ComicCapLabel(
        child: Text(
          text,
          textAlign: TextAlign.center,
          textScaler: comicLetteringScaler(context, style),
          style: style,
        ),
      ),
    );
    final sign = this.sign;
    if (sign == null) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ComicSpace.close,
      children: [
        SizedBox.square(dimension: _sign, child: sign),
        Flexible(child: words),
      ],
    );
  }
}

// How wide [words] are on one line.
double _widthOf(BuildContext context, String words, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: words,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: comicLetteringScaler(context, style),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// What is behind the knob: a flat colour, and the lines a fast thing draws after
// it, above and below the words, each from the knob's back to a point.
class _SpeedLines extends CustomPainter {
  const _SpeedLines(
    this.fill,
    this.ink, {
    required this.knob,
    required this.strength,
    required this.direction,
  });

  final Color fill;
  final Color ink;
  final double knob;
  final double strength;
  final TextDirection direction;

  // How far down each line is, how long, and how thick at the knob.
  static const List<(double, double, double)> _lines = [
    (.16, 96, 3),
    (.27, 58, 2),
    (.75, 72, 2.5),
    (.86, 116, 3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
    if (strength <= 0) return;
    final rtl = direction == TextDirection.rtl;
    double x(double at) => rtl ? size.width - at : at;
    final paint = Paint()..color = ink;
    for (final (down, long, thick) in _lines) {
      final y = size.height * down, off = y - size.height / 2;
      const round = _disc / 2;
      final to = knob - math.sqrt(math.max(0, round * round - off * off));
      final from = math.max(0.0, to - long * strength);
      canvas.drawPath(
        Path()
          ..moveTo(x(from), y)
          ..lineTo(x(to), y - thick / 2)
          ..lineTo(x(to), y + thick / 2)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SpeedLines old) =>
      old.fill != fill ||
      old.ink != ink ||
      old.knob != knob ||
      old.strength != strength ||
      old.direction != direction;
}

// A round of printed dots in an ink line.
class _Round extends CustomPainter {
  const _Round(this.fill, this.line, this.dot, this.screen, this.dpr);

  final Color fill;
  final Color line;
  final Color dot;
  final ComicScreen screen;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final round = Path()..addOval(Offset.zero & size);
    canvas.drawPath(round, comicFillPaint(fill));
    screen.paintPath(canvas, round, dot, dpr: dpr, pitch: 7, radius: 1.4);
    canvas.drawOval(
      (Offset.zero & size).deflate(1.25),
      comicStrokePaint(line, 2.5),
    );
  }

  @override
  bool shouldRepaint(_Round old) =>
      old.fill != fill ||
      old.line != line ||
      old.dot != dot ||
      old.screen != screen ||
      old.dpr != dpr;
}

// A colour coming over a face from its start as a printer makes a shade: small
// dots first, larger ones behind them, then all of it.
class _Swell extends CustomPainter {
  const _Swell(this.color, this.share, this.screen, this.dpr, this.direction);

  final Color color;
  final double share;
  final ComicScreen screen;
  final double dpr;
  final TextDirection direction;

  static const double _pitch = 7;
  static const List<double> _dots = [2.9, 2.2, 1.5, .9];

  @override
  void paint(Canvas canvas, Size size) {
    final rtl = direction == TextDirection.rtl;
    Rect run(double from, double to) => rtl
        ? Rect.fromLTRB(size.width - to, 0, size.width - from, size.height)
        : Rect.fromLTRB(from, 0, to, size.height);
    final full = size.width * share;
    canvas.drawRect(run(0, full), Paint()..color = color);
    if (share >= 1) return;
    const step = _pitch * 2;
    for (final (i, radius) in _dots.indexed) {
      final from = full + i * step;
      if (from >= size.width) break;
      final box = run(from, math.min(from + step, size.width));
      canvas
        ..save()
        ..clipRect(box);
      // The whole face's grid, so that the dots stand still as they swell.
      screen.paint(
        canvas,
        Offset.zero & size,
        color,
        dpr: dpr,
        pitch: _pitch,
        radius: radius,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Swell old) =>
      old.color != color ||
      old.share != share ||
      old.screen != screen ||
      old.dpr != dpr ||
      old.direction != direction;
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

// The first [share] of a box, from the start.
class _Share extends CustomClipper<Rect> {
  const _Share(this.share, this.direction);

  final double share;
  final TextDirection direction;

  @override
  Rect getClip(Size size) => _Upto(size.width * share, direction).getClip(size);

  @override
  bool shouldReclip(_Share old) =>
      old.share != share || old.direction != direction;
}
