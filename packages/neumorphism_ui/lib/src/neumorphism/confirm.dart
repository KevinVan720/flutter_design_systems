// Confirmations nobody gives by accident: a raised knob slid along its groove, the groove's floor in the pigment behind
// it, and a key that is pressed in and fills while it is held.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'frames.dart';
import 'helpers/cap_label.dart';
import 'helpers/chart_relief.dart';
import 'helpers/corners.dart';
import 'helpers/geometry.dart' show neumorphicLinearGradient;
import 'helpers/icon_slot.dart';
import 'helpers/moulded.dart';
import 'helpers/out_of_use.dart';
import 'helpers/pointer_depth.dart';
import 'helpers/relief.dart';
import 'helpers/text_entry.dart' show neumorphicGrownHeight;
import 'helpers/whole_words.dart';
import 'shapes.dart' show NeumorphicShapes;
import 'styled.dart';
import 'theme.dart';
import 'work_mark.dart';
import 'helpers/inner_shade.dart' show NeumorphicOutline;

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// A groove's height, the floor left round its knob, a held key's height and its least width.
const double _groove = 54, _rim = 5, _key = 48, _holdWidth = 176;

/// Slide to confirm, for a step that shouldn't happen by accident, such as a payment. The user drags a knob to the end
/// of its track. If they let go earlier, it goes back.
///
/// [onConfirm] can return a Future: the knob shows that it is working and then a check mark, or goes back if it fails.
/// Once done it stays done; give it a new key to start again.
///
/// Without dragging: press the knob, then the end of the track. With the keyboard, use the arrow keys and Enter.
///
/// ```dart
/// NeumorphicSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class NeumorphicSlideToConfirm extends StatelessWidget {
  /// A slider with [label] that calls [onConfirm] at the end.
  const NeumorphicSlideToConfirm({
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

  /// The text on the track, which says what it does.
  final String label;

  /// Called at the end; null disables it. While its Future runs, it can't be used again.
  final RawConfirmCallback? onConfirm;

  /// The text while the Future of [onConfirm] runs; null says "Working" in the user's language.
  final String? workingLabel;

  /// The text when it is done; null says "Done" in the user's language.
  final String? doneLabel;

  /// The icon on the knob; null shows an arrow.
  final Widget? icon;

  /// Whether it destroys something. Its text and icon are then red.
  final bool isDestructiveAction;

  /// Called with the error when [onConfirm] fails; null reports it to Flutter.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [NeumorphicThemeData.confirmStyle]. `backgroundColor` is for the track behind the knob,
  /// and `foregroundColor` for the text.
  ///
  /// Doesn't use `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = neumorphicGrownHeight(context, _groove);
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
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final states = details.states;
    final look = neumorphicStyleOf([style, t.confirmStyle], states);
    final failed = details.state == RawWorkState.failed;
    final atWork =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final (floor, onFloor) = _floorOf(c, look, isDestructiveAction);
    final knob = height - 2 * _rim;
    final held = neumorphicHeldKey(t);
    final motion = NeumorphicMotion.of(context);
    return NeumorphicOutOfUse(
      off: states.contains(WidgetState.disabled),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: LayoutBuilder(
          builder: (context, box) {
            final at = (box.maxWidth - height) * details.progress;
            final armed = details.isArmed;
            final atEnd = atWork || armed && details.progress > 0.5;
            // In the middle, clear of the knob at both ends; words longer than that take the room up to the end the
            // knob isn't at.
            final clear = height + _rim;
            final start = clear + (armed && !atEnd ? at : 0);
            final sign = failed ? _signRoom(context) : 0.0;
            final words = _wordsOf(t, look);
            final long =
                _width(context, details.label, words) + sign >
                box.maxWidth - 2 * start;
            final face = Stack(
              alignment: Alignment.center,
              children: [
                ExcludeSemantics(
                  child: _SplitInk(
                    share: details.progress <= 0
                        ? 0
                        : details.progress >= 1
                        ? 1
                        : (at + height / 2) / box.maxWidth,
                    filled: onFloor,
                    ahead: failed || isDestructiveAction
                        ? c.danger
                        : look.foregroundColor ?? c.text,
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
                      child: Center(
                        heightFactor: 1,
                        child: _Words(
                          details.label,
                          style: words,
                          sign: failed
                              ? neumorphicGlyph(context, RawGlyph.warning)
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
                // A press on the seat confirms now.
                PositionedDirectional(
                  end: _rim,
                  width: knob,
                  height: knob,
                  child: ExcludeSemantics(
                    child: AnimatedOpacity(
                      opacity: armed ? 1 : 0,
                      duration: motion.state,
                      child: Center(
                        child: neumorphicGlyph(
                          context,
                          RawGlyph.check,
                          size: MediaQuery.textScalerOf(context).scale(20),
                          color: c.mark,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
            final glyph = PositionedDirectional(
              start: _rim + at,
              width: knob,
              height: knob,
              child: _KnobGlyph(
                details: details,
                icon: icon,
                ink: isDestructiveAction ? c.danger : c.text,
              ),
            );
            return _Depths(
              states: states,
              builder: (context, depths, child) {
                _SlidePainter painter({required bool carries}) => _SlidePainter(
                  carries: carries,
                  colors: c,
                  elevation: neumorphicElevation(t, look),
                  flat: NeumorphicFlatScope.of(context),
                  groove: neumorphicCut(context, look, t.shapes.capsule),
                  round: neumorphicCut(
                    context,
                    look,
                    held == null
                        ? t.shapes.circle(knob)
                        : NeumorphicShapes.nested(held, _rim),
                  ),
                  side: neumorphicBorderSide(t, look, c.edge, 1.5),
                  floor: floor,
                  own: look.backgroundColor != null || isDestructiveAction,
                  at: at,
                  progress: details.progress,
                  knob: knob,
                  showsSeat: !long || armed,
                  depths: depths,
                  direction: Directionality.of(context),
                );
                // The knob runs over the words in the groove.
                return CustomPaint(
                  painter: painter(carries: false),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      child!,
                      Positioned.fill(
                        child: CustomPaint(painter: painter(carries: true)),
                      ),
                      glyph,
                    ],
                  ),
                );
              },
              child: face,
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
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Hold to confirm, for a step that shouldn't happen by accident, such as deleting. The user holds the button, Enter or
/// Space until it is full. A screen reader gets two steps instead.
///
/// [onConfirm] can return a Future: the button shows that it is working and then a check mark, or says that it failed.
/// Once done it stays done; give it a new key to start again.
///
/// ```dart
/// NeumorphicHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class NeumorphicHoldToConfirm extends StatelessWidget {
  /// A button with [label] that calls [onConfirm] when it has been held long enough.
  const NeumorphicHoldToConfirm({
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

  /// The text on the button, which says what it does.
  final String label;

  /// Called when it has been held long enough; null disables it. While its Future runs, it can't be used again.
  final RawConfirmCallback? onConfirm;

  /// How long it has to be held.
  final Duration duration;

  /// The text while the Future of [onConfirm] runs; null says "Working" in the user's language.
  final String? workingLabel;

  /// The text when it is done; null says "Done" in the user's language.
  final String? doneLabel;

  /// An icon before the text; null shows none, or a warning with [isDestructiveAction].
  final Widget? icon;

  /// Whether it destroys something. It is then red.
  final bool isDestructiveAction;

  /// Called with the error when [onConfirm] fails; null reports it to Flutter.
  final RawConfirmErrorCallback? onError;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [NeumorphicThemeData.confirmStyle]. `backgroundColor` is for the colour that fills it, and
  /// `foregroundColor` for the icon and the text.
  ///
  /// Doesn't use `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`.
  final NeumorphicStyle? style;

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
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final states = details.states;
    final state = details.state;
    final look = neumorphicStyleOf([style, t.confirmStyle], states);
    final (floor, onFloor) = _floorOf(c, look, isDestructiveAction);
    final share = switch (state) {
      RawWorkState.waiting => details.progress,
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final words = _wordsOf(t, look);
    final own =
        icon ??
        (isDestructiveAction
            ? neumorphicGlyph(context, RawGlyph.warning)
            : null);
    final sign = switch (state) {
      RawWorkState.waiting => own,
      RawWorkState.working => const _Turning(),
      RawWorkState.done => neumorphicGlyph(context, RawGlyph.check),
      _ => neumorphicGlyph(context, RawGlyph.warning),
    };
    return NeumorphicOutOfUse(
      off: states.contains(WidgetState.disabled),
      child: RawTapTargetPadding(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _holdWidth,
            minHeight: neumorphicGrownHeight(context, t.density.height(_key)),
          ),
          child: _Depths(
            states: {
              ...states,
              // It stays in until what filled it has run back.
              if (share > 0) WidgetState.pressed,
            },
            builder: (context, depths, child) => CustomPaint(
              painter: _HeldPainter(
                colors: c,
                elevation: neumorphicElevation(t, look),
                flat: NeumorphicFlatScope.of(context),
                shape: neumorphicCut(
                  context,
                  look,
                  t.shapes.corner(t.shapes.control),
                ),
                side: neumorphicBorderSide(t, look, c.edge, 1.5),
                floor: floor,
                own: look.backgroundColor != null || isDestructiveAction,
                share: share,
                depths: depths,
                direction: Directionality.of(context),
              ),
              // Its words go in with it.
              child: Transform.translate(
                offset: Offset(0, depths.down),
                child: child,
              ),
            ),
            child: ExcludeSemantics(
              child: _SplitInk(
                share: share,
                filled: onFloor,
                ahead: isDestructiveAction || state == RawWorkState.failed
                    ? c.danger
                    : look.foregroundColor ?? c.text,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18 + t.density.paddingDelta,
                    vertical: 8,
                  ),
                  // As wide as the words at rest, so that a word of help in their place moves nothing beside the key.
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Visibility.maintain(
                        visible: false,
                        child: _Words(label, style: words, sign: own),
                      ),
                      _Words(details.label, style: words, sign: sign),
                    ],
                  ),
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
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The floor behind a knob and in a held key, and the words on it: the pigment, as a slider's, or the danger colour for a
// step that destroys, deep enough in either mode for light words.
(Color, Color) _floorOf(NeumorphicColors c, RawStyleOf look, bool danger) {
  final given = look.backgroundColor;
  if (given == null && danger) {
    final red = c.danger;
    return (
      neumorphicLightness(red.computeLuminance()) > 44
          ? neumorphicAtLightness(red, 44)
          : red,
      const Color(0xFFFFFFFF),
    );
  }
  return (given ?? c.mark, neumorphicForegroundOn(given ?? c.mark, c));
}

TextStyle _wordsOf(NeumorphicThemeData t, RawStyleOf look) =>
    t.textTheme.title.merge(look.textStyle);

/// How much it is raised by a hovering mouse and by the keyboard focus, and how far it is pressed in, each from 0 to 1.
typedef _Depth = ({double swell, double lift, double down});

class _DepthTween extends Tween<_Depth> {
  _DepthTween({super.end});

  @override
  _Depth lerp(double t) {
    final a = begin ?? end!, b = end!;
    return (
      swell: a.swell + (b.swell - a.swell) * t,
      lift: a.lift + (b.lift - a.lift) * t,
      down: a.down + (b.down - a.down) * t,
    );
  }
}

// Eases a part's [states] into depths. [child] stays as it is while they move.
class _Depths extends StatelessWidget {
  const _Depths({
    required this.states,
    required this.builder,
    required this.child,
  });

  final Set<WidgetState> states;
  final ValueWidgetBuilder<_Depth> builder;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = NeumorphicMotion.of(context);
    final off = states.contains(WidgetState.disabled);
    final down = !off && states.contains(WidgetState.pressed);
    final keyed = !off && states.contains(WidgetState.focused);
    return TweenAnimationBuilder<_Depth>(
      tween: _DepthTween(
        end: (
          swell: !off && !down && !keyed && states.contains(WidgetState.hovered)
              ? 1
              : 0,
          lift: keyed ? 1 : 0,
          down: down ? 1 : 0,
        ),
      ),
      duration: motion.press,
      curve: motion.enter,
      builder: builder,
      child: child,
    );
  }
}

// What is on the knob: its arrow, the turning mark at work, a check once it is done.
class _KnobGlyph extends StatelessWidget {
  const _KnobGlyph({
    required this.details,
    required this.icon,
    required this.ink,
  });

  final RawConfirmDetails details;
  final Widget? icon;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final c = NeumorphicTheme.of(context).colors;
    final size = MediaQuery.textScalerOf(context).scale(20);
    return ExcludeSemantics(
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: details.state == RawWorkState.done
                ? c.pigmentTextOnTint
                : ink,
            size: size,
            applyTextScaling: false,
          ),
          child: switch (details.state) {
            RawWorkState.working => const NeumorphicWorkMark(
              state: RawWorkState.working,
              semanticLabel: '',
            ),
            RawWorkState.done => neumorphicGlyph(context, RawGlyph.check),
            _ => icon ?? neumorphicGlyph(context, RawGlyph.forward),
          },
        ),
      ),
    );
  }
}

// The turning mark on a filled key, in the colour of the words there.
class _Turning extends StatelessWidget {
  const _Turning();

  @override
  Widget build(BuildContext context) => NeumorphicWorkMark(
    state: RawWorkState.working,
    size: 18,
    semanticLabel: '',
    style: NeumorphicStyle(
      backgroundColor: WidgetStatePropertyAll(IconTheme.of(context).color),
    ),
  );
}

// Words over a floor that fills under them: in one colour as far as it reaches and in the other beyond.
class _SplitInk extends StatelessWidget {
  const _SplitInk({
    required this.share,
    required this.filled,
    required this.ahead,
    required this.child,
  });

  final double share;
  final Color filled;
  final Color ahead;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final split = share > 0 && share < 1;
    final color = split
        ? const Color(0xFF000000)
        : share <= 0
        ? ahead
        : filled;
    // One tree whether it is split or not.
    return ShaderMask(
      blendMode: split ? BlendMode.srcIn : BlendMode.dst,
      shaderCallback: (box) => RawLinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [filled, filled, ahead, ahead],
        stops: [0, share.clamp(0, 1), share.clamp(0, 1), 1],
      ).createShader(box, textDirection: Directionality.of(context)),
      child: IconTheme.merge(
        data: IconThemeData(
          color: color,
          size: MediaQuery.textScalerOf(context).scale(18),
          applyTextScaling: false,
        ),
        child: child,
      ),
    );
  }
}

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(18) + 8;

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

// The words in a groove or on a key, on as many lines as large text takes, in the colour of the glyphs there.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (sign case final sign?) ...[sign, const SizedBox(width: 8)],
      Flexible(
        child: NeumorphicWholeWords(
          child: neumorphicLabel(
            Text(
              text,
              textAlign: TextAlign.center,
              style: style.copyWith(color: IconTheme.of(context).color),
            ),
          ),
        ),
      ),
    ],
  );
}

// The groove with its floor filled as far as the knob has gone, the seat where it ends and the knob over both. The
// keys deepen the groove and raise the knob, a pointer swells it, a finger brings it closer to the floor.
class _SlidePainter extends CustomPainter {
  const _SlidePainter({
    required this.carries,
    required this.colors,
    required this.elevation,
    required this.flat,
    required this.groove,
    required this.round,
    required this.side,
    required this.floor,
    required this.own,
    required this.at,
    required this.progress,
    required this.knob,
    required this.showsSeat,
    required this.depths,
    required this.direction,
  });

  /// Whether it draws the knob, above the text, or the track, below it.
  final bool carries;

  final NeumorphicColors colors;
  final NeumorphicReliefDepth elevation;
  final bool flat;
  final OutlinedBorder groove;
  final OutlinedBorder round;
  final BorderSide side;
  final Color floor;
  final bool own;
  final double at;
  final double progress;
  final double knob;
  final bool showsSeat;
  final _Depth depths;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final box = Offset.zero & size;
    final rtl = direction == TextDirection.rtl;
    final outline = groove.neumorphicPath(box, textDirection: direction);
    Rect placed(double from) => Rect.fromLTWH(
      rtl ? size.width - _rim - from - knob : _rim + from,
      (size.height - knob) / 2,
      knob,
      knob,
    );
    final place = placed(at);
    final body = round.neumorphicPath(place, textDirection: direction);
    if (carries) {
      _knob(canvas, place, body);
      return;
    }
    const light = (Offset(-3, -3), 7.0), dark = (Offset(3, 3), 7.0);
    neumorphicPaintPressed(
      canvas,
      outline,
      c,
      light: light,
      dark: dark,
      flat: flat,
      elevation: elevation,
    );
    if (showsSeat) {
      neumorphicPaintPressed(
        canvas,
        round.neumorphicPath(
          placed(size.width - knob - 2 * _rim).deflate(3),
          textDirection: direction,
        ),
        c,
        light: (const Offset(-1.5, -1.5), 3),
        dark: (const Offset(1.5, 1.5), 3),
        flat: flat,
        elevation: elevation,
      );
    }
    if (progress > 0) {
      // Round the knob, as the groove is round it; it comes out from under the knob as that sets off.
      final reach =
          at + size.height / 2 * (1 + (progress * 10).clamp(0.0, 1.0));
      final filled = rtl
          ? Rect.fromLTRB(size.width - reach, 0, size.width, size.height)
          : Rect.fromLTRB(0, 0, reach, size.height);
      canvas
        ..save()
        ..clipPath(groove.neumorphicPath(filled, textDirection: direction));
      // The groove's own floor there, under the groove's shade in its colour's tones, as the slider's.
      neumorphicPaintPressed(
        canvas,
        outline,
        c,
        light: light,
        dark: dark,
        tone: floor,
        surface: neumorphicLinearGradient(filled, rtl ? 270 : 90, [
          own ? floor : c.markHi,
          floor,
        ]),
        flat: flat,
        elevation: elevation,
      );
      canvas.restore();
    }
    if (side.style != BorderStyle.none) {
      groove.copyWith(side: side).paint(canvas, box, textDirection: direction);
    }
    final lift = depths.lift;
    if (lift > 0 && !flat) {
      // The groove's deeper hollow lies round the knob, never over it.
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(box.inflate(8))
            ..addPath(body, Offset.zero),
        );
      neumorphicPaintHollowFocus(canvas, outline, c, amount: lift);
      canvas.restore();
    }
  }

  void _knob(Canvas canvas, Rect place, Path body) {
    final c = colors;
    final (:swell, :lift, :down) = depths;
    neumorphicPaintRaised(
      canvas,
      body,
      c,
      light: (const Offset(-2, -2), 5),
      dark: (const Offset(3, 3), 8),
      lightColor: c.highlightSoft,
      surface: neumorphicLinearGradient(place, c.litAngle(145), [
        c.domeLight,
        c.domeMid,
      ]),
      flat: flat,
      elevation: elevation.copyWith(depth: elevation.depth * (1 - .45 * down)),
    );
    if (!flat) {
      neumorphicPaintHoverSwell(
        canvas,
        body,
        c,
        amount: swell,
        reach: .6,
        elevation: elevation,
      );
      neumorphicPaintFocusLift(
        canvas,
        body,
        c,
        amount: lift,
        reach: .6,
        elevation: elevation,
      );
    }
    if (flat || side.style != BorderStyle.none) {
      round
          .copyWith(
            side: side.style == BorderStyle.none
                ? BorderSide(color: c.quiet)
                : side,
          )
          .paint(canvas, place, textDirection: direction);
    }
  }

  @override
  bool shouldRepaint(_SlidePainter old) =>
      old.carries != carries ||
      old.colors != colors ||
      old.elevation != elevation ||
      old.flat != flat ||
      old.groove != groove ||
      old.round != round ||
      old.side != side ||
      old.floor != floor ||
      old.own != own ||
      old.at != at ||
      old.progress != progress ||
      old.knob != knob ||
      old.showsSeat != showsSeat ||
      old.depths != depths ||
      old.direction != direction;
}

// A key raised at rest, flush half-way in and pressed all the way, its floor filled from the start as far as it was held.
class _HeldPainter extends CustomPainter {
  const _HeldPainter({
    required this.colors,
    required this.elevation,
    required this.flat,
    required this.shape,
    required this.side,
    required this.floor,
    required this.own,
    required this.share,
    required this.depths,
    required this.direction,
  });

  final NeumorphicColors colors;
  final NeumorphicReliefDepth elevation;
  final bool flat;
  final OutlinedBorder shape;
  final BorderSide side;
  final Color floor;
  final bool own;
  final double share;
  final _Depth depths;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final box = Offset.zero & size;
    final outline = shape.neumorphicPath(box, textDirection: direction);
    final (:swell, :lift, :down) = depths;
    final up = math.max(0.0, 1 - 2 * down);
    final sunk = math.max(0.0, 2 * down - 1);
    neumorphicPaintRaised(
      canvas,
      outline,
      c,
      light: (const Offset(-4, -4), 10),
      dark: (const Offset(5, 5), 12),
      elevation: elevation.copyWith(
        depth: elevation.depth * up,
        strength: elevation.strength * up,
      ),
      flat: flat || up == 0,
    );
    final pressed = elevation.copyWith(
      depth: elevation.depth * sunk,
      strength: elevation.strength * sunk,
    );
    const light = (Offset(-3, -3), 7.0), dark = (Offset(3, 3), 7.0);
    if (sunk > 0) {
      neumorphicPaintPressed(
        canvas,
        outline,
        c,
        light: light,
        dark: dark,
        flat: flat,
        elevation: pressed,
      );
    }
    if (share > 0) {
      final rtl = direction == TextDirection.rtl;
      final reach = size.width * math.min(1, share);
      final filled = rtl
          ? Rect.fromLTRB(size.width - reach, 0, size.width, size.height)
          : Rect.fromLTRB(0, 0, reach, size.height);
      canvas
        ..save()
        ..clipRect(filled);
      neumorphicPaintPressed(
        canvas,
        outline,
        c,
        light: light,
        dark: dark,
        tone: floor,
        surface: neumorphicLinearGradient(box, rtl ? 270 : 90, [
          own ? floor : c.markHi,
          floor,
        ]),
        flat: flat,
        elevation: pressed,
      );
      canvas.restore();
    }
    if (!flat) {
      neumorphicPaintHoverSwell(
        canvas,
        outline,
        c,
        amount: swell,
        elevation: elevation,
      );
      neumorphicPaintFocusLift(
        canvas,
        outline,
        c,
        amount: lift,
        elevation: elevation,
      );
    }
    if (flat || side.style != BorderStyle.none) {
      shape
          .copyWith(
            side: side.style == BorderStyle.none
                ? BorderSide(color: c.quiet)
                : side,
          )
          .paint(canvas, box, textDirection: direction);
    }
  }

  @override
  bool shouldRepaint(_HeldPainter old) =>
      old.colors != colors ||
      old.elevation != elevation ||
      old.flat != flat ||
      old.shape != shape ||
      old.side != side ||
      old.floor != floor ||
      old.own != own ||
      old.share != share ||
      old.depths != depths ||
      old.direction != direction;
}
