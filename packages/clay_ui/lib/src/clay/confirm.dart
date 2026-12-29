/// Confirmations nobody gives by accident: a lump of clay pushed along a groove,
/// and a key held until it has sunk all the way in.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'shared/corners.dart';
import 'shared/glyph_slot.dart';
import 'shared/spring.dart';
import 'shared/words_fit.dart';
import 'surface.dart';
import 'theme.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// The groove a slide runs in, and the clay left round the lump in it; the least
// width of a key that is held.
const double _groove = 56, _rim = 4, _holdWidth = 170;

/// Slide to confirm: a lump of clay in a groove, for a step that should never
/// happen by accident, like paying. The lump is pushed along with the finger or
/// the mouse and leaves a run of [ClayColors.accent] clay behind it. At the end
/// it confirms and settles into the groove; let go before, it rolls back.
///
/// [onConfirm] may return a Future: the lump shows the work, then a check on
/// green clay, or it rolls back when it fails. Done stays done; to start again,
/// give it a new key.
///
/// Without sliding: press the lump, then the hollow that opens at the end of the
/// groove. With the keyboard, the arrow keys and End move the lump and Enter
/// confirms at the end. In a right-to-left page it runs to the left.
///
/// ```dart
/// ClaySlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class ClaySlideToConfirm extends StatelessWidget {
  /// A groove that says [label] and calls [onConfirm] at its end.
  const ClaySlideToConfirm({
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

  /// The words in the groove: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The glyph on the lump; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: the run behind the lump is danger red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// This slide's own style, over [ClayThemeData.confirmStyle]: `fill` the run
  /// behind the lump, `foreground` the words.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = clayGrownHeight(context, _groove);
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
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final focused = states.contains(WidgetState.focused);
    final done = details.state == RawWorkState.done;
    final failed = details.state == RawWorkState.failed;
    final fill = done
        ? c.success
        : layered.backgroundColor ??
              (isDestructiveAction ? c.danger : c.accent);
    final groove = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: Color.lerp(c.well, c.track, off ? 0.15 : 0.3),
        radius: height / 2,
      ),
      theme,
      layered,
      RawCorner.full,
    ).copyWith(focus: focused ? 1 : 0, focusColor: c.focus);
    final lump = height - 2 * _rim;
    // What lies in the groove keeps to its corners less the rim.
    final inside = math.max(0.0, groove.radius - _rim);
    final words = _confirmWords(theme).merge(layered.textStyle);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: AnimatedClaySurface(
        decoration: groove,
        child: LayoutBuilder(
          builder: (context, box) {
            final way = box.maxWidth - height;
            final at = way * details.progress;
            // In the middle, clear of the lump at both ends; words longer than
            // that take the room up to the end the lump isn't at.
            final clear = height + _rim;
            final armed = details.isArmed;
            final atEnd =
                done ||
                details.state == RawWorkState.working ||
                armed && details.progress > 0.5;
            // Armed, the lump has stepped forward.
            final start = clear + (armed && !atEnd ? at : 0);
            final long =
                clayWidestWord(context, [details.label], words, whole: true) +
                    (failed ? _signRoom(context) : 0) >
                box.maxWidth - 2 * start;
            final before = !long
                ? clear
                : atEnd
                ? ClaySpacing.regular
                : start;
            final after = long && !atEnd && !armed
                ? ClaySpacing.regular
                : clear;
            Widget line(Color ink) => Padding(
              padding: EdgeInsetsDirectional.only(
                start: before,
                end: after,
                top: ClaySpacing.small,
                bottom: ClaySpacing.small,
              ),
              child: ExcludeSemantics(
                child: _Words(
                  details.label,
                  style: words.copyWith(color: ink),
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
                      ? c.textDisabled
                      : failed
                      ? c.dangerText
                      : layered.foregroundColor ?? c.text,
                ),
                if (details.progress > 0) ...[
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: at + height,
                    child: AnimatedClaySurface(
                      decoration: clayNestedIn(
                        ClaySurfaceDecoration.raised(
                          c,
                          color: fill,
                        ).copyWith(shadowOpacity: 0),
                        groove,
                        EdgeInsets.zero,
                      ),
                    ),
                  ),
                  // The same words in the run's own colour, where it has come.
                  Positioned.fill(
                    child: ClipRect(
                      clipper: _Upto(
                        at + height / 2,
                        Directionality.of(context),
                      ),
                      child: Center(child: line(c.onColor(fill))),
                    ),
                  ),
                ],
                if (details.isArmed)
                  PositionedDirectional(
                    end: _rim,
                    width: lump,
                    height: lump,
                    child: _Hollow(fill: fill, radius: inside),
                  ),
                PositionedDirectional(
                  start: _rim + at,
                  width: lump,
                  height: lump,
                  child: _Lump(
                    details: details,
                    radius: inside,
                    trail: fill,
                    child: _sign(context, c, details.state),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // What is on the lump: which way, the work, and that it is done.
  Widget _sign(BuildContext context, ClayColors c, RawWorkState state) {
    final size = MediaQuery.textScalerOf(context).scale(20);
    return switch (state) {
      RawWorkState.working => const ClayWorkMark(
        state: RawWorkState.working,
        semanticLabel: '',
      ),
      _ => ClayGlyphSlot(
        state == RawWorkState.done
            ? clayGlyph(context, RawGlyph.check)
            : icon ?? clayGlyph(context, RawGlyph.forward),
        size: size,
        color: onConfirm == null ? c.textDisabled : c.onColor(c.knob),
      ),
    };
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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

/// Hold to confirm: a key that sinks as it is held, for a step that should never
/// happen by accident, like deleting. Coloured clay runs into it from its start;
/// full, it confirms. Let go before, it comes back up and says to keep holding.
///
/// [onConfirm] may return a Future: the key shows the work, then comes up in
/// green, or says that it failed. Done stays done; to start again, give it a new
/// key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// ClayHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class ClayHoldToConfirm extends StatelessWidget {
  /// A key that says [label] and calls [onConfirm] once it is full.
  const ClayHoldToConfirm({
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

  /// Whether it deletes something: its words and the clay that fills it are
  /// danger red.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// This key's own style, over [ClayThemeData.confirmStyle]: `fill` the clay
  /// that fills it, `foreground` its glyph and words.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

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
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final state = details.state;
    final fill =
        layered.backgroundColor ?? (isDestructiveAction ? c.danger : c.accent);
    // How far the clay has run into it, and how far it has sunk for that.
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working => 1.0,
      _ => 0.0,
    };
    final radius = clayCornerRadius(theme, layered, RawCorner.medium);
    final done = state == RawWorkState.done;
    final up = off
        ? ClaySurfaceDecoration.flat(
            c,
            radius: radius,
          ).copyWith(shadowOpacity: 0)
        : ClaySurfaceDecoration.raised(
            c,
            color: done ? c.success : null,
            radius: radius,
          );
    final sunk = ClaySurfaceDecoration.well(
      c,
      color: Color.lerp(c.well, c.track, 0.45),
      radius: radius,
    );
    final ink = off
        ? c.textDisabled
        : done
        ? c.onColor(c.success)
        : layered.foregroundColor ??
              (isDestructiveAction || state == RawWorkState.failed
                  ? c.dangerText
                  : c.text);
    final glyph = MediaQuery.textScalerOf(context).scale(18);

    // The mark and the words, as wide as the words at rest, so that a word of
    // help in their place moves nothing beside the key.
    Widget content(Color ink) {
      final words = _confirmWords(theme)
          .merge(layered.textStyle)
          .copyWith(color: ink);
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon == null ? null : ClayGlyphSlot(icon!, size: glyph, color: ink),
        RawWorkState.done => clayGlyph(
          context,
          RawGlyph.check,
          size: glyph,
          color: ink,
        ),
        _ => ClayWorkMark(state: state, size: 18, semanticLabel: ''),
      };
      Widget line(Widget? sign, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sign != null) ...[sign, const SizedBox(width: ClaySpacing.small)],
          Flexible(child: _Words(text, style: words)),
        ],
      );
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpacing.large,
          vertical: ClaySpacing.small,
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

    return clayTapTarget(
      context,
      layered,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: _holdWidth,
          minHeight: clayGrownHeight(context, theme.controlHeight),
        ),
        child: ClaySpring(
          // A press pushes it in at once, as any key; the hold does the rest.
          target: pressed || state == RawWorkState.working ? 1 : 0,
          damping: theme.motion.pressSpring.dampingRatio,
          stiffness: theme.motion.pressSpring.stiffness,
          builder: (context, press) {
            final held = press.clamp(0.0, 1.0);
            final sink = held * (0.35 + 0.65 * share);
            final face = clayStyledDecoration(
              ClaySurfaceDecoration.lerp(up, sunk, sink),
              theme,
              layered,
              RawCorner.medium,
              own: radius,
            );
            return ClaySpring(
              target: states.contains(WidgetState.focused) ? 1 : 0,
              damping: theme.motion.liftSpring.dampingRatio,
              stiffness: theme.motion.liftSpring.stiffness,
              builder: (context, focus) => ClaySpring(
                target:
                    states.contains(WidgetState.hovered) &&
                        !pressed &&
                        state == RawWorkState.waiting
                    ? 0.6
                    : 0,
                damping: theme.motion.liftSpring.dampingRatio,
                stiffness: theme.motion.liftSpring.stiffness,
                builder: (context, lift) => ClaySurface(
                  decoration: face.copyWith(
                    press: held * (1 - sink),
                    lift: lift.clamp(0, 1),
                    focus: focus.clamp(0, 1),
                    focusColor: c.focus,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      content(ink),
                      if (share > 0)
                        Positioned.fill(
                          child: ClayCornerClip(
                            radius: face.radius,
                            shape: face.shape,
                            child: LayoutBuilder(
                              builder: (context, box) => Stack(
                                alignment: Alignment.center,
                                children: [
                                  PositionedDirectional(
                                    start: 0,
                                    top: 0,
                                    bottom: 0,
                                    width: box.maxWidth * share,
                                    child: ClaySurface(
                                      decoration: ClaySurfaceDecoration.raised(
                                        c,
                                        color: fill,
                                        radius: math.min(radius, 12),
                                      ).copyWith(shadowOpacity: 0),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: ClipRect(
                                      clipper: _Upto(
                                        box.maxWidth * share,
                                        Directionality.of(context),
                                      ),
                                      child: Center(
                                        child: content(c.onColor(fill)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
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
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

TextStyle _confirmWords(ClayThemeData theme) => theme.textTheme.label.copyWith(
  fontWeight: FontWeight.w600,
  fontVariations: clayWeight(FontWeight.w600),
);

// The lump in its groove: soft, so it gives lengthways while it is pushed, and at
// the end it settles into the groove, level with the run behind it.
class _Lump extends StatelessWidget {
  const _Lump({
    required this.details,
    required this.trail,
    required this.radius,
    required this.child,
  });

  final RawConfirmDetails details;
  final double radius;
  final Color trail;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final pushed = states.contains(WidgetState.pressed);
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final face = states.contains(WidgetState.disabled)
        ? ClaySurfaceDecoration.flat(c, color: c.knobDisabled, radius: radius)
        : ClaySurfaceDecoration.raised(
            c,
            color: c.knob,
            radius: radius,
          ).copyWith(
            elevation: settled ? 0.35 : 1,
            press: pushed ? 1 : 0,
            lift: states.contains(WidgetState.hovered) && !pushed && !settled
                ? 1
                : 0,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
            focusColor: c.focus,
            // Its shadow takes the run's hue, as the slider's ball does.
            shade: details.progress > 0
                ? Color.lerp(c.shadeOf(c.knob), c.shadeOf(trail), 0.5)
                : null,
          );
    return ClaySpring(
      target: pushed ? 1 : 0,
      damping: 0.6,
      stiffness: 500,
      builder: (context, give) => LayoutBuilder(
        builder: (context, box) {
          final side = box.maxHeight;
          return OverflowBox(
            alignment: AlignmentDirectional.centerEnd,
            minWidth: side + 8 * give,
            maxWidth: side + 8 * give,
            minHeight: side - 3 * give,
            maxHeight: side - 3 * give,
            child: AnimatedClaySurface(
              decoration: face,
              child: Center(child: child),
            ),
          );
        },
      ),
    );
  }
}

// The place at the end that confirms: a hollow the lump would fill.
class _Hollow extends StatelessWidget {
  const _Hollow({required this.fill, required this.radius});

  final Color fill;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = ClayTheme.of(context).colors;
    final floor = Color.lerp(c.well, fill, 0.3)!;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: RawMotionPolicy.of(context).reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.7 + 0.3 * t, child: child),
      ),
      child: ClaySurface(
        decoration: ClaySurfaceDecoration.well(c, color: floor, radius: radius),
        child: Center(
          child: clayGlyph(
            context,
            RawGlyph.check,
            size: MediaQuery.textScalerOf(context).scale(20),
            color: c.text,
          ),
        ),
      ),
    );
  }
}

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(18) + ClaySpacing.small;

// The words in the middle of a groove or a key, on as many lines as large text
// takes. Where a word is wider than [room] all of them are drawn smaller, before
// one is broken in two.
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
    final theme = ClayTheme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    var fitted = scaler;
    if (room case final room?) {
      fitted = clayScalerToFit(
        scaler,
        fontSize: style.fontSize ?? 15,
        widest: clayWidestWord(context, [text], style),
        maxWidth: room - (failed ? _signRoom(context) : 0),
      );
    }
    final words = RawCapCenter(
      capHeightFactor: theme.capHeightFactor,
      child: Text(
        text,
        textAlign: TextAlign.center,
        textScaler: fitted,
        style: style,
      ),
    );
    if (!failed) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        clayGlyph(
          context,
          RawGlyph.error,
          size: scaler.scale(18),
          color: style.color,
        ),
        const SizedBox(width: ClaySpacing.small),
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
