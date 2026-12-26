/// Confirmations nobody gives by accident: a scroll bar's thumb slid to the end of
/// its trough, and a button held until it is full.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart' show RetroDesktopTriangleMark;
import 'glyphs.dart';
import 'parts/caps.dart';
import 'parts/face.dart';
import 'parts/layout.dart';
import 'parts/marks.dart';
import 'pixels.dart';
import 'theme.dart';
import 'tokens.dart';
import 'tone.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: the thumb of a scroll bar, slid to the end of its trough, for a
/// step that should never happen by accident, like paying. The thumb goes with the
/// finger or the mouse, and the trough behind it fills with the highlight. At the
/// end it confirms; let go before, it goes back.
///
/// [onConfirm] may return a Future: the thumb shows the watch and
/// then a check, or goes back when it fails. Done stays
/// done; to start again, give it a new key.
///
/// Without sliding: press the thumb, then its place at the end. With the
/// keyboard, the arrow keys and End move the thumb and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// RetroDesktopSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class RetroDesktopSlideToConfirm extends StatelessWidget {
  /// A trough that says [label] and calls [onConfirm] at its end.
  const RetroDesktopSlideToConfirm({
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

  /// The words in the trough: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// A sign on the thumb; null: a scroll bar's grip.
  final Widget? icon;

  /// Whether it deletes something: the stop sign stands before the words.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// Its style, over [RetroDesktopThemeData.confirmTheme].
  ///
  /// Reads only `fill` (what the trough fills with), `foreground` (the words), `edge`, `side`,
  /// `shape`, `borderRadius`, `corners` and `textStyle`.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final height = RawControlBox.grownHeight(
      context,
      math.max(_troughHeight, RetroDesktopReach.least(context)),
      t.textTheme.chrome,
    );
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: _thumbWidth + 2 * _inset,
      builder: (context, details) => _draw(context, details, height),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final states = details.states;
    final given = style?.over(t.confirmTheme) ?? t.confirmTheme;
    final so = RawStyleOf([given], states);
    final direction = Directionality.of(context);
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final words = t.textTheme.chrome
        .merge(so.textStyle)
        .copyWith(color: so.foregroundColor ?? c.text);
    final (fill, onFill) = _fillOf(c, so);
    const extent = _thumbWidth + 2 * _inset;
    return Opacity(
      opacity: states.contains(WidgetState.disabled) ? .5 : 1,
      child: retroDesktopSurface(
        states: {if (states.contains(WidgetState.focused)) WidgetState.focused},
        sunken: true,
        style: _outlineOf(given),
        component: RetroDesktopStyle(
          backgroundColor: WidgetStatePropertyAll(
            t.chisel ? c.platinumLight : c.platinumDark,
          ),
        ),
        padding: EdgeInsets.zero,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: LayoutBuilder(
            builder: (context, box) {
              final at = (box.maxWidth - extent) * details.progress;
              // In the middle, clear of the thumb at both ends; words longer
              // than that take the room up to the end the thumb isn't at.
              const clear = extent + RetroDesktopSpacing.s4;
              final armed = details.isArmed;
              final atEnd = settled || armed && details.progress > .5;
              // Armed, the thumb has stepped forward.
              final start = clear + (armed && !atEnd ? at : 0);
              final sign = _signOf(t, details.state, isDestructiveAction);
              final long =
                  _widthOf(context, details.label, words) +
                      (sign == null ? 0 : 16 + RetroDesktopSpacing.s6) >
                  box.maxWidth - 2 * start;
              final before = !long
                  ? clear
                  : atEnd
                  ? RetroDesktopSpacing.s12
                  : start;
              final after = long && !atEnd && !armed
                  ? RetroDesktopSpacing.s12
                  : clear;
              Widget line(TextStyle style) => Padding(
                padding: EdgeInsetsDirectional.only(
                  start: before,
                  end: after,
                  top: RetroDesktopSpacing.s6,
                  bottom: RetroDesktopSpacing.s6,
                ),
                child: ExcludeSemantics(
                  child: _Words(details.label, style: style, sign: sign),
                ),
              );
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Where it goes: the arrow at a scroll bar's end.
                  if (!long && !armed && !settled)
                    PositionedDirectional(
                      end: _inset,
                      width: _thumbWidth,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: RetroDesktopTriangleMark(
                          direction == TextDirection.rtl
                              ? AxisDirection.left
                              : AxisDirection.right,
                          size: 9,
                        ),
                      ),
                    ),
                  line(words),
                  if (details.progress > 0) ...[
                    PositionedDirectional(
                      start: _inset,
                      top: _inset,
                      bottom: _inset,
                      width: at + extent / 2 - _inset,
                      child: RetroDesktopPixelPaint(painter: _Fill(fill)),
                    ),
                    // The same words, turned over where it has come.
                    Positioned.fill(
                      child: ClipRect(
                        clipper: _Upto(
                          (size) => at + extent / 2,
                          direction,
                          at,
                        ),
                        child: Center(
                          child: line(words.copyWith(color: onFill)),
                        ),
                      ),
                    ),
                  ],
                  if (armed)
                    PositionedDirectional(
                      end: _inset,
                      width: _thumbWidth,
                      top: _inset,
                      bottom: _inset,
                      child: _seat(t),
                    ),
                  PositionedDirectional(
                    start: _inset + at,
                    width: _thumbWidth,
                    top: _inset,
                    bottom: _inset,
                    child: _thumb(t, details),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // The place that confirms once the thumb was pressed: a default button.
  Widget _seat(RetroDesktopThemeData t) => retroDesktopSurface(
    states: const {},
    scale: RetroDesktopSurfaceScale.button,
    defaultRing: true,
    ringInBox: true,
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [t.colors.platinumLight, t.colors.platinum],
    ),
    component: t.buttonTheme.over(
      RetroDesktopStyle(
        foregroundColor: WidgetStatePropertyAll(t.colors.text),
        iconSize: const WidgetStatePropertyAll(16),
      ),
    ),
    padding: EdgeInsets.zero,
    child: const Center(child: RetroDesktopGlyph(RawGlyph.check)),
  );

  Widget _thumb(RetroDesktopThemeData t, RawConfirmDetails details) {
    final c = t.colors;
    return retroDesktopSurface(
      states: {
        if (details.states.contains(WidgetState.pressed)) WidgetState.pressed,
      },
      scale: RetroDesktopSurfaceScale.mark,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [c.thumbTop, c.thumbBottom],
      ),
      component: t.scrollThumbTheme,
      padding: EdgeInsets.zero,
      child: switch (details.state) {
        RawWorkState.working => Center(
          child: RetroDesktopWorkMark(state: details.state, semanticLabel: ''),
        ),
        RawWorkState.done => Center(
          child: RetroDesktopGlyph(RawGlyph.check, size: 16, color: c.text),
        ),
        _ when icon != null => Center(
          child: IconTheme.merge(
            data: IconThemeData(size: 16, color: c.text),
            child: icon!,
          ),
        ),
        // The PC's thumb is a plain block.
        _ when t.chisel => const SizedBox.expand(),
        _ => RetroDesktopPixelPaint(painter: _Grip(c)),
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Hold to confirm: a button that stays pressed in as it is held, for a step that
/// should never happen by accident, like deleting. The highlight fills it step by
/// step; full, it confirms. Let go before, it empties again and says to keep
/// holding.
///
/// [onConfirm] may return a Future: the button shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// RetroDesktopHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class RetroDesktopHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const RetroDesktopHoldToConfirm({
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

  /// Whether it deletes something: the stop sign stands before the words.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// Its style, over [RetroDesktopThemeData.confirmTheme].
  ///
  /// Reads only `fill` (what the button fills with), `foreground` (the words), `edge`, `side`,
  /// `shape`, `borderRadius`, `corners`,
  /// `tapTargetSize` and `textStyle`.
  final RetroDesktopStyle? style;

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
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final states = details.states;
    final given = style?.over(t.confirmTheme) ?? t.confirmTheme;
    final so = RawStyleOf([given], states);
    final share = switch (details.state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working => 1.0,
      _ => 0.0,
    };
    final (fill, onFill) = _fillOf(c, so);
    final words = t.textTheme.chrome
        .merge(so.textStyle)
        .copyWith(color: so.foregroundColor ?? c.text);
    final held = states.contains(WidgetState.pressed) || share > 0;
    final own = icon == null
        ? null
        : IconTheme.merge(data: const IconThemeData(size: 15), child: icon!);
    final sign = details.state == RawWorkState.waiting && own != null
        ? own
        : _signOf(t, details.state, isDestructiveAction, working: true);
    final rest = own ?? _signOf(t, RawWorkState.waiting, isDestructiveAction);
    Widget line(TextStyle style) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: RetroDesktopSpacing.s14,
        vertical: RetroDesktopSpacing.s8,
      ),
      child: ExcludeSemantics(
        // As wide as the words at rest, so that a word of help in their place
        // moves nothing beside the button.
        child: Stack(
          alignment: Alignment.center,
          children: [
            Visibility.maintain(
              visible: false,
              child: _Words(label, style: style, sign: rest),
            ),
            _Words(details.label, style: style, sign: sign),
          ],
        ),
      ),
    );
    return RetroDesktopReach(
      tapTargetSize: so.tapTargetSize ?? t.buttonTheme.tapTargetSize,
      child: retroDesktopOwnSize(
        child: retroDesktopSurface(
          states: {
            for (final state in states)
              if (state == WidgetState.focused || state == WidgetState.disabled)
                state,
            if (held) WidgetState.pressed,
          },
          style: _outlineOf(given),
          scale: RetroDesktopSurfaceScale.button,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: held
                ? [c.platinum, c.platinumDark]
                : [c.platinumLight, c.platinum],
          ),
          component: t.buttonTheme.over(
            RetroDesktopStyle(
              foregroundColor: WidgetStatePropertyAll(c.text),
              textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
            ),
          ),
          padding: EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _holdWidth),
            child: Stack(
              alignment: Alignment.center,
              children: [
                line(words),
                if (share > 0) ...[
                  Positioned.fill(
                    left: _inset + 1,
                    top: _inset + 1,
                    right: _inset + 1,
                    bottom: _inset + 1,
                    child: RetroDesktopPixelPaint(
                      painter: _Fill(fill, share: share),
                    ),
                  ),
                  Positioned.fill(
                    child: ClipRect(
                      clipper: _Upto(
                        (size) =>
                            _inset +
                            1 +
                            _stepped(share, size.width - 2 * (_inset + 1)),
                        Directionality.of(context),
                        share,
                      ),
                      child: Center(child: line(words.copyWith(color: onFill))),
                    ),
                  ),
                ],
              ],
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The trough's height under a pointer, the thumb's width, the room the outline
// and the bevel take round both, and the least width of a button that is held.
const double _troughHeight = 34;
const double _thumbWidth = 40;
const double _inset = 2;
const double _holdWidth = 160;

// A held button fills in steps of this much.
const double _step = 8;

double _stepped(double share, double width) =>
    share >= 1 ? width : (width * share / _step).floor() * _step;

// The outline an app gives the part, without its colours.
RetroDesktopStyle _outlineOf(RetroDesktopStyle given) => RetroDesktopStyle(
  side: given.side,
  sideColor: given.sideColor,
  shape: given.shape,
  borderRadius: given.borderRadius,
  corners: given.corners,
);

// What fills the part, from its top to its foot, and the words on it.
(List<Color>, Color) _fillOf(RetroDesktopColors c, RawStyleOf so) {
  final given = so.backgroundColor;
  if (given == null) {
    return (
      [
        c.highlightSurfaceTop,
        c.highlightSurfaceMiddle,
        c.highlightSurfaceBottom,
      ],
      c.onHighlight,
    );
  }
  return (
    [given, given, given],
    RawPalette.readableTone(c.onHighlight, on: [given], ratio: 4.5),
  );
}

// The picture before the words: the stop sign when it failed or deletes
// something, and on a button also the watch and the balloon with a check.
Widget? _signOf(
  RetroDesktopThemeData t,
  RawWorkState state,
  bool danger, {
  bool working = false,
}) => switch (state) {
  RawWorkState.waiting =>
    danger ? retroDesktopAlertArt(t, RetroDesktopTone.danger, size: 16) : null,
  RawWorkState.failed => const RetroDesktopWorkMark(
    state: RawWorkState.failed,
    semanticLabel: '',
  ),
  _ when !working => null,
  RawWorkState.done => const RetroDesktopGlyph(RawGlyph.check, size: 16),
  _ => RetroDesktopWorkMark(state: state, semanticLabel: ''),
};

// The words with their sign, on as many lines as large text takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: RetroDesktopSpacing.s6,
    children: [
      if (sign case final sign?)
        IconTheme.merge(
          data: IconThemeData(color: style.color),
          child: sign,
        ),
      Flexible(
        child: retroDesktopWholeWords(
          text,
          style,
          RetroDesktopCaps(
            Text(text, textAlign: TextAlign.center, style: style),
          ),
        ),
      ),
    ],
  );
}

// How wide [words] are on one line.
double _widthOf(BuildContext context, String words, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: words,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// The highlight from the start of the box over [share] of it.
class _Fill extends RetroDesktopPixelPainter {
  const _Fill(this.colors, {this.share = 1});

  final List<Color> colors;
  final double share;

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final width = _stepped(share, size.width);
    if (width <= 0 || size.isEmpty) return;
    px.fillDown(
      px.direction == TextDirection.rtl
          ? Rect.fromLTRB(size.width - width, 0, size.width, size.height)
          : Rect.fromLTRB(0, 0, width, size.height),
      colors[0],
      colors[2],
      at: colors[1],
    );
  }

  @override
  bool shouldRepaint(_Fill old) =>
      old.share != share || !listEquals(old.colors, colors);
}

// The three ridges of a scroll bar's thumb, each a line of shade beside one of
// light.
class _Grip extends RetroDesktopPixelPainter {
  const _Grip(this.colors);

  final RetroDesktopColors colors;

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final top = px.y(size.height / 2 - 5), foot = px.y(size.height / 2 + 5);
    for (final off in const [-4.0, 0.0, 4.0]) {
      final x = px.x(size.width / 2 + off - 1);
      px
        ..fillExact(x, top, x + px.hairX, foot, colors.highlightDark)
        ..fillExact(
          x + px.hairX,
          top,
          x + 2 * px.hairX,
          foot,
          const Color(0xB3FFFFFF),
        );
    }
  }

  @override
  bool shouldRepaint(_Grip old) => old.colors != colors;
}

// What is from the start up to [at] of the box.
class _Upto extends CustomClipper<Rect> {
  const _Upto(this.at, this.direction, this.token);

  final double Function(Size size) at;
  final TextDirection direction;

  // Changes with [at].
  final double token;

  @override
  Rect getClip(Size size) => direction == TextDirection.rtl
      ? Rect.fromLTRB(size.width - at(size), 0, size.width, size.height)
      : Rect.fromLTRB(0, 0, at(size), size.height);

  @override
  bool shouldReclip(_Upto old) =>
      old.token != token || old.direction != direction;
}
