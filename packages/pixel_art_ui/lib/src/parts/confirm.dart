import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';
import 'kit.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a key in a well, for a step that should never happen by
/// accident, like paying. The key goes with the finger or the mouse, a pixel at
/// a time, and the well fills behind it. At the end, where a second key with a
/// check marks the place, it confirms; let go before, it runs back.
///
/// [onConfirm] may return a Future: the key shows the work, then the well is one
/// block with a check, or the key runs back when it fails. Done stays done; to
/// start again, give it a new key.
///
/// Without sliding: press the key, then the place at the end of the well. With
/// the keyboard, the arrow keys and End move the key and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// PixelSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: r'Paid $48.00',
///   onConfirm: () {},
/// )
/// ```
///
/// {@category Buttons}
class PixelSlideToConfirm extends StatelessWidget {
  /// A well that says [label] and calls [onConfirm] at its end.
  const PixelSlideToConfirm({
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

  /// The words in the well: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs, it
  /// can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The glyph on the key; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: the well fills in the danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.confirmStyle], for each state: what fills
  /// the well (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), the words
  /// (`foregroundColor`, `textStyle`), the well's outline (`sideColor`) and the
  /// key's front band (`depth`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `textStyle`, `depth` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final look = PixelStyleOf([style, theme.confirmStyle], const {});
    // The key's side with its room: a line of the words and what is round it.
    final knob = pixelLeast(
      theme,
      (pixelLineArt(context, look.text(theme.textTheme.label)) + 14).clamp(
        26,
        30,
      ),
    );
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: PixelGrid.of(context).art(knob),
      builder: (context, details) => _draw(context, details, knob),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, int knob) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final look = PixelStyleOf([style, theme.confirmStyle], details.states);
    final relief = look.relief(theme.relief);
    final band = look.band(relief.band);
    final fill = look.ramp(isDestructiveAction ? c.danger : c.fill);
    final off = details.states.contains(WidgetState.disabled);
    final done = details.state == RawWorkState.done;
    final settled = done || details.state == RawWorkState.working;
    final failed = details.state == RawWorkState.failed;
    final armed = details.isArmed;
    final atEnd = settled || armed && details.progress > 0.5;
    final ink = off ? c.textFaint : look.words(c.text);
    final words = look.text(theme.textTheme.label);
    final pressed = details.states.contains(WidgetState.pressed) && !settled;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = grid.floor(box.maxWidth);
        final at = ((wide - knob) * details.progress).round();
        // In the middle, clear of the key at both ends; words longer than that
        // take the room up to the end the key isn't at.
        final clear = knob + 2;
        final start = clear + (armed && !atEnd ? at : 0);
        final long =
            grid.ceil(pixelWordsWidth(context, details.label, words)) +
                (failed ? _sign : 0) >
            wide - 2 * start;
        final room = EdgeInsetsDirectional.only(
          start: (!long ? clear : (atEnd ? 7 : start)) * u,
          end: (long && !atEnd && !armed ? 7 : clear) * u,
          top: 4 * u,
          bottom: 4 * u,
        );
        // What is filled goes round the key, to its far side; it grows from the
        // start as the key leaves it.
        final to = settled
            ? wide
            : at + (knob * math.min(1, details.progress / .08)).round();
        return Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: SizedBox(
            width: wide * u,
            child: PixelFocusMark(
              shown: details.states.contains(WidgetState.focused),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: knob * u),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: PixelPaint(
                        painter: (canvas) {
                          canvas.well(
                            colors: c,
                            effects: relief,
                            disabled: off,
                            edge: look.sideColor,
                          );
                          _fill(canvas, fill, relief, to);
                        },
                      ),
                    ),
                    Padding(
                      padding: room,
                      child: _Words(
                        details.label,
                        style: words,
                        color: ink,
                        sign: failed
                            ? PixelIcon(PixelIcons.error, color: c.danger.face)
                            : null,
                      ),
                    ),
                    // The words again, in the fill's own ink where it is behind
                    // them.
                    if (to > 0)
                      Positioned.fill(
                        child: ClipRect(
                          clipper: _From(to * u, rtl: rtl),
                          child: Padding(
                            padding: room,
                            child: Center(
                              child: _Words(
                                details.label,
                                style: words,
                                color: fill.onFace,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (armed)
                      PositionedDirectional(
                        end: 0,
                        top: 0,
                        bottom: 0,
                        width: knob * u,
                        child: PixelPaint(
                          painter: (canvas) => _key(
                            canvas,
                            fill,
                            c,
                            relief,
                            band,
                            PixelKeyState.rest,
                          ),
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: band * u),
                              child: PixelIcon(
                                PixelIcons.check,
                                color: fill.onFace,
                              ),
                            ),
                          ),
                        ),
                      ),
                    PositionedDirectional(
                      start: at * u,
                      top: 0,
                      bottom: 0,
                      width: knob * u,
                      child: PixelPaint(
                        painter: (canvas) {
                          // Done, the well is one block with a check in it.
                          if (done) return;
                          _key(
                            canvas,
                            c.key,
                            c,
                            relief,
                            band,
                            pixelKeyState({
                              if (off) WidgetState.disabled,
                              if (pressed) WidgetState.pressed,
                              if (details.states.contains(WidgetState.hovered))
                                WidgetState.hovered,
                            }),
                          );
                        },
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: pressed ? band * u : 0,
                              bottom: pressed || done ? 0 : band * u,
                            ),
                            child: settled
                                ? _Mark(
                                    state: details.state,
                                    size: 14,
                                    color: fill.onFace,
                                  )
                                : IconTheme.merge(
                                    data: IconThemeData(
                                      color: off ? c.textFaint : c.text,
                                    ),
                                    child:
                                        icon ??
                                        PixelTheme.glyph(
                                          context,
                                          RawGlyph.forward,
                                        ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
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
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty.has('onConfirm', onConfirm))
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'isDestructiveAction',
        ),
      )
      ..add(ObjectFlagProperty.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a key that stays down and fills while it is held, for a step
/// that should never happen by accident, like deleting. The colour goes through
/// it from its start behind a front of loose pixels; once it is full it confirms.
/// Let go before, it goes back and says to keep holding.
///
/// [onConfirm] may return a Future: the key shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// PixelHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () {},
/// )
/// ```
///
/// {@category Buttons}
class PixelHoldToConfirm extends StatelessWidget {
  /// A key that says [label] and calls [onConfirm] once it is full.
  const PixelHoldToConfirm({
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

  /// Whether it deletes something: its words are in the danger colour, and it
  /// fills with that colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.confirmStyle], for each state: what fills
  /// the key (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), the words
  /// (`foregroundColor`, `textStyle`), the key's outline (`sideColor`) and its
  /// front band (`depth`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `textStyle`, `depth` and `slots`.
  final PixelStyle? style;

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
    builder: (context, details) =>
        RawTapTargetPadding(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final look = PixelStyleOf([style, theme.confirmStyle], details.states);
    final relief = look.relief(theme.relief);
    final band = look.band(relief.band);
    final fill = look.ramp(isDestructiveAction ? c.danger : c.fill);
    final words = look.text(theme.textTheme.label);
    final state = details.state;
    final off = details.states.contains(WidgetState.disabled);
    final share = details.progress;
    // It stays down until the colour has gone back.
    final held =
        details.states.contains(WidgetState.pressed) ||
        share > 0 && state == RawWorkState.waiting;
    final sink = held ? band : 0;
    final keyState = pixelKeyState({
      if (off) WidgetState.disabled,
      if (held) WidgetState.pressed,
      if (details.states.contains(WidgetState.hovered)) WidgetState.hovered,
    });
    final ink = off
        ? c.textFaint
        : look.words(isDestructiveAction ? c.dangerText : c.text);
    // As wide as the words at rest, so that a word of help in their place moves
    // nothing beside the key.
    Widget face(Color ink) {
      final sign = switch (state) {
        RawWorkState.waiting => icon,
        RawWorkState.failed => const PixelIcon(PixelIcons.error),
        _ => _Mark(state: state, size: 12, color: ink),
      };
      return Stack(
        alignment: Alignment.center,
        children: [
          Visibility.maintain(
            visible: false,
            child: _Words(
              label,
              style: words,
              color: ink,
              sign: icon == null ? null : const PixelGapX(12),
            ),
          ),
          _Words(details.label, style: words, color: ink, sign: sign),
        ],
      );
    }

    final room = EdgeInsets.fromLTRB(
      8 * u,
      (4 + sink) * u,
      8 * u,
      (4 + band - sink) * u,
    );
    return PixelFocusMark(
      shown: details.states.contains(WidgetState.focused),
      insets: EdgeInsets.only(
        top: sink.toDouble(),
        bottom: (band - sink).toDouble(),
      ),
      child: PixelPaint(
        minSize: (88, math.max(20, pixelKeyFace(context, theme, words)) + band),
        painter: (canvas) {
          canvas.key(
            c.key,
            colors: c,
            effects: relief,
            front: band,
            state: keyState,
            edge: look.sideColor,
          );
          if (share <= 0 || off) return;
          final front = (canvas.width * share).round();
          final solid = share >= 1 ? canvas.width : math.max(0, front - 12);
          _within(
            canvas,
            0,
            solid,
            () => canvas.key(
              fill,
              colors: c,
              effects: relief,
              front: band,
              state: keyState,
            ),
          );
          if (share >= 1) return;
          final shape = PixelShape.box(
            canvas.width,
            canvas.height - band,
            PixelCorners.medium,
          ).erode();
          for (final (i, level) in const [13, 8, 3].indexed) {
            _within(
              canvas,
              math.max(0, front - 12 + i * 4),
              math.max(0, front - 8 + i * 4),
              () => canvas.ditherShape(
                shape,
                held ? fill.shade : fill.face,
                level,
                dy: sink,
              ),
            );
          }
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(padding: room, child: face(ink)),
            if (share > 0)
              Positioned.fill(
                child: ClipRect(
                  clipper: _From.share(
                    share,
                    u,
                    back: share < 1 ? 6 : 0,
                    rtl: rtl,
                  ),
                  child: Padding(
                    padding: room,
                    child: Center(child: face(fill.onFace)),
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
      ..add(ObjectFlagProperty.has('onConfirm', onConfirm))
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'isDestructiveAction',
        ),
      )
      ..add(ObjectFlagProperty.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}

// What the sign of a failed step takes beside the words.
const int _sign = 16;

// The key on a slide, in its own box two art pixels inside the well.
void _key(
  PixelCanvas canvas,
  PixelRamp ramp,
  PixelColors colors,
  PixelRelief relief,
  int band,
  PixelKeyState state,
) => canvas.key(
  ramp,
  colors: colors,
  effects: relief,
  corner: PixelCorners.small,
  front: band,
  state: state,
  x: 2,
  y: 2,
  w: canvas.width - 4,
  h: canvas.height - 4,
);

// The first [to] art pixels of the well, filled inside its outline.
void _fill(PixelCanvas canvas, PixelRamp ramp, PixelRelief relief, int to) {
  if (to <= 1) return;
  final whole = PixelShape.box(
    canvas.width,
    canvas.height,
    PixelCorners.medium,
  );
  _within(canvas, 0, to, () {
    canvas.shape(whole.erode(), ramp.face);
    if (relief.bevels) {
      final (light, shade) = whole.erode().bevel(rtl: canvas.rtl);
      canvas
        ..runs(light, ramp.light)
        ..runs(shade, ramp.shade);
    }
  });
}

// What [draw] paints, only in the columns from [from] to [to], counted from the
// start.
void _within(PixelCanvas canvas, int from, int to, VoidCallback draw) {
  if (to <= from) return;
  final u = canvas.grid.unit;
  final left = canvas.rtl ? canvas.width - to : from;
  canvas.canvas
    ..save()
    ..clipRect(
      Rect.fromLTWH(
        canvas.origin.dx + left * u,
        canvas.origin.dy,
        (to - from) * u,
        canvas.height * u,
      ),
      doAntiAlias: false,
    );
  draw();
  canvas.canvas.restore();
}

// Where the work stands, [size] art pixels wide at any text size.
// Work's own mark; done, a plain check in the block's ink.
class _Mark extends StatelessWidget {
  const _Mark({required this.state, required this.size, this.color});

  final RawWorkState state;
  final int size;
  final Color? color;

  @override
  Widget build(BuildContext context) => state == RawWorkState.done
      ? PixelIcon(PixelIcons.check, color: color)
      : PixelWorkMark(
          state: state,
          size:
              PixelGrid.of(context).art(size) / PixelTheme.textScaleOf(context),
          semanticLabel: '',
          style: color == null
              ? null
              : PixelStyle(foregroundColor: WidgetStatePropertyAll(color)),
        );
}

// The words in the middle, after their sign, on as many lines as they need: what
// is confirmed is never cut.
class _Words extends StatelessWidget {
  const _Words(
    this.text, {
    required this.style,
    required this.color,
    this.sign,
  });

  final String text;
  final TextStyle style;
  final Color color;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = PixelText(
      text,
      style: style.copyWith(color: color),
      textAlign: sign == null ? TextAlign.center : TextAlign.start,
    );
    return ExcludeSemantics(
      child: IconTheme.merge(
        data: IconThemeData(color: color),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sign case final sign?) ...[sign, const PixelGapX(4)],
            Flexible(child: words),
          ],
        ),
      ),
    );
  }
}

// What of a part is filled, from its start: [width], or [share] of it to the
// art pixel, less [back] of them.
class _From extends CustomClipper<Rect> {
  const _From(this.width, {required this.rtl})
    : share = null,
      unit = 1,
      back = 0;

  const _From.share(
    this.share,
    this.unit, {
    required this.back,
    required this.rtl,
  }) : width = 0;

  final double width;
  final double? share;
  final double unit;
  final int back;
  final bool rtl;

  @override
  Rect getClip(Size size) {
    final part = share;
    final to = part == null
        ? width
        : math.max(0, (size.width / unit * part).round() - back) * unit;
    return rtl
        ? Rect.fromLTRB(size.width - to, 0, size.width, size.height)
        : Rect.fromLTRB(0, 0, to, size.height);
  }

  @override
  bool shouldReclip(_From old) =>
      old.width != width ||
      old.share != share ||
      old.unit != unit ||
      old.back != back ||
      old.rtl != rtl;
}
