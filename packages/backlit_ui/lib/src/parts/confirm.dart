import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/lamps.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../light/wall.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'whole_words.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// A slide's height, the room left round its knob, and the least width of a
// button that is held.
const double _track = 56, _rim = 6, _holdWidth = 176;

/// Slide to confirm: a dark knob with a lamp behind it in an opening in the
/// wall, for a step that should never happen by accident, like paying. The knob
/// goes with the finger or the mouse, its light falls round it, and what it
/// leaves behind stays lit along the opening's rim. At the end it confirms; let
/// go before, it runs back.
///
/// [onConfirm] may return a Future: light runs round the knob while it works,
/// then there is a check on it, or it runs back when it fails. Done stays done;
/// to start again, give it a new key.
///
/// Without sliding: press the knob, then the place at the end. With the
/// keyboard, the arrow keys and End move the knob and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// Without light ([BacklitEffects.light] 0) the knob has a line round it and
/// leaves a raised panel behind.
///
/// ```dart
/// BacklitSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: 'Paid',
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class BacklitSlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const BacklitSlideToConfirm({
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

  /// Called at the end; null turns it off. While the Future it returns runs, it
  /// can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The icon on the knob; null: an arrow.
  final Widget? icon;

  /// Whether it destroys something: its light is red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its look over [BacklitThemeData.confirmStyle]: the light, the knob
  /// ([BacklitStyle.backgroundColor]), the icon on it, the words, the corner and
  /// the cursor.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = _track + MediaQuery.textScalerOf(context).scale(20) - 20;
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: height,
      builder: (context, details) =>
          BacklitTouch(child: _draw(context, details, height)),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final part = BacklitPart(
      context,
      [style, BacklitTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final lamps = isDestructiveAction || failed ? BacklitLamps.danger : null;
    final words = _wordsOf(part, failed: failed);
    final armed = details.isArmed;
    final atEnd = settled || armed && details.progress > 0.5;
    final knob = height - 2 * _rim;
    final radius =
        part.look.borderRadius?.resolve(part.direction).topLeft.x ?? height / 2;
    final opening = part
        .face(
          BacklitFace.opening(
            fill: c.open,
            radius: height / 2,
            touch: 0,
            lamps: lamps,
          ),
        )
        .copyWith(
          fill: c.open,
          edge: failed && part.isPlain ? part.danger : null,
        );
    return LayoutBuilder(
      builder: (context, box) {
        final at = (box.maxWidth - height) * details.progress;
        // In the middle, clear of the knob at both ends; words longer than that
        // take the room up to the end the knob isn't at.
        final clear = height + 4;
        final start = clear + (armed && !atEnd ? at : 0);
        final long =
            _width(context, details.label, words) +
                (failed ? _signRoom(context) : 0) >
            box.maxWidth - 2 * start;
        return BacklitSurface(
          face: opening,
          effects: part.effects,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              alignment: Alignment.center,
              children: [
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: at + height,
                  child: _Way(
                    part: part,
                    radius: radius,
                    lamps: lamps,
                    share: details.progress,
                  ),
                ),
                // The knob's light falls on the way as on the rest of the
                // opening's floor.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: box.maxWidth,
                    minHeight: height,
                  ),
                  child: BacklitWall(
                    color: c.open,
                    radius: radius,
                    isPainted: false,
                    softness: 2,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // The knob goes over them.
                        IgnorePointer(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: !long
                                  ? clear
                                  : atEnd
                                  ? 18
                                  : start,
                              end: long && !atEnd && !armed ? 18 : clear,
                              top: 8,
                              bottom: 8,
                            ),
                            child: _Words(
                              details.label,
                              style: words,
                              sign: failed
                                  ? const BacklitIcon(BacklitIcons.error)
                                  : null,
                            ),
                          ),
                        ),
                        if (armed)
                          PositionedDirectional(
                            end: _rim,
                            width: knob,
                            height: knob,
                            child: _place(part, radius - _rim),
                          ),
                        PositionedDirectional(
                          start: _rim + at,
                          width: knob,
                          height: knob,
                          child: _knob(
                            context,
                            part,
                            details,
                            radius: radius - _rim,
                            lamps: lamps,
                          ),
                        ),
                      ],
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

  // The darkest thing on its line, with a lamp behind it, as a slider's knob.
  Widget _knob(
    BuildContext context,
    BacklitPart part,
    RawConfirmDetails details, {
    required double radius,
    required BacklitLamps? lamps,
  }) {
    final c = part.colors;
    final off = part.isDisabled;
    final done = details.state == RawWorkState.done;
    final settled = done || details.state == RawWorkState.working;
    return BacklitSurface(
      states: settled ? const {} : part.states,
      effects: part.effects,
      busy: details.state == RawWorkState.working,
      face: BacklitFace(
        // Off, it is duller, never half there: it stands over its opening.
        fill: off
            ? Color.lerp(c.knob, c.wall, 0.4)!
            : part.look.backgroundColor ?? part.eclipse,
        radius: radius,
        lamps: lamps,
        lamp: part.isPlain || off ? null : const BacklitLamp(power: 0.42),
        edge: part.isPlain && !off
            ? (lamps == null ? c.ink : part.danger)
            : null,
      ),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: part.look.iconColor ?? backlitPrimaryInk(part),
            size: part.look.iconSize ?? 20,
          ),
          child: AnimatedSwitcher(
            duration: RawMotion.durationOf(
              const RawMotion.timed(duration: Duration(milliseconds: 160)),
              mode: RawMotionScope.of(context),
            ),
            child: KeyedSubtree(
              key: ValueKey(details.state == RawWorkState.failed ? null : done),
              child: done
                  ? const BacklitIcon(BacklitIcons.check, weight: 2)
                  : icon ?? BacklitTheme.glyph(context, RawGlyph.forward),
            ),
          ),
        ),
      ),
    );
  }

  // The place at the end that confirms, while the knob waits for its press.
  Widget _place(BacklitPart part, double radius) => BacklitSurface(
    effects: part.effects,
    face: BacklitFace.opening(
      fill: part.colors.open,
      radius: radius,
      touch: 0,
      rim: part.colors.rim,
    ),
    child: Center(
      child: BacklitIcon(
        BacklitIcons.check,
        size: part.look.iconSize ?? 20,
        color: part.colors.ink,
      ),
    ),
  );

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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// What the knob has left behind: light along the opening's rim, fading towards
// the start of the way, or a raised panel without light.
class _Way extends StatelessWidget {
  const _Way({
    required this.part,
    required this.radius,
    required this.lamps,
    required this.share,
  });

  final BacklitPart part;
  final double radius;
  final BacklitLamps? lamps;
  final double share;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    // It comes up as the knob sets off.
    final on = (share * 5).clamp(0.0, 1.0);
    return BacklitSurface(
      // Stronger towards the knob, and never the same all along.
      effects: part.effects.copyWith(upper: part.effects.upper! * 0.45),
      face: part.isPlain
          ? BacklitFace(fill: c.raised, radius: radius, touch: 0, opacity: on)
          : BacklitFace.opening(
              fill: c.open,
              radius: radius,
              touch: 0,
              lamps: lamps,
              hasBothLamps: true,
              lamp: on == 0 || part.isDisabled
                  ? null
                  : BacklitLamp(power: 0.55 * on, gap: 13),
            ),
      child: const SizedBox.expand(),
    );
  }
}

