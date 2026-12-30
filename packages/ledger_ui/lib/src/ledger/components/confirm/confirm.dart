/// Confirmations nobody gives by accident: a seal slid along the dotted line to
/// its place, and a button held until it has filled.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../book_marks.dart';
import '../../chrome_metrics.dart';
import '../../parts/corners.dart';
import '../../parts/dashed.dart';
import '../../parts/end_glyph.dart';
import '../../parts/engraving.dart';
import '../../parts/face.dart';
import '../../parts/leader.dart';
import '../../parts/pointer_wash.dart';
import '../../parts/styled.dart';
import '../../parts/whole_words.dart';
import '../../style.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../work-mark/work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a seal slid along the dotted line to its place, for a step
/// that should never happen by accident, like paying. It goes with the finger
/// or the mouse and rules the line behind it. At the end it confirms; let go
/// before, it goes back.
///
/// [onConfirm] may return a Future: the seal shows the work and is then stamped
/// with a check, or it goes back when it fails. Done stays done; to start
/// again, give it a new key.
///
/// Without sliding: press the seal, then its place at the end of the line. With
/// the keyboard, the arrow keys and End move the seal and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// LedgerSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class LedgerSlideToConfirm extends StatelessWidget {
  /// A line that says [label] and calls [onConfirm] at its end.
  const LedgerSlideToConfirm({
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

  /// The words over the line: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The icon on the seal; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: the seal and the rule behind it are in the
  /// danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.confirm`.
  ///
  /// Reads only `fill` (the seal and the rule behind it), `foreground` (the
  /// words) and `textStyle`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) => RawSlideToConfirm(
    label: label,
    workingLabel: workingLabel,
    doneLabel: doneLabel,
    onConfirm: onConfirm,
    onError: onError,
    focusNode: focusNode,
    autofocus: autofocus,
    thumbExtent: _seal,
    builder: _draw,
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final t = context.ledgerTheme;
    final states = details.states;
    final so = LedgerStyleOf([style, t.components.confirm], states);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final words = so.textStyleIn(
      t.rowTitle,
      off
          ? t.textTertiary
          : failed
          ? t.over
          : so.foregroundColor ?? t.textPrimary,
    );
    final (run, onRun) = _runOf(t, so, danger: isDestructiveAction);
    return LedgerFocusRing(
      borderRadius: BorderRadius.zero,
      color: t.textPrimary,
      shown: states.contains(WidgetState.focused),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: _Words(
              details.label,
              style: words,
              sign: failed ? _errorSign : null,
            ),
          ),
          const SizedBox(height: LedgerSpacing.s4),
          SizedBox(
            height: _seal,
            child: LayoutBuilder(
              builder: (context, box) {
                final at = (box.maxWidth - _seal) * details.progress;
                return Stack(
                  children: [
                    // The rule up to the seal, the dots beyond it.
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _Line(
                          at: at + _seal / 2,
                          rule: run,
                          dots: off ? t.border : t.textTertiary,
                          leader: t.marks.leader,
                          rtl: Directionality.of(context) == TextDirection.rtl,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: 0,
                      width: _seal,
                      height: _seal,
                      child: _EndPlace(
                        open: details.isArmed,
                        color: run,
                        line: off ? t.border : t.borderStrong,
                      ),
                    ),
                    PositionedDirectional(
                      start: at,
                      width: _seal,
                      height: _seal,
                      child: _Seal(
                        fill: off ? t.surfaceAlt : run,
                        rim: off ? t.border : null,
                        stamped: details.state == RawWorkState.done,
                        states: settled ? const {} : states,
                        child: switch (details.state) {
                          RawWorkState.working => _Busy(color: onRun),
                          _ => _sign(
                            context,
                            details.state == RawWorkState.done
                                ? _checkSign
                                : icon ?? _onSign,
                            details.state == RawWorkState.done
                                ? run
                                : off
                                ? t.textTertiary
                                : onRun,
                          ),
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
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
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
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
/// LedgerHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class LedgerHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const LedgerHoldToConfirm({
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

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.confirm`.
  ///
  /// Reads only `fill` (what fills it), `foreground` (its icon and words),
  /// `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`, `depth`
  /// and `shadows`.
  final LedgerStyle? style;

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
    final t = context.ledgerTheme;
    final states = details.states;
    final so = LedgerStyleOf([style, t.components.confirm], states);
    final state = details.state;
    final off = states.contains(WidgetState.disabled);
    final danger = isDestructiveAction || state == RawWorkState.failed;
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final (run, onRun) = _runOf(t, so, danger: isDestructiveAction);
    // At rest a ringed button's paper, rule and ink.
    final ink = off
        ? t.textTertiary
        : danger
        ? t.over
        : t.textPrimary;
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: ink,
        decoration: BoxDecoration(
          borderRadius: ledgerRadius(t, so, RawCorner.full),
          border: Border.all(
            color: off
                ? t.border
                : danger
                ? t.danger
                : t.borderStrong,
          ),
        ),
      ),
    );
    final paper = RawBoxDecoration(
      border: face.decoration.border,
      borderRadius: face.decoration.borderRadius,
      boxShadow: face.decoration.boxShadow,
    );
    final corners = (paper.borderRadius ?? BorderRadius.zero).resolve(
      Directionality.of(context),
    );
    final words = so.textStyleIn(t.button, face.foregroundColor);

    // The sign and the words, as wide as the words at rest, so that a word of
    // help in their place moves nothing beside the button.
    Widget content(Color color) {
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon == null ? null : _sign(context, icon!, color),
        RawWorkState.done => _sign(context, _checkSign, color),
        RawWorkState.failed => _sign(context, _errorSign, color),
        _ => _Busy(color: color),
      };
      Widget line(Widget? sign, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: LedgerSpacing.s8,
        children: [
          ?sign,
          Flexible(
            child: _Words(
              text,
              style: words.copyWith(color: color),
              align: TextAlign.center,
            ),
          ),
        ],
      );
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: LedgerChromeMetrics.buttonPad,
          vertical: LedgerSpacing.s4,
        ),
        child: ExcludeSemantics(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(
                visible: false,
                child: line(
                  icon == null ? null : SizedBox(width: _signSize(context)),
                  label,
                ),
              ),
              line(sign, details.label),
            ],
          ),
        ),
      );
    }

    return LedgerFocusRing(
      borderRadius: corners,
      color: t.textPrimary,
      shown: states.contains(WidgetState.focused),
      child: LedgerPointerWash(
        states: share > 0 ? const {} : states,
        borderRadius: corners,
        child: DecoratedBox(
          decoration: paper,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: _holdWidth,
              minHeight: ledgerGrownHeight(
                context,
                t.density.height(LedgerChromeMetrics.button),
              ),
            ),
            child: ClipRRect(
              borderRadius: corners,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  content(face.foregroundColor),
                  if (share > 0)
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final at = box.maxWidth * share;
                          final direction = Directionality.of(context);
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              // The ink's front runs ahead as hatching.
                              if (share < 1)
                                CustomPaint(
                                  painter: _Front(
                                    at,
                                    run,
                                    direction == TextDirection.rtl,
                                  ),
                                ),
                              ClipRect(
                                clipper: _Upto(at, direction),
                                child: ColoredBox(
                                  color: run,
                                  child: Center(child: content(onRun)),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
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
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

// The seal's round and its place's, and the least width of a button that is
// held.
const double _seal = 44;
const double _holdWidth = 160;

const Widget _onSign = LedgerRoleGlyph(
  RawGlyph.forward,
  LucideIcons.arrowRight,
);
const Widget _checkSign = LedgerRoleGlyph(RawGlyph.check, LucideIcons.check);
const Widget _errorSign = LedgerRoleGlyph(
  RawGlyph.error,
  LucideIcons.circleAlert,
);

double _signSize(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(LedgerIconSize.i18);

Widget _sign(BuildContext context, Widget icon, Color color) => IconTheme.merge(
  data: IconThemeData(
    size: LedgerIconSize.i18,
    color: color,
    applyTextScaling: true,
  ),
  child: icon,
);

// The ink of the seal, of the rule behind it and of what fills the button, and
// the words on it.
(Color, Color) _runOf(
  LedgerThemeData t,
  RawStyleOf so, {
  required bool danger,
}) {
  final onRun = danger ? t.onDanger : t.onAccent;
  final given = so.backgroundColor;
  if (given == null) return (danger ? t.danger : t.accent, onRun);
  return (given, RawPalette.readableTone(onRun, on: [given], ratio: 4.5));
}

// Work under way, where a sign stands.
class _Busy extends StatelessWidget {
  const _Busy({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LedgerWorkMark(
      state: RawWorkState.working,
      size: LedgerIconSize.i18,
      semanticLabel: '',
      style: LedgerStyle(foregroundColor: WidgetStatePropertyAll(color)),
    ),
  );
}

// The words, on as many lines as large text takes, and set smaller before a
// word is broken in two.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.align, this.sign});

  final String text;
  final TextStyle style;
  final TextAlign? align;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = LedgerWholeWords(
      child: Text(text, textAlign: align, style: style),
    );
    if (sign == null) return words;
    return Row(
      spacing: LedgerSpacing.s6,
      children: [
        _sign(context, sign!, style.color!),
        Flexible(child: words),
      ],
    );
  }
}

// The line the seal goes along: ruled up to it, dotted beyond.
class _Line extends CustomPainter {
  const _Line({
    required this.at,
    required this.rule,
    required this.dots,
    required this.leader,
    required this.rtl,
  });

  final double at;
  final Color rule, dots;
  final LedgerLeader leader;
  final bool rtl;

  // Between the dots and the place at the end.
  static const double _clear = 6;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final y = size.height / 2;
    canvas.drawRect(
      Rect.fromLTRB(_seal / 2, y - 1, at, y + 1),
      Paint()..color = rule,
    );
    final from = at + _seal / 2 + _clear;
    final to = size.width - _seal - _clear;
    if (to <= from) return;
    canvas
      ..save()
      ..translate(from, y - LedgerChromeMetrics.leaderCentre);
    LedgerLeaderPainter(dots, leader).paint(canvas, Size(to - from, 3));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Line old) =>
      old.at != at ||
      old.rule != rule ||
      old.dots != dots ||
      old.leader != leader ||
      old.rtl != rtl;
}

// Where the seal goes: a dashed round, which a press can take once the seal
// was pressed.
class _EndPlace extends StatelessWidget {
  const _EndPlace({
    required this.open,
    required this.color,
    required this.line,
  });

  final bool open;
  final Color color, line;

  @override
  Widget build(BuildContext context) => LedgerEase(
    value: open ? 1 : 0,
    builder: (context, shown, sign) => CustomPaint(
      painter: LedgerDashedOutline(
        radius: BorderRadius.circular(_seal),
        color: Color.lerp(line, color, shown)!,
      ),
      child: Opacity(
        opacity: shown,
        child: Center(child: sign),
      ),
    ),
    child: _sign(context, _checkSign, color),
  );
}

// The seal: a round of ink, which a press sinks; done, it is stamped into the
// paper, a little off square, with a milled edge.
class _Seal extends StatelessWidget {
  const _Seal({
    required this.fill,
    required this.rim,
    required this.stamped,
    required this.states,
    required this.child,
  });

  final Color fill;
  final Color? rim;
  final bool stamped;
  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final held =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.dragged);
    return LedgerEase(
      value: rim != null
          ? 0
          : held
          ? _sink
          : states.contains(WidgetState.hovered)
          ? LedgerPointerWash.depth
          : 0,
      child: child,
      builder: (context, depth, child) => LedgerEase(
        value: stamped ? 1 : 0,
        duration: LedgerMotion.of(context).baseDuration,
        child: child,
        builder: (context, stamp, child) => Transform.rotate(
          angle: LedgerChromeMetrics.sealTurn * math.pi / 180 * stamp,
          child: CustomPaint(
            painter: _SealPainter(
              fill: Color.lerp(fill, t.textPrimary, depth)!,
              rim: rim,
              stamp: stamp,
              paper: t.background,
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }

  // How far a held seal goes into the ink, as a filled button's fill does.
  static const double _sink = .25;
}

class _SealPainter extends CustomPainter {
  const _SealPainter({
    required this.fill,
    required this.rim,
    required this.stamp,
    required this.paper,
  });

  final Color fill, paper;
  final Color? rim;
  final double stamp;

  static const int _ticks = 48;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final round = size.shortestSide / 2;
    // The line behind it ends at its edge, stamped too.
    canvas.drawCircle(centre, round, Paint()..color = paper);
    if (stamp < 1) {
      canvas.drawCircle(
        centre,
        round,
        Paint()..color = fill.withValues(alpha: fill.a * (1 - stamp)),
      );
    }
    if (rim case final rim?) {
      canvas.drawCircle(centre, round - .5, ledgerStroke(rim, 1));
    }
    if (stamp == 0) return;
    final ink = fill.withValues(alpha: fill.a * stamp);
    canvas
      ..drawCircle(centre, round - .6, ledgerStroke(ink, 1.2))
      ..drawCircle(centre, round - 6, ledgerStroke(ink, 1));
    final milled = ledgerStroke(ink, .8);
    for (var i = 0; i < _ticks; i++) {
      final way = Offset.fromDirection(2 * math.pi * i / _ticks);
      canvas.drawLine(
        centre + way * (round - 4),
        centre + way * (round - 1.6),
        milled,
      );
    }
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.fill != fill ||
      old.rim != rim ||
      old.stamp != stamp ||
      old.paper != paper;
}

// The hatching that runs ahead of the ink filling a held button.
class _Front extends CustomPainter {
  const _Front(this.at, this.color, this.rtl);

  final double at;
  final Color color;
  final bool rtl;

  static const double _ahead = 14;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas.drawPath(
      ledgerHatchRect(
        at - 1,
        0,
        math.min(size.width, at + _ahead),
        size.height,
        3,
      ),
      ledgerStroke(color, .8),
    );
  }

  @override
  bool shouldRepaint(_Front old) =>
      old.at != at || old.color != color || old.rtl != rtl;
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
