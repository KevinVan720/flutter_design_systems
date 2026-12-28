/// Slide to confirm and hold to confirm: a step that should not happen by accident.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart';
import 'finish.dart';
import 'material.dart';
import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'shared/glyphs.dart';
import 'shared/spring_value.dart';
import 'shared/whole_words.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a latch pushed along its rail into the catch at the end, for a
/// step that should not happen by accident. Behind it the rail shows its colour, and
/// the catch closes on it.
///
/// [onConfirm] may return a Future: the latch stays in the catch while the work runs, then shows a check, or goes
/// back if it fails, and a screen reader hears each. Done stays
/// done; to start again, give it a new key.
///
/// Without sliding: press the latch, then its place at the end. With the
/// keyboard, the arrow keys and End move the latch and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// ApplianceSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class ApplianceSlideToConfirm extends StatelessWidget {
  /// A rail whose latch confirms in the catch at its end.
  const ApplianceSlideToConfirm({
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

  /// On the latch at rest, such as an [Icon]; null draws an arrow the way it slides.
  final Widget? icon;

  /// For what cannot be undone: the rail in the danger colour behind the latch.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// This part's style, over [ApplianceThemeData.confirmStyle]: `fill` the colour behind
  /// the latch, `foreground` and `textStyle` the words, `edge`, `side`, `shape`,
  /// `borderRadius` or `corners` the rail.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final height = math.max(_rail, _wordsHeight(context, theme));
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
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final shown = off
        ? c.lampOff
        : layered.backgroundColor ??
              (isDestructiveAction ? c.danger : c.signal);
    final ink = off
        ? c.textDisabled
        : failed
        ? c.danger
        : layered.foregroundColor ?? c.text;
    final words = layered.text(theme.textTheme.label);
    final inner = BorderRadius.circular(theme.radiusWell - _edge);
    return ApplianceSurface(
      decoration: layered
          .borderOn(
            applianceCornersOn(
              ApplianceSurfaceDecoration.well(c, radius: theme.radiusWell),
              layered,
            ),
          )
          .copyWith(
            focus: states.contains(WidgetState.focused)
                ? c.focus
                : c.focus.withValues(alpha: 0),
          ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: LayoutBuilder(
          builder: (context, box) {
            final at = (box.maxWidth - height) * details.progress;
            final clear = height + ApplianceSpacing.small;
            final direction = Directionality.of(context);
            // Under the middle of the latch.
            final turn = at + height / 2;
            final sliding = details.progress > 0 && !settled && !off;
            // Words too long for the middle take the room of the catch too, but
            // where it is waited for or holds.
            final long =
                !settled &&
                !details.isArmed &&
                _widthOf(context, details.label, words) +
                        (failed ? _sign + ApplianceSpacing.small : 0) >
                    box.maxWidth - 2 * clear;
            Widget line(Color color) => Padding(
              padding: EdgeInsetsDirectional.only(
                start: settled ? ApplianceSpacing.regular : clear,
                end: long ? ApplianceSpacing.regular : clear,
                top: ApplianceSpacing.small,
                bottom: ApplianceSpacing.small,
              ),
              child: ExcludeSemantics(
                child: _Words(
                  details.label,
                  style: words.copyWith(color: color),
                  sign: failed
                      ? applianceGlyph(
                          context,
                          RawGlyph.error,
                          size: _sign,
                          color: color,
                        )
                      : null,
                ),
              ),
            );
            return Stack(
              alignment: Alignment.center,
              children: [
                PositionedDirectional(
                  start: _edge,
                  top: _edge,
                  bottom: _edge,
                  width: turn,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: shown.withValues(
                        alpha: (details.progress * 8).clamp(0.0, 1.0),
                      ),
                      borderRadius: inner,
                    ),
                  ),
                ),
                if (!long)
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    bottom: 0,
                    width: height,
                    child: ApplianceSpringValue(
                      value: details.isArmed || settled ? 1 : 0,
                      spring: applianceSpringOf(theme.motion.snap),
                      builder: (context, closed, _) => CustomPaint(
                        painter: _Catch(
                          light: c.metalLight,
                          dark: c.metalDark,
                          closed: closed.clamp(0.0, 1.0),
                        ),
                      ),
                    ),
                  ),
                // The words in the colour's own ink where the latch has been, and
                // in the rail's beyond it: never one over the other.
                ClipRect(
                  clipper: sliding
                      ? _Side(turn, direction, behind: false)
                      : null,
                  child: Center(
                    heightFactor: 1,
                    child: line(settled && !off ? c.onColor(shown) : ink),
                  ),
                ),
                if (sliding)
                  Positioned.fill(
                    child: ClipRect(
                      clipper: _Side(turn, direction, behind: true),
                      child: Center(child: line(c.onColor(shown))),
                    ),
                  ),
                PositionedDirectional(
                  start: at + _edge,
                  top: _edge,
                  bottom: _edge,
                  width: height - 2 * _edge,
                  child: _latch(context, details, layered, inner),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // The latch: a key with grips to push it by.
  Widget _latch(
    BuildContext context,
    RawConfirmDetails details,
    RawStyleOf layered,
    BorderRadius corners,
  ) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final off = states.contains(WidgetState.disabled);
    final down =
        states.contains(WidgetState.pressed) ||
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final face = off
        ? ApplianceSurfaceDecoration.key(c).asDisabled(c)
        : ApplianceSurfaceDecoration.key(c).copyWith(lift: down ? .6 : 1);
    return AnimatedApplianceSurface(
      decoration: face.copyWith(
        radius: corners,
        foreground: off ? c.textDisabled : c.text,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: ApplianceSpacing.tight,
        children: [
          CustomPaint(
            size: const Size(4, 20),
            painter: _Grip(c.seamShade, c.seamLight),
          ),
          IconTheme.merge(
            data: IconThemeData(
              size: _sign,
              color: off ? c.textDisabled : c.text,
            ),
            child: switch (details.state) {
              RawWorkState.working => const ExcludeSemantics(
                child: ApplianceProgressRing(size: _sign, stroke: 2),
              ),
              RawWorkState.done => applianceGlyph(
                context,
                RawGlyph.check,
                size: _sign,
              ),
              _ =>
                icon ?? applianceGlyph(context, RawGlyph.forward, size: _sign),
            },
          ),
          CustomPaint(
            size: const Size(4, 20),
            painter: _Grip(c.seamShade, c.seamLight),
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a key that acts once it was held down for [duration], for a step
/// that should not happen by accident. The lamps under its words light one after the
/// other, and go out when it is let go.
///
/// [onConfirm] may return a Future: the key shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// ApplianceHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class ApplianceHoldToConfirm extends StatelessWidget {
  /// A key that confirms when it is held.
  const ApplianceHoldToConfirm({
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

  /// The icon before the words; null: none.
  final Widget? icon;

  /// For what cannot be undone: the words and the lamps in the danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// This part's style, over [ApplianceThemeData.confirmStyle]: `foreground` and
  /// `textStyle` the words, `edge`, `side`, `shape`, `borderRadius` or `corners` the
  /// key.
  final ApplianceStyle? style;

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
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final state = details.state;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final danger = isDestructiveAction || state == RawWorkState.failed;
    final full = state == RawWorkState.working || state == RawWorkState.done;
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      _ => full ? 1.0 : 0.0,
    };
    final down = states.contains(WidgetState.pressed) || share > 0;
    final ink = off
        ? c.textDisabled
        : layered.foregroundColor ?? (danger ? c.danger : c.text);
    final words = layered.text(theme.textTheme.label);
    var face = down && !off
        ? ApplianceSurfaceDecoration.keyDown(c, radius: theme.radiusKey)
        : ApplianceSurfaceDecoration.key(c, radius: theme.radiusKey);
    if (off) face = face.asDisabled(c);
    face = layered.borderOn(applianceCornersOn(face, layered));
    return applianceTapTarget(
      context,
      layered,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: _least,
          minHeight: theme.controlHeight + 8,
        ),
        child: AnimatedApplianceSurface(
          decoration: face.copyWith(
            foreground: ink,
            focus: c.focus.withValues(alpha: applianceControlLight(states)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ApplianceSpacing.regular,
              vertical: ApplianceSpacing.small,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: ApplianceSpacing.tight + ApplianceSpacing.nudge,
              children: [
                ExcludeSemantics(
                  // As wide as the words at rest, so that a word of help in their
                  // place moves nothing beside the key.
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Visibility.maintain(
                        visible: false,
                        child: _Words(
                          label,
                          style: words,
                          sign: icon == null ? null : const SizedBox(),
                        ),
                      ),
                      _Words(
                        details.label,
                        style: words.copyWith(color: ink),
                        sign: _signOf(context, state, ink),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: ApplianceSpacing.tight,
                  children: [
                    for (var i = 1; i <= _lamps; i++)
                      ApplianceLamp(
                        lit: !off && share * _lamps >= i - .5,
                        size: 5,
                        color: danger ? c.danger : null,
                        style: const ApplianceLampStyle(
                          form: ApplianceLampForm.bar,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _signOf(BuildContext context, RawWorkState state, Color ink) =>
      switch (state) {
        RawWorkState.waiting =>
          icon == null
              ? null
              : IconTheme.merge(
                  data: IconThemeData(size: _sign, color: ink),
                  child: icon!,
                ),
        RawWorkState.done => applianceGlyph(
          context,
          RawGlyph.check,
          size: _sign,
          color: ink,
        ),
        RawWorkState.failed => applianceGlyph(
          context,
          RawGlyph.error,
          size: _sign,
          color: ink,
        ),
        _ => const ApplianceProgressRing(size: _sign, stroke: 2),
      };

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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

// The rail's height, the room round the latch, a sign's side, how many lamps count a
// hold, and the least width of a key that is held.
const double _rail = 60;
const double _edge = 5;
const double _sign = 18;
const int _lamps = 5;
const double _least = 160;

// How high the rail is for its words at the reader's text size: on two lines where the
// text is large.
double _wordsHeight(BuildContext context, ApplianceThemeData theme) {
  final style = theme.textTheme.label;
  final scaler = MediaQuery.textScalerOf(context);
  final size = scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.3);
  return size * (scaler.scale(10) > 13 ? 2 : 1) + 2 * ApplianceSpacing.medium;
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

// The words in the middle of a rail or a key, on as many lines as large text takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = RawCapCenter(
      capHeightFactor: ApplianceTheme.of(context).capHeightFactor,
      child: ApplianceWholeWords(
        child: Text(text, textAlign: TextAlign.center, style: style),
      ),
    );
    final sign = this.sign;
    if (sign == null) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ApplianceSpacing.small,
      children: [
        SizedBox.square(dimension: _sign, child: sign),
        Flexible(child: words),
      ],
    );
  }
}

// The catch at the rail's end: a metal jaw above and below the latch, [closed] on it.
class _Catch extends CustomPainter {
  const _Catch({required this.light, required this.dark, required this.closed});

  final Color light;
  final Color dark;
  final double closed;

  @override
  void paint(Canvas canvas, Size size) {
    final wide = size.width * .46;
    const tall = 7.0;
    final left = (size.width - wide) / 2;
    final out = 3 * (1 - closed);
    for (final top in [-out, size.height - tall + out]) {
      final jaw = Rect.fromLTWH(left, top, wide, tall);
      canvas.drawRRect(
        RRect.fromRectAndRadius(jaw, const Radius.circular(2)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [light, dark],
          ).createShader(jaw),
      );
    }
  }

  @override
  bool shouldRepaint(_Catch old) =>
      old.light != light || old.dark != dark || old.closed != closed;
}

// Two ridges to push a latch by, each a dark line with a light one beside it.
class _Grip extends CustomPainter {
  const _Grip(this.shade, this.light);

  final Color shade;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    for (final x in [0.0, size.width - 1]) {
      canvas
        ..drawRect(Rect.fromLTWH(x, 0, 1, size.height), Paint()..color = shade)
        ..drawRect(
          Rect.fromLTWH(x + 1, 0, 1, size.height),
          Paint()..color = light,
        );
    }
  }

  @override
  bool shouldRepaint(_Grip old) => old.shade != shade || old.light != light;
}

// From the start up to [at], or the rest.
class _Side extends CustomClipper<Rect> {
  const _Side(this.at, this.direction, {required this.behind});

  final double at;
  final TextDirection direction;
  final bool behind;

  @override
  Rect getClip(Size size) {
    final x = direction == TextDirection.rtl ? size.width - at : at;
    return behind == (direction == TextDirection.ltr)
        ? Rect.fromLTRB(0, 0, x, size.height)
        : Rect.fromLTRB(x, 0, size.width, size.height);
  }

  @override
  bool shouldReclip(_Side old) =>
      old.at != at || old.direction != direction || old.behind != behind;
}
