import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// A slide's height, the room left round its knob, and the least width of a key
// that is held.
const double _groove = 56, _rim = 7, _holdWidth = 176;

/// Slide to confirm: a knurled chrome knob in a dark slot, for a step that
/// should never happen by accident, like paying. The knob goes with the finger
/// or the mouse along a notched track, and the lamp under the slot lights the
/// way it has come. At the end, where a lit socket marks the place, it
/// confirms; let go before, it runs back.
///
/// [onConfirm] may return a Future: the knob shows the work, then a check, or it
/// runs back when it fails. Done stays done; to start again, give it a new key.
///
/// Without sliding: press the knob, then the place at the end of the slot. With
/// the keyboard, the arrow keys and End move the knob and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// StreamlineSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: r'Paid $48.00',
///   onConfirm: () {},
/// )
/// ```
///
/// {@category Actions}
class StreamlineSlideToConfirm extends StatelessWidget {
  /// A slot that says [label] and calls [onConfirm] at its end.
  const StreamlineSlideToConfirm({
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

  /// The words in the slot: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs, it
  /// can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The icon on the knob; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: the slot lights in signal red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style over [StreamlineThemeData.confirmStyle]: `backgroundColor` (the
  /// glass of its run), `foregroundColor` and `textStyle` (its words), and its
  /// own light ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).confirmStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final height = _grown(context, _groove);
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
    final m = Metal.of(context);
    final theme = m.theme;
    final look = RawStyleOf([style, theme.confirmStyle], details.states);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final off = details.states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final glass = _glassOf(m, look, isDestructiveAction);
    final words = theme.textTheme.legend
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor ?? m.figures(lit: !off));
    final armed = details.isArmed;
    final atEnd = settled || armed && details.progress > 0.5;
    final seated = streamlineSeated(context, StreamlineSlideToConfirm);
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * details.progress;
        // In the middle, clear of the knob at both ends; words longer than that
        // take the room up to the end the knob isn't at.
        final clear = height + 2;
        final start = clear + (armed && !atEnd ? at : 0);
        final long =
            _width(context, details.label, words) +
                (failed ? _signRoom(context) : 0) >
            box.maxWidth - 2 * start;
        final room = EdgeInsetsDirectional.only(
          start: !long
              ? clear
              : atEnd
              ? 18
              : start,
          end: long && !atEnd && !armed ? 18 : clear,
          top: 9,
          bottom: 9,
        );
        final states = {...details.states}
          ..removeAll({WidgetState.pressed, WidgetState.focused});
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: MetalPart(
                  states: states,
                  reactive: false,
                  paint: (c, s, v) {
                    // Round the knob, to its far side; it grows from the start as
                    // the knob leaves it.
                    final reach =
                        at + height * math.min(1, details.progress / .08);
                    final inner = m.slot(
                      c,
                      stadium(Offset.zero & s),
                      seated,
                      lit: (details.progress * 12).clamp(0, 1),
                      litTo: rtl ? s.width - reach : reach,
                      fromEnd: rtl,
                      litRound: true,
                      glass: glass,
                    );
                    _notches(c, m, inner);
                  },
                ),
              ),
              Padding(
                padding: room,
                child: _Words(
                  details.label,
                  style: words,
                  sign: failed
                      ? theme.glyphs.build(context, RawGlyph.error)
                      : null,
                ),
              ),
              // The words again, dark where the glass behind them is lit.
              if (details.progress > 0)
                Positioned.fill(
                  child: ClipRect(
                    clipper: _From(at + height / 2, rtl: rtl),
                    child: Padding(
                      padding: room,
                      child: Center(
                        child: _Words(
                          details.label,
                          style: words.copyWith(
                            color: legendOn(m.colors, glass),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (armed)
                PositionedDirectional(
                  end: 0,
                  width: height,
                  height: height,
                  child: _Place(glass: glass),
                ),
              PositionedDirectional(
                start: at,
                width: height,
                height: height,
                child: MetalPart(
                  states: details.states,
                  paint: (c, s, v) {
                    final o = s.center(Offset.zero);
                    if (!settled) return m.knurled(c, o, height / 2 - _rim, v);
                    // At the end it turns up its dial, with the work on it.
                    final r = stadium((Offset.zero & s).deflate(_rim - 1));
                    final face = m.frame(c, r, 3, false, focus: v.focus);
                    c.rrect(face, Ink(m.colors.dial));
                    innerShadowAll(
                      c,
                      face,
                      2,
                      Color.fromRGBO(0, 0, 0, m.night ? 0.7 : 0.3),
                      dy: 1.2,
                    );
                  },
                  child: Center(
                    child: settled
                        ? _Mark(
                            state: details.state,
                            size: height - 2 * _rim - 16,
                          )
                        : KeyIcon(
                            size: 20,
                            most: height * 0.4,
                            color: m.engraveInk,
                            child:
                                icon ??
                                theme.glyphs.build(context, RawGlyph.forward),
                          ),
                  ),
                ),
              ),
            ],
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Hold to confirm: a catalin key pressed into its bezel and lit from behind
/// while it is held, for a step that should never happen by accident, like
/// deleting. The light goes through the key from its start; once all of it is
/// lit it confirms. Let go before, it goes back and says to keep holding.
///
/// [onConfirm] may return a Future: the key shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held lights it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// StreamlineHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () {},
/// )
/// ```
///
/// {@category Actions}
class StreamlineHoldToConfirm extends StatelessWidget {
  /// A key that says [label] and calls [onConfirm] once it is lit through.
  const StreamlineHoldToConfirm({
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

  /// Called once it is lit through; null turns it off. While the Future it
  /// returns runs, it can't be held again.
  final RawConfirmCallback? onConfirm;

  /// How long it is held.
  final Duration duration;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The icon before the words; null: none.
  final Widget? icon;

  /// Whether it deletes something: a dark key with a red legend, which lights in
  /// signal red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style over [StreamlineThemeData.confirmStyle]: `backgroundColor` (the
  /// glass that lights it), `foregroundColor` and `textStyle` (its words), and
  /// its own light ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).confirmStyle,
  ], _build);

  Widget _build(BuildContext context) => RawHoldToConfirm(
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
    final m = Metal.of(context);
    final theme = m.theme;
    final c = m.colors;
    final look = RawStyleOf([style, theme.confirmStyle], details.states);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final state = details.state;
    final base = isDestructiveAction ? c.stop : c.neutral;
    final glass =
        look.backgroundColor ?? (isDestructiveAction ? c.stopLegend : c.accent);
    final legend =
        look.foregroundColor ??
        (isDestructiveAction ? c.stopLegend : c.onNeutral);
    final over = legendOn(c, glass);
    final share = details.progress;
    final glyph = math.min(26.0, MediaQuery.textScalerOf(context).scale(18));
    final words = theme.textTheme.legend.merge(look.textStyle);
    final seated = streamlineSeated(context, StreamlineHoldToConfirm);
    // As wide as the words at rest, so that a word of help in their place moves
    // nothing beside the key.
    Widget face(Color ink) {
      final sign = switch (state) {
        RawWorkState.waiting => icon,
        RawWorkState.failed => theme.glyphs.build(context, RawGlyph.error),
        _ => _Mark(state: state, size: glyph, color: ink),
      };
      return Stack(
        alignment: Alignment.center,
        children: [
          Visibility.maintain(
            visible: false,
            child: _Words(
              label,
              style: words,
              sign: icon == null ? null : SizedBox(width: glyph),
            ),
          ),
          _Words(
            details.label,
            style: words.copyWith(color: ink),
            sign: sign,
          ),
        ],
      );
    }

    final room = EdgeInsets.symmetric(
      horizontal: 20 + theme.density.padding(EdgeInsets.zero).horizontal / 2,
      vertical: legendRoom / 2,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: _holdWidth,
        minHeight: theme.density.height(46),
      ),
      child: MetalPart(
        states: {
          ...details.states,
          // It stays in until the light has gone back.
          if (share > 0 && state == RawWorkState.waiting) WidgetState.pressed,
        },
        travel: (v) => 1.6 * v.press,
        paint: (cv, s, v) {
          final key = m.frame(
            cv,
            m.key(Offset.zero & s, most: keyCorner(s.height)),
            3.6,
            seated,
            focus: v.focus,
          );
          m.catalin(cv, key, base, v);
          if (share <= 0) return;
          final front = key.left + key.width * share;
          final lit = rtl
              ? Rect.fromLTRB(
                  key.left + key.right - front,
                  0,
                  key.right,
                  s.height,
                )
              : Rect.fromLTRB(key.left, 0, front, s.height);
          cv
            ..save()
            ..clipRect(lit);
          m.catalin(cv, key, glass, v);
          // The lamp's own edge, brightest where the light has got to.
          if (share < 1) {
            final edge = rtl
                ? Rect.fromLTWH(lit.left, 0, 12, s.height)
                : Rect.fromLTWH(lit.right - 12, 0, 12, s.height);
            cv.rect(
              edge,
              hgrad(edge, [
                withA(c.lamp, rtl ? 0.85 : 0),
                withA(c.lamp, rtl ? 0 : 0.85),
              ]),
              within: key,
            );
          }
          cv.restore();
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(padding: room, child: face(legend)),
            if (share > 0)
              Positioned.fill(
                child: ClipRect(
                  clipper: _From.share(
                    share,
                    inset: seated ? 3.6 : m.rim(3.6),
                    rtl: rtl,
                  ),
                  child: Padding(
                    padding: room,
                    child: Center(child: face(over)),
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
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// The glass of a slide's run.
Color _glassOf(Metal m, RawStyleOf look, bool danger) =>
    look.backgroundColor ?? (danger ? m.colors.stopLegend : m.colors.litAccent);

// The track's notches, along its top and its foot, clear of the words.
void _notches(Canvas c, Metal m, RRect slot) {
  final light = Paint()
    ..strokeWidth = 1
    ..color = Color.fromRGBO(255, 255, 255, m.night ? 0.12 : 0.18);
  final dark = Paint()
    ..strokeWidth = 1
    ..color = const Color(0x66000000);
  final end = slot.height / 2;
  for (var x = slot.left + end; x <= slot.right - end; x += 7) {
    for (final y in [slot.top + 2, slot.bottom - 7]) {
      c
        ..drawLine(Offset(x, y), Offset(x, y + 5), dark)
        ..drawLine(Offset(x + 1, y), Offset(x + 1, y + 5), light);
    }
  }
}

// The socket at the end that confirms, lit, with a check on its glass.
class _Place extends StatelessWidget {
  const _Place({required this.glass});

  final Color glass;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return StreamlinePaint(
      painter: _PlacePainter(m, glass),
      child: Center(
        child: KeyIcon(
          size: 20,
          most: 28,
          color: legendOn(m.colors, glass),
          child: m.theme.glyphs.build(context, RawGlyph.check),
        ),
      ),
    );
  }
}

class _PlacePainter extends CustomPainter {
  _PlacePainter(this.m, this.glass);

  final Metal m;
  final Color glass;

  @override
  void paint(Canvas c, Size s) {
    final face = m.bezel(
      c,
      stadium((Offset.zero & s).deflate(_rim)),
      2.4,
      shadow: 0.5,
    );
    c.rrect(
      face,
      radial(face.center, face.width * 0.6, [lighten(glass, 0.22), glass]),
    );
    innerShadowAll(c, face, 1.8, const Color(0x73000000), dy: 1);
  }

  @override
  bool shouldRepaint(_PlacePainter old) => old.m != m || old.glass != glass;
}

// Where the work stands, at a size that does not grow with the text again.
class _Mark extends StatelessWidget {
  const _Mark({required this.state, required this.size, this.color});

  final RawWorkState state;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: StreamlineWorkMark(
      state: state,
      size: size,
      semanticLabel: '',
      style: color == null
          ? null
          : StreamlineStyle(foregroundColor: WidgetStatePropertyAll(color)),
    ),
  );
}

double _grown(BuildContext context, double base) =>
    StreamlineTheme.of(context).density.height(base, least: 40) +
    math.min(16, MediaQuery.textScalerOf(context).scale(20) - 20);

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    math.min(26, MediaQuery.textScalerOf(context).scale(18)) + 8;

double _width(BuildContext context, String text, TextStyle style) =>
    labelWidths(
      context,
      [
        StreamlineTheme.of(context).textTheme
            .caps(text, Localizations.maybeLocaleOf(context)),
      ],
      style,
      0,
    ).first;

// The words as a key's legend after their sign, set smaller where two lines
// don't hold them.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = legendOf(
      context,
      Text(text),
      style,
      maxLines: 2,
      textAlign: TextAlign.center,
    );
    return ExcludeSemantics(
      child: switch (sign) {
        null => words,
        final sign => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            KeyIcon(
              size: 18,
              most: 26,
              color: style.color ?? StreamlineTheme.of(context).colors.ink,
              child: sign,
            ),
            const Gap(8),
            Flexible(child: words),
          ],
        ),
      },
    );
  }
}

// What of a part is lit, from its start.
class _From extends CustomClipper<Rect> {
  const _From(this.width, {required this.rtl}) : share = null, inset = 0;

  const _From.share(this.share, {required this.inset, required this.rtl})
    : width = 0;

  final double width;
  final double? share;
  final double inset;
  final bool rtl;

  @override
  Rect getClip(Size size) {
    final part = share;
    final to = part == null ? width : inset + (size.width - 2 * inset) * part;
    return rtl
        ? Rect.fromLTRB(size.width - to, 0, size.width, size.height)
        : Rect.fromLTRB(0, 0, to, size.height);
  }

  @override
  bool shouldReclip(_From old) =>
      old.width != width || old.share != share || old.rtl != rtl;
}
