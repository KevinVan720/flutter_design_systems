import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'whole_words.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// A slide's height, the room left round its knob, and the least width of a
// button that is held.
const double _track = 52, _rim = 5, _holdWidth = 170;

/// A knob to slide to the end, to confirm something that shouldn't happen by
/// accident, such as a payment.
///
/// When it is let go before the end, it goes back. While the Future of
/// [onConfirm] runs, it shows a progress ring, and then a tick, or it goes back
/// after an error. To use it again, give it a new key.
///
/// It also works without sliding: tap the knob and then the end. With the
/// keyboard, the arrow keys and End move the knob, and Enter confirms.
///
/// ```dart
/// HologramSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
///
/// {@category Parts}
class HologramSlideToConfirm extends StatelessWidget {
  /// A bar with a [label] that calls [onConfirm] at its end.
  const HologramSlideToConfirm({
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

  /// The text on the bar.
  final String label;

  /// Called at the end; null disables it. It can't be moved while the returned
  /// Future runs.
  final RawConfirmCallback? onConfirm;

  /// The text while the Future of [onConfirm] runs; null uses "Working" in the
  /// user's language.
  final String? workingLabel;

  /// The text when it is done; null uses "Done" in the user's language.
  final String? doneLabel;

  /// The icon on the knob; null shows an arrow.
  final Widget? icon;

  /// Whether it destroys something. It has the danger colour then.
  final bool isDestructiveAction;

  /// Called with an error of [onConfirm]; null reports it to Flutter.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.confirmStyle].
  ///
  /// Uses `sideColor` for the surfaces, `foregroundColor` and `textStyle` for
  /// the text, and `borderRadius`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = _grown(context, _track);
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
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.confirmStyle], details.states);
    final off = details.states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final tone = isDestructiveAction ? HologramTone.danger : null;
    final words = _wordsOf(theme, look, off: off, failed: failed);
    final knob = height - 2 * _rim;
    final radius = hologramRadiusOf(look, hologramRoundEnd(theme, height / 2));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final armed = details.isArmed;
    final atEnd = settled || armed && details.progress > 0.5;
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * details.progress;
        // In the middle, clear of the knob at both ends; words longer than that
        // take the room up to the end the knob isn't at.
        final clear = height + _rim;
        final start = clear + (armed && !atEnd ? at : 0);
        final long =
            _width(context, details.label, words) +
                (failed ? _signRoom(context) : 0) >
            box.maxWidth - 2 * start;
        final lit = at + height;
        return HologramSurface(
          kind: HologramSurfaceKind.control,
          states: {...details.states, if (failed) WidgetState.error}
            ..remove(WidgetState.pressed),
          tone: tone,
          color: look.sideColor,
          effects: look.effects,
          radius: radius,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // The way it has come, in dense light that rises from the
                // pane's own emitter as the knob sets off.
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: lit,
                  child: details.progress > 0
                      ? HologramSurface(
                          kind: HologramSurfaceKind.primary,
                          tone: tone,
                          color: look.sideColor,
                          effects: look.effects,
                          radius: radius,
                          build: AlwaysStoppedAnimation(
                            (details.progress * 10).clamp(0, 1),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: !long
                        ? clear
                        : atEnd
                        ? 16
                        : start,
                    end: long && !atEnd && !armed ? 16 : clear,
                    top: 8,
                    bottom: 8,
                  ),
                  child: _Words(
                    details.label,
                    style: words,
                    sign: failed
                        ? HologramTheme.glyph(context, RawGlyph.error)
                        : null,
                  ),
                ),
                if (c.inkInLightMode && details.progress > 0)
                  Positioned.fill(
                    child: ClipRect(
                      clipper: _Lit(lit, rtl: rtl),
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: !long
                              ? clear
                              : atEnd
                              ? 16
                              : start,
                          end: long && !atEnd && !armed ? 16 : clear,
                          top: 8,
                          bottom: 8,
                        ),
                        child: Center(
                          child: _Words(
                            details.label,
                            style: words.copyWith(color: c.onSolid),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (armed)
                  PositionedDirectional(
                    end: _rim,
                    width: knob,
                    height: knob,
                    child: _Place(tone: tone, look: look),
                  ),
                PositionedDirectional(
                  start: _rim + at,
                  width: knob,
                  height: knob,
                  child: HologramSurface(
                    kind: settled
                        ? HologramSurfaceKind.control
                        : HologramSurfaceKind.knob,
                    states: {...details.states, if (!off) WidgetState.selected}
                      ..remove(WidgetState.focused),
                    tone: tone,
                    color: look.sideColor,
                    effects: look.effects,
                    radius: math.max(
                      0,
                      hologramRoundEnd(theme, height / 2) - _rim,
                    ),
                    raised: true,
                    child: Center(
                      child: settled
                          ? MediaQuery.withNoTextScaling(
                              child: HologramWorkMark(
                                state: details.state,
                                size: knob * 0.62,
                                semanticLabel: '',
                              ),
                            )
                          : IconTheme.merge(
                              data: IconThemeData(
                                color: off
                                    ? c.inkFaint
                                    : c.isDark
                                    ? c.room
                                    : c.ink,
                                size: hologramGlyphSize(context, 20),
                                applyTextScaling: false,
                              ),
                              child:
                                  icon ??
                                  HologramTheme.glyph(
                                    context,
                                    RawGlyph.forward,
                                  ),
                            ),
                    ),
                  ),
                ),
              ],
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null))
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

/// A button to hold until it is full, to confirm something that shouldn't
/// happen by accident, such as deleting.
///
/// When it is let go before, it empties and says to keep holding. While the
/// Future of [onConfirm] runs, it shows a progress ring, and then a tick, or
/// that it failed. To use it again, give it a new key.
///
/// Enter and Space can be held too. With a screen reader it takes two taps
/// instead.
///
/// ```dart
/// HologramHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
///
/// {@category Parts}
class HologramHoldToConfirm extends StatelessWidget {
  /// A button with a [label] that calls [onConfirm] when it is full.
  const HologramHoldToConfirm({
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

  /// The label.
  final String label;

  /// Called when it is full; null disables it. It can't be held again while the
  /// returned Future runs.
  final RawConfirmCallback? onConfirm;

  /// How long it has to be held.
  final Duration duration;

  /// The text while the Future of [onConfirm] runs; null uses "Working" in the
  /// user's language.
  final String? workingLabel;

  /// The text when it is done; null uses "Done" in the user's language.
  final String? doneLabel;

  /// The icon before the label; null shows none.
  final Widget? icon;

  /// Whether it destroys something. It has the danger colour then.
  final bool isDestructiveAction;

  /// Called with an error of [onConfirm]; null reports it to Flutter.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.confirmStyle].
  ///
  /// Uses `sideColor` for the surfaces, `foregroundColor` and `textStyle` for
  /// the text, and `borderRadius`.
  final RawStyle? style;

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
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.confirmStyle], details.states);
    final state = details.state;
    final off = details.states.contains(WidgetState.disabled);
    final failed = state == RawWorkState.failed;
    final tone = isDestructiveAction ? HologramTone.danger : null;
    final words = _wordsOf(theme, look, off: off, failed: failed);
    final radius = hologramRadiusOf(look, theme.controlRadius);
    final glyph = hologramGlyphSize(context, 18);
    final mark = MediaQuery.withNoTextScaling(
      child: HologramWorkMark(state: state, size: glyph, semanticLabel: ''),
    );
    return HologramSurface(
      kind: HologramSurfaceKind.control,
      states: {...details.states, if (failed) WidgetState.error},
      tone: tone,
      color: look.sideColor,
      effects: look.effects,
      radius: radius,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: state == RawWorkState.waiting ? 1 : 0),
        duration: RawMotion.durationOf(
          theme.motion.travel,
          mode: RawMotionScope.of(context),
        ),
        builder: (context, held, child) {
          final share = details.progress * held;
          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                // Without the bright front a pane is built with: that would run
                // through the words.
                child: share > 0
                    ? ClipRect(
                        clipper: _Risen(share),
                        child: HologramSurface(
                          kind: HologramSurfaceKind.primary,
                          tone: tone,
                          color: look.sideColor,
                          effects: look.effects,
                          radius: radius,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              child!,
              if (c.inkInLightMode && share > 0)
                Positioned.fill(
                  child: ClipRect(
                    clipper: _Risen(share),
                    child: Center(
                      child: _Words(
                        details.label,
                        style: words.copyWith(color: c.onSolid),
                        sign: state == RawWorkState.waiting ? icon : null,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _holdWidth,
            minHeight: theme.density.height(theme.controlHeight),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            // As wide as the words at rest, so that a word of help in their
            // place moves nothing beside the button.
            child: Stack(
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
                  style: words,
                  sign: state == RawWorkState.waiting ? icon : mark,
                ),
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
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null))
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

// The place at the end that confirms: the knob's own size in an edge of light
// with nothing in it yet, and a check.
class _Place extends StatelessWidget {
  const _Place({required this.tone, required this.look});

  final HologramTone? tone;
  final RawStyleOf look;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return HologramSurface(
      kind: HologramSurfaceKind.box,
      tone: tone,
      color: look.sideColor,
      effects: look.effects,
      radius: math.max(0, hologramRoundEnd(theme) - _rim),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: theme.colors.ink,
            size: hologramGlyphSize(context, 20),
            applyTextScaling: false,
          ),
          child: HologramTheme.glyph(context, RawGlyph.check),
        ),
      ),
    );
  }
}

double _grown(BuildContext context, double base) =>
    math.max(32, HologramTheme.of(context).density.height(base)) +
    hologramGlyphSize(context, 20) -
    20;

TextStyle _wordsOf(
  HologramThemeData theme,
  RawStyleOf look, {
  required bool off,
  required bool failed,
}) {
  final c = theme.colors;
  return theme.textTheme.label
      .merge(look.textStyle)
      .copyWith(
        color: off
            ? hologramWords(theme, const {WidgetState.disabled}, c.ink)
            : failed
            ? c.danger
            : look.foregroundColor ?? c.ink,
      );
}

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) => hologramGlyphSize(context, 18) + 8;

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

// The words after their sign, on as many lines as large text takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = WholeWords(
      child: Text(
        text,
        textAlign: TextAlign.center,
        textWidthBasis: TextWidthBasis.longestLine,
        style: style,
      ),
    );
    return ExcludeSemantics(
      child: switch (sign) {
        null => words,
        final sign => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTheme.merge(
              data: IconThemeData(
                color: style.color,
                size: hologramGlyphSize(context, 18),
                applyTextScaling: false,
              ),
              child: sign,
            ),
            const SizedBox(width: 8),
            Flexible(child: words),
          ],
        ),
      },
    );
  }
}

// The part of a slide that dense light covers, from its start.
class _Lit extends CustomClipper<Rect> {
  const _Lit(this.width, {required this.rtl});

  final double width;
  final bool rtl;

  @override
  Rect getClip(Size size) => rtl
      ? Rect.fromLTRB(size.width - width, 0, size.width, size.height)
      : Rect.fromLTRB(0, 0, width, size.height);

  @override
  bool shouldReclip(_Lit old) => old.width != width || old.rtl != rtl;
}

// The part of a button that dense light covers, from its foot.
class _Risen extends CustomClipper<Rect> {
  const _Risen(this.share);

  final double share;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, size.height * (1 - share), size.width, size.height);

  @override
  bool shouldReclip(_Risen old) => old.share != share;
}
