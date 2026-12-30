import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/cap.dart';
import '../../parts/corner.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/press_timing.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../work_mark/work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// The slide's track, the knob in it and the room round the knob; the least
// width of a hold's pill, and how far it sinks while it is held.
const double _track = 56, _knob = 48, _room = 4;
const double _holdWidth = 170, _held = .98;

/// Slide to confirm: a knob on a track of recessed glass, for a step that
/// should never happen by accident, like paying. The knob goes with the finger
/// or the mouse, a trail of light behind it. At the end it confirms; let go
/// before, it springs back.
///
/// [onConfirm] may return a Future: the knob shows the work, then a check on a
/// green track, or goes back when it fails. Done stays done; to start again,
/// give it a new key.
///
/// Without sliding: press the knob, then the place that lights up at the end of
/// the track. With the keyboard, the arrow keys and End move the knob and Enter
/// confirms at the end. In a right-to-left page it runs to the left.
///
/// ```dart
/// FrostedSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: pay)
/// ```
class FrostedSlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const FrostedSlideToConfirm({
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

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// The glyph on the knob; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: the trail takes the danger's colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// This part's style, over the theme's `components.confirm`: `fill` the
  /// trail, `foreground` the words.
  ///
  /// Uses only `fill`, `foreground` and `textStyle`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final words = t.textTheme.titleMedium.at(15).semibold;
    final height = frostedGrownHeight(context, _track, words);
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: height,
      builder: (context, details) => _draw(context, t, details, words, height),
    );
  }

  Widget _draw(
    BuildContext context,
    FrostedThemeData t,
    RawConfirmDetails details,
    TextStyle words,
    double height,
  ) {
    final s = FrostedStyleLayers(
      style,
      t.components.confirm,
      details.states,
      t,
    );
    final motion = FrostedMotion.of(context);
    final state = details.state;
    final waits = state == RawWorkState.waiting;
    final failed = state == RawWorkState.failed;
    final knob = height - _track + _knob;
    final corner = t.roundEnd(height / 2);
    final radius = BorderRadius.circular(corner);
    final trail = s.fill == null
        ? _trailOf(t, isDestructiveAction)
        : [s.fill!, s.fill!];
    final ink =
        s.foreground ??
        (failed ? t.colorScheme.over : t.colorScheme.textPrimary);
    Widget track = FrostedGlass(
      material: FrostedMaterial.well,
      radius: radius,
      ring: t.isDark ? t.glass.edge : FrostedChromeMetrics.litEdge,
      clipChild: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final way = constraints.maxWidth - height;
            final style = s.resolveTextStyle(words.c(ink));
            // In the middle, clear of the knob at both ends; words longer than
            // that take the room up to the end the knob isn't at.
            const clearance = FrostedSpacing.s16;
            final clear = height + _room;
            final armed = details.isArmed;
            final atEnd =
                state == RawWorkState.working ||
                state == RawWorkState.done ||
                armed && details.progress > .5;
            // Armed, the knob has stepped forward.
            final start =
                clear + (armed && !atEnd ? way * details.progress : 0);
            final long =
                _wordsWidth(context, details.label, style).whole +
                    (failed ? _signRoom(context) : 0) >
                constraints.maxWidth - start * 2;
            final before = !long
                ? clear
                : atEnd
                ? clearance
                : start;
            final after = long && !atEnd && !armed ? clearance : clear;
            return Stack(
              alignment: Alignment.center,
              children: [
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: way * details.progress + height,
                  child: _Trail(
                    colors: trail,
                    whole: constraints.maxWidth,
                    done: state == RawWorkState.done,
                    radius: radius,
                    shown: details.progress > 0,
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: before,
                    end: after,
                    top: FrostedSpacing.s8,
                    bottom: FrostedSpacing.s8,
                  ),
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: waits && !details.isArmed
                          ? (1 - details.progress * 2.1).clamp(0, 1)
                          : 1,
                      child: _Words(
                        details.label,
                        style: style,
                        failed: failed,
                        width: constraints.maxWidth - before - after,
                      ),
                    ),
                  ),
                ),
                if (details.isArmed)
                  PositionedDirectional(
                    end: _room,
                    width: knob,
                    height: knob,
                    child: _Place(ink: t.colorScheme.textPrimary),
                  ),
                PositionedDirectional(
                  start: _room + way * details.progress,
                  width: knob,
                  height: knob,
                  child: FrostedClearing(
                    level: 0,
                    child: FrostedGlass(
                      material: FrostedMaterial.paint,
                      // Concentric in the track; round while that is.
                      radius: BorderRadius.circular(
                        corner < height / 2
                            ? math.max(0, corner - (height - knob) / 2)
                            : knob / 2,
                      ),
                      gradients: [t.colorScheme.buttonFill],
                      sheen: t.colorScheme.buttonSheen,
                      shadows: t.shadows.button,
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: motion.base,
                          switchInCurve: motion.curve,
                          switchOutCurve: motion.curve,
                          child: KeyedSubtree(
                            key: ValueKey(state),
                            child: _sign(context, t, state),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
    track = FrostedFocusRing(
      shown: details.states.contains(WidgetState.focused),
      radius: corner,
      child: track,
    );
    return FrostedDim(off: onConfirm == null, child: track);
  }

  // What is on the knob: which way, the work, and that it is done.
  Widget _sign(BuildContext context, FrostedThemeData t, RawWorkState state) {
    final size = MediaQuery.textScalerOf(context).scale(20);
    return switch (state) {
      RawWorkState.working => FrostedTheme(
        // The knob is the page's text colour: the mark is the other theme's.
        data: t.isDark
            ? FrostedTheme.lightOf(context)
            : FrostedTheme.darkOf(context),
        child: const FrostedWorkMark(
          state: RawWorkState.working,
          semanticLabel: '',
        ),
      ),
      RawWorkState.done => FrostedGlyph(
        RawGlyph.check,
        size: size,
        color: t.colorScheme.onButton,
      ),
      _ => IconTheme.merge(
        data: IconThemeData(size: size, color: t.colorScheme.onButton),
        child: icon ?? const FrostedGlyph(RawGlyph.forward),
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
      ..add(ObjectFlagProperty.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a pill that fills while it is held, for a step that should
/// never happen by accident, like deleting. Full, it confirms; let go before,
/// it runs back and says to keep holding.
///
/// [onConfirm] may return a Future: the pill shows the work, then a check, or
/// that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// FrostedHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, icon: const Icon(FrostedGlyphs.delete), onConfirm: delete)
/// ```
class FrostedHoldToConfirm extends StatelessWidget {
  /// A pill that says [label] and calls [onConfirm] once it is full.
  const FrostedHoldToConfirm({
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

  /// The words on the pill: what holding does.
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

  /// Whether it deletes something: the pill takes the danger's colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// This part's style, over the theme's `components.confirm`: `fill` what
  /// fills the pill, `foreground` the glyph and the words.
  ///
  /// Uses only `fill`, `foreground` and `textStyle`.
  final FrostedStyle? style;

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
    final t = context.frostedTheme;
    final s = FrostedStyleLayers(
      style,
      t.components.confirm,
      details.states,
      t,
    );
    final motion = FrostedMotion.of(context);
    final plain = t.textTheme.labelLarge;
    final height = frostedGrownHeight(
      context,
      t.controlHeights.atDensity(t.density).medium,
      plain,
    );
    final corner = t.roundEnd(height / 2);
    final radius = BorderRadius.circular(corner);
    final ink =
        s.foreground ??
        (isDestructiveAction
            ? t.colorScheme.danger
            : t.colorScheme.textPrimary);
    final words = s.resolveTextStyle(plain.c(ink));
    final glyph = MediaQuery.textScalerOf(context).scale(16);
    final pressed = details.states.contains(WidgetState.pressed);
    final trail = s.fill == null
        ? _trailOf(t, isDestructiveAction)
        : [s.fill!, s.fill!];
    final sign = switch (details.state) {
      RawWorkState.waiting => icon,
      final state => FrostedWorkMark(state: state, size: 16, semanticLabel: ''),
    };
    Widget pill = FrostedGlass(
      material: isDestructiveAction
          ? FrostedMaterial.paint
          : FrostedMaterial.pane,
      radius: radius,
      color: isDestructiveAction
          ? t.colorScheme.dangerSubtle
          : t.isDark
          ? t.colorScheme.textPrimary.withValues(
              alpha: FrostedChromeMetrics.glassStepNight,
            )
          : null,
      sheen: isDestructiveAction ? null : t.glass.rim,
      clipChild: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height, minWidth: _holdWidth),
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: details.state == RawWorkState.waiting
                      ? details.progress.clamp(0, 1)
                      : 0,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RawLinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: trail,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FrostedChromeMetrics.buttonInset,
                vertical: FrostedSpacing.s4,
              ),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: FrostedChromeMetrics.buttonGap,
                  children: [
                    if (sign != null)
                      IconTheme.merge(
                        data: IconThemeData(size: glyph, color: ink),
                        child: AnimatedSwitcher(
                          duration: motion.base,
                          child: KeyedSubtree(
                            key: ValueKey(details.state),
                            child: sign,
                          ),
                        ),
                      ),
                    Flexible(
                      // As wide as its own words, so a word of help in their
                      // place does not move what stands beside the pill.
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Visibility.maintain(
                            visible: false,
                            child: _Words(label, style: words),
                          ),
                          _Words(details.label, style: words),
                        ],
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
    pill = AnimatedScale(
      scale: pressed ? _held : 1,
      duration: frostedPressTiming(motion, pressed: pressed),
      curve: motion.curve,
      child: pill,
    );
    pill = FrostedFocusRing(
      shown: details.states.contains(WidgetState.focused),
      hovered:
          details.states.contains(WidgetState.hovered) &&
          details.state == RawWorkState.waiting &&
          !pressed,
      radius: corner,
      child: pill,
    );
    return FrostedDim(off: onConfirm == null, child: pill);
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
      ..add(ObjectFlagProperty.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: const Duration(milliseconds: 1100),
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

// The light behind the knob: the spectrum's, or the danger's.
List<Color> _trailOf(FrostedThemeData t, bool destructive) {
  final hue = destructive ? t.hues.coral : t.hues.iris;
  final alpha = destructive ? .42 : .62;
  return [
    hue.a.withValues(alpha: alpha),
    (destructive ? hue.a : hue.b).withValues(alpha: alpha),
  ];
}

// What the sign of a failed step takes beside the words.
double _signRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) + FrostedSpacing.s8;

// How wide [text] is on one line, and its widest word.
({double whole, double word}) _wordsWidth(
  BuildContext context,
  String text,
  TextStyle style,
) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: MediaQuery.boldTextOf(context)
          ? style.copyWith(fontWeight: FontWeight.bold)
          : style,
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final widths = (
    whole: painter.maxIntrinsicWidth,
    word: painter.minIntrinsicWidth,
  );
  painter.dispose();
  return widths;
}

// The words on a track or a pill: in the middle, on as many lines as large
// text takes.
class _Words extends StatelessWidget {
  const _Words(
    this.text, {
    required this.style,
    this.failed = false,
    this.width,
  });

  final String text;
  final TextStyle style;
  final bool failed;

  // The room there is: large words in little room are drawn smaller before one
  // of them is broken in two.
  final double? width;

  TextStyle _fitted(BuildContext context, double sign) {
    final room = width == null ? 0.0 : width! - sign;
    if (room <= 0) return style;
    final word = _wordsWidth(context, text, style).word;
    if (word <= room) return style;
    return style.copyWith(
      fontSize: (style.fontSize ?? kDefaultFontSize) * room / word * .99,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sign = MediaQuery.textScalerOf(context).scale(16);
    final words = frostedCapCentred(
      Text(
        text,
        style: _fitted(context, failed ? _signRoom(context) : 0),
        textAlign: TextAlign.center,
      ),
    );
    if (!failed) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: FrostedSpacing.s8,
      children: [
        FrostedGlyph(RawGlyph.error, size: sign, color: style.color),
        Flexible(child: words),
      ],
    );
  }
}

// The light the knob leaves behind it, one gradient along the whole track, and
// green once it is done.
class _Trail extends StatelessWidget {
  const _Trail({
    required this.colors,
    required this.whole,
    required this.done,
    required this.radius,
    required this.shown,
  });

  final List<Color> colors;
  final double whole;
  final bool done;
  final BorderRadius radius;
  final bool shown;

  @override
  Widget build(BuildContext context) {
    final motion = FrostedMotion.of(context);
    final good = context.frostedTheme.hues.mint.a.withValues(alpha: .5);
    return AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: motion.fast,
      child: RawClipRRect(
        borderRadius: radius,
        child: OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          minWidth: whole,
          maxWidth: whole,
          child: AnimatedContainer(
            duration: motion.slow,
            curve: motion.curve,
            decoration: BoxDecoration(
              gradient: RawLinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: done ? [good, good] : colors,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The place at the end that confirms, lit for its press.
class _Place extends StatelessWidget {
  const _Place({required this.ink});

  final Color ink;

  @override
  Widget build(BuildContext context) {
    final motion = FrostedMotion.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motion.base,
      curve: motion.curve,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.scale(scale: .8 + .2 * v, child: child),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ink.withValues(alpha: .1),
          border: Border.all(color: ink, width: FrostedStrokes.regular),
        ),
        child: Center(
          child: FrostedGlyph(
            RawGlyph.check,
            size: MediaQuery.textScalerOf(context).scale(20),
            color: ink,
          ),
        ),
      ),
    );
  }
}
