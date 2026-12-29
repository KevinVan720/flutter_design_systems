/// Slide to confirm and hold to confirm: a step that should not happen by accident.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'feedback.dart';
import 'parts/backlight.dart';
import 'theme.dart';
import 'whole_words.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a loose cap pushed along a channel in the case onto the switch
/// at its end, for a step that should not happen by accident. Light follows it along
/// the channel, and on the switch it goes down.
///
/// [onConfirm] may return a Future: the cap stays on the switch while the work runs, then shows a check, or goes
/// back if it fails, and a screen reader hears each. Done stays
/// done; to start again, give it a new key.
///
/// Without sliding: press the cap, then its place at the end. With the
/// keyboard, the arrow keys and End move the cap and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// KeycapSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class KeycapSlideToConfirm extends StatelessWidget {
  /// A channel whose cap confirms on the switch at its end.
  const KeycapSlideToConfirm({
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

  /// On the cap at rest, such as an [Icon]; null draws an arrow the way it slides.
  final Widget? icon;

  /// For what cannot be undone: the cap and the light in the danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// This part's style, over [KeycapThemeData.confirmStyle]: `fill` the cap and the
  /// light, `foreground` and `textStyle` the words, `side`, `shape`, `borderRadius` or
  /// `corners` the channel.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final height = math.max(_channel, _wordsHeight(context, theme));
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
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final light = off
        ? c.accent.top.withValues(alpha: 0)
        : layered.backgroundColor ??
              (isDestructiveAction ? c.danger.top : c.accent.top);
    final ink = off
        ? c.textDisabled
        : failed
        ? c.dangerText
        : layered.foregroundColor ?? c.text;
    final words = theme.textTheme.label.merge(layered.textStyle);
    final radius = theme.radius(RawCorner.small) + _edge;
    return KeycapWell(
      radius: layered.borderRadius ?? BorderRadius.circular(radius),
      style: RawStyle(
        side: WidgetStatePropertyAll(layered.side),
        shape: WidgetStatePropertyAll(layered.shape),
        corners: WidgetStatePropertyAll(layered.corners),
      ),
      borderColor: states.contains(WidgetState.focused)
          ? keycapFocusLight(c)
          : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: LayoutBuilder(
          builder: (context, box) {
            final at = (box.maxWidth - height) * details.progress;
            final clear = height + KeycapSpacing.small;
            // Words too long for the middle take the room of the switch too, but
            // where it is waited for or holds.
            final long =
                !settled &&
                !details.isArmed &&
                _widthOf(context, details.label, words) +
                        (failed ? _sign + KeycapSpacing.small : 0) >
                    box.maxWidth - 2 * clear;
            return Stack(
              alignment: Alignment.center,
              children: [
                if (!long)
                  PositionedDirectional(
                    end: _edge,
                    top: _edge,
                    bottom: _edge,
                    width: height - 2 * _edge,
                    // Where the key goes: a hollow of its size.
                    child: Opacity(
                      // Gone once the key lies in it.
                      opacity: ((1 - details.progress) * 6).clamp(0.0, 1.0),
                      child: KeycapWell(
                        radius: BorderRadius.circular(
                          theme.radius(RawCorner.small),
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                // The floor in the key's colour as far as it came, round the key.
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: at + height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: light.withValues(
                        alpha:
                            light.a *
                            .4 *
                            (details.progress * 8).clamp(0.0, 1.0),
                      ),
                      borderRadius: BorderRadius.circular(radius),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: settled ? KeycapSpacing.regular : clear,
                    end: long ? KeycapSpacing.regular : clear,
                    top: KeycapSpacing.small,
                    bottom: KeycapSpacing.small,
                  ),
                  child: ExcludeSemantics(
                    child: _Words(
                      details.label,
                      style: words.copyWith(color: ink),
                      sign: failed
                          ? keycapGlyph(
                              context,
                              RawGlyph.error,
                              size: _sign,
                              color: ink,
                            )
                          : null,
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: at + _edge,
                  top: _edge,
                  bottom: _edge,
                  width: height - 2 * _edge,
                  child: _cap(context, details, layered, height - 2 * _edge),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // The cap: held it goes down a little, on the switch it goes all the way.
  Widget _cap(
    BuildContext context,
    RawConfirmDetails details,
    RawStyleOf layered,
    double side,
  ) {
    final theme = KeycapTheme.of(context);
    final states = details.states;
    final down =
        details.isArmed ||
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    var face = keycapKeyDecoration(
      theme,
      isDestructiveAction ? KeycapKind.danger : KeycapKind.accent,
      {...states}..remove(WidgetState.pressed),
      strength: KeycapStrength.full,
    );
    if (layered.backgroundColor case final fill?) {
      face = RawStyleOf([KeycapButton.styleFrom(fill: fill)], states).on(face);
    }
    face = face.copyWith(
      travel: down
          ? 1
          : states.contains(WidgetState.pressed)
          ? .3
          : 0,
    );
    return AnimatedKeycapCap(
      decoration: face,
      walls: keycapWalls(
        theme,
        math.min(side, theme.controlHeight),
        KeycapStrength.full,
      ),
      seated: false,
      child: Center(
        child: switch (details.state) {
          RawWorkState.working => ExcludeSemantics(
            child: KeycapSpinner(size: _sign, color: face.legend),
          ),
          RawWorkState.done => keycapGlyph(
            context,
            RawGlyph.check,
            size: _sign,
            color: face.legend,
          ),
          _ => IconTheme.merge(
            data: IconThemeData(size: _sign, color: face.legend),
            child:
                icon ??
                keycapGlyph(
                  context,
                  RawGlyph.forward,
                  size: _sign,
                  color: face.legend,
                ),
          ),
        },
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a key that acts once it was held down for [duration], for a step
/// that should not happen by accident. It stays down while the light along its front
/// edge fills, and comes up when it is let go.
///
/// [onConfirm] may return a Future: the key shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// KeycapHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class KeycapHoldToConfirm extends StatelessWidget {
  /// A key that confirms when it is held.
  const KeycapHoldToConfirm({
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

  /// For what cannot be undone: the words and the light in the danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// This part's style, over [KeycapThemeData.confirmStyle]: `fill` the light,
  /// `foreground` and `textStyle` the words, `side`, `shape`, `borderRadius`, `corners`
  /// and `depth` the key.
  final KeycapStyle? style;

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
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final state = details.state;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final strength = keycapStrengthOf(theme, layered);
    final off = states.contains(WidgetState.disabled);
    final danger = isDestructiveAction || state == RawWorkState.failed;
    final full = state == RawWorkState.working || state == RawWorkState.done;
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      _ => full ? 1.0 : 0.0,
    };
    final light =
        layered.backgroundColor ?? (danger ? c.danger.top : c.accent.top);
    var face = keycapKeyDecoration(
      theme,
      KeycapKind.alpha,
      states,
      latched: full,
      strength: strength,
      ground: KeycapGroundScope.of(context),
    );
    face = RawStyleOf([
      RawStyle(
        shape: WidgetStatePropertyAll(layered.shape),
        corners: WidgetStatePropertyAll(layered.corners),
        borderRadius: WidgetStatePropertyAll(layered.borderRadius),
        side: WidgetStatePropertyAll(layered.side),
      ),
    ], states).on(face, theme.shapeScheme.corners);
    if (layered.depth case final deep?) face = face.copyWith(depth: deep);
    final ink = off
        ? c.textDisabled
        : layered.foregroundColor ?? (danger ? c.dangerOnKey : face.legend);
    final height = KeycapMetrics.grown(
      context,
      layered.minimumSize?.height ?? theme.controlHeight + 8,
      theme.textTheme.label,
    );
    final words = theme.textTheme.label.merge(layered.textStyle);
    return RawTapTargetPadding(
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: _least, minHeight: height),
        child: AnimatedKeycapCap(
          decoration: face,
          walls: keycapWalls(theme, theme.controlHeight, strength),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              // The light along the front edge: off it is a slot in the plastic.
              Positioned(
                left: KeycapSpacing.medium,
                right: KeycapSpacing.medium,
                bottom: 5,
                height: _strip,
                child: CustomPaint(
                  painter: _LightPainter(
                    off: face.wall,
                    light: light,
                    share: share,
                    direction: Directionality.of(context),
                  ),
                ),
              ),
              Padding(
                padding:
                    keycapLegendPadding(
                      theme,
                      KeycapSpacing.regular,
                      strength,
                    ).add(
                      const EdgeInsets.only(
                        top: KeycapSpacing.tight,
                        bottom: KeycapSpacing.medium,
                      ),
                    ),
                child: Align(
                  alignment: keycapLegendAlignment(theme, strength),
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ExcludeSemantics(
                    // As wide as the words at rest, so that a word of help in their
                    // place moves nothing beside the key.
                    child: Stack(
                      alignment: keycapLegendAlignment(theme, strength),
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
                ),
              ),
            ],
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
        RawWorkState.done => keycapGlyph(
          context,
          RawGlyph.check,
          size: _sign,
          color: ink,
        ),
        RawWorkState.failed => keycapGlyph(
          context,
          RawGlyph.error,
          size: _sign,
          color: ink,
        ),
        _ => KeycapSpinner(size: _sign, color: ink),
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

// The channel's height, the room round the cap, a sign's side, the light's height on
// a held key, and the least width of one.
const double _channel = 60;
const double _edge = 5;
const double _sign = 18;
const double _strip = 4;
const double _least = 160;

// How high the channel is for its words at the reader's text size: on two lines
// where the text is large.
double _wordsHeight(BuildContext context, KeycapThemeData theme) {
  final style = theme.textTheme.label;
  final scaler = MediaQuery.textScalerOf(context);
  final size = scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.3);
  return size * (scaler.scale(10) > 13 ? 2 : 1) + 2 * KeycapSpacing.medium;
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

// The words in the middle of a channel or a key, on as many lines as large text
// takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = RawCapCenter(
      child: KeycapWholeWords(
        child: Text(text, textAlign: TextAlign.center, style: style),
      ),
    );
    final sign = this.sign;
    if (sign == null) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: KeycapSpacing.small,
      children: [
        SizedBox.square(dimension: _sign, child: sign),
        Flexible(child: words),
      ],
    );
  }
}

// The light along a key's front edge, lit up to [share].
class _LightPainter extends CustomPainter {
  const _LightPainter({
    required this.off,
    required this.light,
    required this.share,
    required this.direction,
  });

  final Color off;
  final Color light;
  final double share;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(whole, Paint()..color = off);
    if (share <= 0) return;
    final w = math.max(size.height, size.width * share);
    final lit = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        direction == TextDirection.rtl ? size.width - w : 0,
        0,
        w,
        size.height,
      ),
      Radius.circular(size.height / 2),
    );
    canvas
      ..drawRRect(
        lit.inflate(2),
        Paint()
          ..color = light.withValues(alpha: .5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawRRect(lit, Paint()..color = light);
  }

  @override
  bool shouldRepaint(_LightPainter old) =>
      old.off != off ||
      old.light != light ||
      old.share != share ||
      old.direction != direction;
}
