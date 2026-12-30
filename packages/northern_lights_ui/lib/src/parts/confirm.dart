import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/lights.dart';
import '../light/surface.dart';
import '../light/touch.dart';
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
const double _track = 52, _rim = 5, _holdWidth = 164;

/// Slide to confirm: a knob lit from below on a track, for a step that
/// should never happen by accident, like paying. The knob goes with the finger or
/// the mouse, and colours rise from the track's lower edge where it has been. At
/// the end it confirms; let go before, it runs back.
///
/// [onConfirm] may return a Future: light runs round the knob while it works,
/// then there is a check on it, or it runs back when it fails. Done stays done;
/// to start again, give it a new key.
///
/// Without sliding: press the knob, then the place at the end. With the
/// keyboard, the arrow keys and End move the knob and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// Without light ([AuroraEffects.light] 0) the knob is solid in the ink and
/// leaves a brighter grey behind.
///
/// ```dart
/// AuroraSlideToConfirm(
///   label: r'Slide to pay $48.00',
///   doneLabel: 'Paid',
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class AuroraSlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const AuroraSlideToConfirm({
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

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [AuroraThemeData.confirmStyle]: the light, the knob
  /// ([AuroraStyle.backgroundColor]), the icon on it, the words, the corner and
  /// the cursor.
  final AuroraStyle? style;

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
          AuroraTouch(child: _draw(context, details, height)),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final part = AuroraPart(
      context,
      [style, AuroraTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final lights = isDestructiveAction || failed ? AuroraLights.danger : null;
    final words = _wordsOf(part, failed: failed);
    final armed = details.isArmed;
    final atEnd = settled || armed && details.progress > 0.5;
    final knob = height - 2 * _rim;
    final radius =
        part.look.borderRadius?.resolve(part.direction).topLeft.x ?? height / 2;
    final track = part
        .face(
          AuroraFace(
            fill: c.tray,
            hairline: 0.07,
            radius: height / 2,
            reach: 0,
          ),
        )
        .copyWith(fill: c.tray, edge: failed ? c.danger : null);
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
        return AuroraSurface(
          face: track,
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
                  child: _way(part, details.progress, radius, lights),
                ),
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
                      sign: failed ? const AuroraIcon(AuroraIcons.error) : null,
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
                    lights: lights,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // What the knob has left behind: colours that rise from the track's lower
  // edge and spread as it goes, or a brighter grey without light.
  Widget _way(
    AuroraPart part,
    double share,
    double radius,
    AuroraLights? lights,
  ) {
    final c = part.colors;
    // It comes up as the knob sets off.
    final on = part.isDisabled ? 0.0 : (share * 5).clamp(0.0, 1.0);
    return AuroraSurface(
      effects: part.effects,
      face: AuroraFace(
        fill: part.isPlain ? c.chosen : c.tray,
        bare: !part.isPlain,
        hairline: 0,
        radius: radius,
        reach: 0,
        opacity: on,
        lights: lights,
        flare: part.isPlain || on == 0
            ? null
            : const AuroraFlare(
                strength: 0.62,
                width: 0.92,
                height: 17,
                white: 0.6,
              ),
      ),
      child: const SizedBox.expand(),
    );
  }

  // A grey piece lit from below, as a main button; solid without light.
  Widget _knob(
    BuildContext context,
    AuroraPart part,
    RawConfirmDetails details, {
    required double radius,
    required AuroraLights? lights,
  }) {
    final c = part.colors;
    final off = part.isDisabled;
    final done = details.state == RawWorkState.done;
    final settled = done || details.state == RawWorkState.working;
    final solid = part.isPlain && !off;
    return AuroraSurface(
      // The track has the line of the focus.
      states: settled
          ? const {}
          : part.states.difference(const {WidgetState.focused}),
      effects: part.effects,
      busy: details.state == RawWorkState.working,
      face: AuroraFace(
        // Off, it is duller, never half there: it stands over its track.
        fill: off
            ? Color.lerp(c.raised, c.track, 0.6)!
            : part.look.backgroundColor ??
                  (solid ? (lights == null ? c.ink : c.danger) : c.raised),
        hairline: solid ? 0 : 0.12,
        radius: radius,
        lift: off ? 0 : 4,
        lights: lights,
        flare: solid || off
            ? null
            : const AuroraFlare(width: 0.9, height: 22, followsPointer: true),
      ),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: part.iconInk(solid ? c.onInk : c.ink),
            size: part.look.iconSize ?? 19,
          ),
          child: AnimatedSwitcher(
            duration: RawMotion.durationOf(
              const RawMotion.timed(duration: Duration(milliseconds: 160)),
              mode: RawMotionScope.of(context),
            ),
            child: KeyedSubtree(
              key: ValueKey(details.state == RawWorkState.failed ? null : done),
              child: done
                  ? const AuroraIcon(AuroraIcons.check, weight: 2)
                  : icon ?? part.theme.glyphs.build(context, RawGlyph.forward),
            ),
          ),
        ),
      ),
    );
  }

  // The place at the end that confirms, while the knob waits for its press.
  Widget _place(AuroraPart part, double radius) => AuroraSurface(
    effects: part.effects,
    face: AuroraFace(
      fill: part.colors.tray,
      hairline: 0.3,
      radius: radius,
      reach: 0,
    ),
    child: Center(
      child: AuroraIcon(
        AuroraIcons.check,
        size: part.look.iconSize ?? 19,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a grey button that fills with light from its start while it
/// is held, for a step that should never happen by accident, like deleting. Once
/// it is full it confirms. Let go before, it goes back and says to keep holding.
///
/// [onConfirm] may return a Future: light runs round the button while it works,
/// then there is a check on it, or it says that it failed. Done stays done; to
/// start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// AuroraHoldToConfirm(
///   label: 'Hold to delete',
///   isDestructiveAction: true,
///   onConfirm: () async {},
/// )
/// ```
///
/// {@category Actions}
class AuroraHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const AuroraHoldToConfirm({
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

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [AuroraThemeData.confirmStyle]: the light, the face, the
  /// words, the icon, the corner, the padding and the least size.
  final AuroraStyle? style;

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
        AuroraPressable(child: _draw(context, details)),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final state = details.state;
    final failed = state == RawWorkState.failed;
    final part = AuroraPart(
      context,
      [style, AuroraTheme.of(context).confirmStyle],
      {...details.states, if (failed) WidgetState.error},
    );
    final c = part.colors;
    final red = isDestructiveAction || failed;
    final lights = red ? AuroraLights.danger : null;
    final words = _wordsOf(part, failed: failed, danger: isDestructiveAction);
    // While it works the light round it says so.
    final sign = switch (state) {
      RawWorkState.waiting => icon,
      RawWorkState.working => null,
      _ => AuroraWorkMark(state: state, size: 18, semanticLabel: ''),
    };
    final least = part.look.minimumSize;
    return part.surface(
      AuroraFace(
        fill: auroraRaised(part),
        hairline: auroraRaisedEdge(part),
        radius: auroraRound,
        lights: lights,
        edge: failed ? c.danger : null,
      ),
      busy: state == RawWorkState.working,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: state == RawWorkState.waiting ? 1 : 0),
        duration: RawMotion.durationOf(
          const RawMotion.timed(duration: Duration(milliseconds: 260)),
          mode: RawMotionScope.of(context),
        ),
        builder: (context, held, child) => Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: _held(part, details.progress * held, lights),
            ),
            child!,
          ],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? _holdWidth,
            minHeight: least?.height ?? part.height,
          ),
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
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

  // The part of the button the hold has come over: a brighter piece that grows
  // from its start, with the light rising in it. Its colours spread with it, so
  // no clip is needed.
  Widget _held(AuroraPart part, double share, AuroraLights? lights) {
    if (share <= 0) return const SizedBox.shrink();
    final c = part.colors;
    return LayoutBuilder(
      builder: (context, box) {
        final round = math.min(box.maxHeight, box.maxWidth);
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: round + (box.maxWidth - round) * share,
            height: box.maxHeight,
            child: AuroraSurface(
              effects: part.effects,
              face: AuroraFace(
                fill: part.isPlain
                    ? c.chosen
                    : Color.lerp(c.raised, c.chosen, 0.55)!,
                hairline: 0.12,
                radius:
                    part.look.borderRadius?.resolve(part.direction).topLeft.x ??
                    auroraRound,
                reach: 0,
                opacity: math.min(1, share * 6),
                lights: lights,
                flare: part.isPlain
                    ? null
                    : const AuroraFlare(width: 0.94, height: 25),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

TextStyle _wordsOf(
  AuroraPart part, {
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
    final words = AuroraWholeWords(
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