/// Hold to confirm: a raised button that goes dark from its start while it is
/// held, with light coming out from behind it as far as the dark has come, for
/// a step that should never happen by accident, like deleting. Once it is dark
/// all over it confirms. Let go before, it goes back and says to keep holding.
///
/// [onConfirm] may return a Future: light runs round the button while it works,
/// then there is a check on it, or it says that it failed. Done stays done; to
/// start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// BacklitHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class BacklitHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is dark.
  const BacklitHoldToConfirm({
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

  /// Called at the end of [duration]; null turns it off. While the Future it
  /// returns runs, it can't be held again.
  final RawConfirmCallback? onConfirm;

  /// How long it is held.
  final Duration duration;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// An icon before the words.
  final Widget? icon;

  /// Whether it destroys something: red words, and a red light.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its look over [BacklitThemeData.confirmStyle]: the light, the panel, the
  /// words, the icon, the corner, the padding and the least size.
  final BacklitStyle? style;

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
        BacklitPressable(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final state = details.state;
    final failed = state == RawWorkState.failed;
    final part = BacklitPart(
      context,
      [style, BacklitTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final red = isDestructiveAction || failed;
    final lamps = red ? BacklitLamps.danger : null;
    final words = _wordsOf(part, failed: failed, danger: isDestructiveAction);
    final own = BacklitFace(
      fill: part.raised,
      radius: backlitRound,
      lamps: lamps,
    );
    // What is dark already hides the panel, whose light stays at the pointer.
    final dark = part
        .face(
          BacklitFace(
            fill: c.eclipse,
            radius: backlitRound,
            touch: 0,
            lamps: lamps,
            lamp: part.isPlain ? null : const BacklitLamp(power: 0.7, gap: 6),
          ),
        )
        .copyWith(fill: c.eclipse, line: 0);
    final sign = state == RawWorkState.waiting
        ? icon
        : BacklitWorkMark(state: state, size: 18, semanticLabel: '');
    final least = part.look.minimumSize;
    return part.surface(
      own,
      busy: state == RawWorkState.working,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: state == RawWorkState.waiting ? 1 : 0),
        duration: RawMotion.durationOf(
          const RawMotion.timed(duration: Duration(milliseconds: 260)),
          mode: RawMotionScope.of(context),
        ),
        builder: (context, held, child) {
          final share = details.progress * held;
          final front = _Front(share, rtl: part.direction == TextDirection.rtl);
          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: share > 0
                    ? ClipPath(
                        clipper: front,
                        child: BacklitSurface(
                          face: dark,
                          effects: part.effects,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              child!,
              if (share > 0)
                Positioned.fill(
                  child: ClipPath(
                    clipper: front,
                    child: Center(
                      child: _Words(
                        details.label,
                        style: words.copyWith(color: c.onEclipse),
                        sign: sign,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? _holdWidth,
            minHeight: least?.height ?? part.height,
          ),
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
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
                    sign: icon == null ? null : const SizedBox(width: 18),
                  ),
                ),
                _Words(
                  details.label,
                  style: words,
                  sign: sign,
                  icon: part.look.iconColor,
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
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

TextStyle _wordsOf(
  BacklitPart part, {
  required bool failed,
  bool danger = false,
}) => part.text(
  part.theme.textTheme.label,
  part.isDisabled
      ? part.colors.inkOff
      : failed
      ? part.danger
      : part.ink(danger ? part.danger : part.colors.ink),
);

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(18) + 9;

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
  const _Words(this.text, {required this.style, this.sign, this.icon});

  final String text;
  final TextStyle style;
  final Widget? sign;
  final Color? icon;

  @override
  Widget build(BuildContext context) {
    final words = BacklitWholeWords(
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
        final sign => IconTheme.merge(
          data: IconThemeData(color: icon ?? style.color, size: 18),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              sign,
              const SizedBox(width: 9),
              Flexible(child: words),
            ],
          ),
        ),
      },
    );
  }
}

// How far a held button is dark: a round front that comes in from its start.
class _Front extends CustomClipper<Path> {
  const _Front(this.share, {required this.rtl});

  final double share;
  final bool rtl;

  @override
  Path getClip(Size size) {
    final round = math.min(size.height / 2, backlitRound);
    // At the end the front's corners are out past the button's own.
    final to = (size.width + round) * share;
    final body = rtl
        ? Rect.fromLTRB(size.width - to, 0, size.width + round * 2, size.height)
        : Rect.fromLTRB(-round * 2, 0, to, size.height);
    return Path()
      ..addRRect(RRect.fromRectAndRadius(body, Radius.circular(round)));
  }

  @override
  bool shouldReclip(_Front old) => old.share != share || old.rtl != rtl;
}
