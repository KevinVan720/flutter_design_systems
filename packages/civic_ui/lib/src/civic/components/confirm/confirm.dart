/// Confirmations nobody gives by accident: a knob slid along a track, and a
/// button held until it has filled.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/fit_words.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/spinner_arc.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a knob on a track, for a step that should never happen by
/// accident, like paying. The knob goes with the finger or the mouse and fills
/// the track behind it. At the end it confirms; let go before, it goes back.
///
/// [onConfirm] may return a Future: the knob shows the work, then a check, or
/// it goes back when it fails. Done stays done; to start again, give it a new
/// key.
///
/// Without sliding: press the knob, then the place that opens at the end of
/// the track. With the keyboard, the arrow keys and End move the knob and
/// Enter confirms at the end. In a right-to-left page it runs to the left.
///
/// ```dart
/// CivicSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class CivicSlideToConfirm extends StatelessWidget {
  /// A track that says [label] and calls [onConfirm] at its end.
  const CivicSlideToConfirm({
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

  /// The icon on the knob; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: what the knob leaves behind it is in the
  /// danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// This slide's style, over [CivicThemeData.confirmStyle].
  /// Reads only `fill` (what the knob leaves behind it), `foreground` (the
  /// words), `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`,
  /// `depth` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final height = RawControlBox.grownHeight(
      context,
      t.controlHeight,
      context.civicText.button,
    );
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: height,
      builder: (context, details) => CivicSpringValue(
        value: details.states.contains(WidgetState.focused) ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) => _draw(context, details, height, focus),
      ),
    );
  }

  Widget _draw(
    BuildContext context,
    RawConfirmDetails details,
    double height,
    double focus,
  ) {
    final t = context.civicTheme;
    final states = details.states;
    final so = RawStyleOf([style, t.confirmStyle], states);
    final direction = Directionality.of(context);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final run = _Run.of(t, so, danger: isDestructiveAction);
    final outline = civicShape(t, so, RawCorner.small);
    final edge = civicFieldEdgeOf(t, so);
    final inner = civicInset(outline, edge, direction);
    final words = context.civicText.button.merge(so.textStyle);
    return civicCast(
      so.shadows,
      outline,
      CustomPaint(
        painter: CivicWellPainter(
          fill: off ? t.disabledFill : t.background,
          edgeColor: off
              ? t.rule
              : failed
              ? t.danger
              : so.sideColor ?? civicFieldEdgeColorOf(t, so),
          edge: edge,
          focus: focus,
          focusColor: t.focus,
          focusEdgeColor: t.border,
          shape: outline,
          textDirection: direction,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: LayoutBuilder(
            builder: (context, box) {
              final at = (box.maxWidth - height) * details.progress;
              // In the middle, clear of the knob at both ends; words longer
              // than that take the room up to the end the knob isn't at.
              final clear = height + CivicSpacing.s8;
              final armed = details.isArmed;
              final atEnd = settled || armed && details.progress > 0.5;
              // Armed, the knob has stepped forward.
              final start = clear + (armed && !atEnd ? at : 0);
              final long =
                  _widthOf(context, details.label, words) +
                      (failed ? _signRoom(context) : 0) >
                  box.maxWidth - 2 * start;
              final before = !long
                  ? clear
                  : atEnd
                  ? CivicSpacing.s16
                  : start;
              final after = long && !atEnd && !armed ? CivicSpacing.s16 : clear;
              Widget line(Color color) => Padding(
                padding: EdgeInsetsDirectional.only(
                  start: before,
                  end: after,
                  top: CivicSpacing.s8,
                  bottom: CivicSpacing.s8,
                ),
                child: ExcludeSemantics(
                  child: _Words(
                    details.label,
                    style: words.copyWith(color: color),
                    sign: failed ? RawGlyph.error : null,
                  ),
                ),
              );
              // What is filled goes round the knob, to its far side; it grows
              // from the start as the knob leaves it.
              final reach = settled
                  ? box.maxWidth
                  : at + height * math.min(1, details.progress / .08);
              return Stack(
                alignment: Alignment.center,
                children: [
                  line(
                    off
                        ? t.textDisabled
                        : failed
                        ? t.danger
                        : so.foregroundColor ?? t.textPrimary,
                  ),
                  if (details.progress > 0)
                    Positioned.fill(
                      child: ClipPath(
                        clipper: ShapeBorderClipper(
                          shape: inner,
                          textDirection: direction,
                        ),
                        child: ClipRect(
                          clipper: _Upto(reach, direction),
                          // The same words on the run, where it has come.
                          child: ColoredBox(
                            color: run.fill,
                            child: Center(child: line(run.words)),
                          ),
                        ),
                      ),
                    ),
                  if (armed)
                    PositionedDirectional(
                      end: edge,
                      top: edge,
                      bottom: edge,
                      width: height - 2 * edge,
                      child: _EndPlace(shape: inner),
                    ),
                  PositionedDirectional(
                    start: edge + at,
                    top: edge,
                    bottom: edge,
                    width: height - 2 * edge,
                    child: _Knob(
                      states: settled ? const {} : states,
                      run: run,
                      off: off,
                      focus: focus,
                      depth: settled ? 0 : so.depth ?? t.edge.depth,
                      shape: inner,
                      sign: (color) => switch (details.state) {
                        RawWorkState.working => CivicSpinnerArc(
                          size: _signSize(context),
                          color: color,
                          ring: color.withValues(alpha: .35),
                        ),
                        final state => CivicGlyphSlot(
                          state == RawWorkState.done
                              ? const CivicGlyph(RawGlyph.check)
                              : icon ?? const CivicGlyph(RawGlyph.forward),
                          size: _sign,
                          color: color,
                          applyTextScaling: true,
                        ),
                      },
                    ),
                  ),
                ],
              );
            },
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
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
/// CivicHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class CivicHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const CivicHoldToConfirm({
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

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// This button's style, over [CivicThemeData.confirmStyle].
  /// Reads only `fill` (what fills it), `foreground` (its icon and words),
  /// `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`, `depth`
  /// and `shadows`.
  final CivicStyle? style;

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
    builder: (context, details) => CivicSpringValue(
      value: details.states.contains(WidgetState.focused) ? 1 : 0,
      role: CivicMotionRole.focus,
      effects: true,
      // Held, the button sinks onto its edge and stays there while it fills.
      builder: (context, focus, _) => CivicSpringValue(
        value: details.states.contains(WidgetState.pressed) ? 1 : 0,
        role: CivicMotionRole.press,
        builder: (context, press, _) => _draw(context, details, focus, press),
      ),
    ),
  );

  Widget _draw(
    BuildContext context,
    RawConfirmDetails details,
    double focus,
    double press,
  ) {
    final t = context.civicTheme;
    final states = details.states;
    final so = RawStyleOf([style, t.confirmStyle], states);
    final direction = Directionality.of(context);
    final state = details.state;
    final off = states.contains(WidgetState.disabled);
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final run = _Run.of(t, so, danger: isDestructiveAction);
    Color tint(Color color, double alpha) =>
        Color.alphaBlend(color.withValues(alpha: alpha), t.background);
    // A secondary button's own colours, until it fills.
    final danger = isDestructiveAction || state == RawWorkState.failed;
    final (fill, ink, edge) = off
        ? (t.disabledFill, t.textDisabled, t.rule)
        : danger
        ? (
            tint(t.danger, t.isDark ? 0.2 : 0.12),
            t.danger,
            tint(t.danger, t.isDark ? 0.45 : 0.4),
          )
        : (t.secondaryFill, t.onSecondary, t.secondaryEdge);
    final hovered = states.contains(WidgetState.hovered) && share == 0 && !off;
    final depth = so.depth ?? t.edge.depth;
    final sink = t.edge.sinks ? press.clamp(0.0, 1.0) : 0.0;
    final outline = civicShape(t, so, RawCorner.small);
    final height = RawControlBox.grownHeight(
      context,
      t.controlHeight,
      context.civicText.button,
    );
    final words = context.civicText.button.merge(so.textStyle);

    // The sign and the words, as wide as the words at rest, so that a word of
    // help in their place moves nothing beside the button.
    Widget content(Color color) {
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon == null
              ? null
              : CivicGlyphSlot(
                  icon!,
                  size: _sign,
                  color: color,
                  applyTextScaling: true,
                ),
        RawWorkState.done => CivicGlyph(
          RawGlyph.check,
          size: _sign,
          color: color,
          applyTextScaling: true,
        ),
        RawWorkState.failed => CivicGlyph(
          RawGlyph.error,
          size: _sign,
          color: color,
          applyTextScaling: true,
        ),
        _ => CivicSpinnerArc(
          size: _signSize(context),
          color: color,
          ring: color.withValues(alpha: .35),
        ),
      };
      Widget line(Widget? sign, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s8,
        children: [
          ?sign,
          Flexible(
            child: _Words(text, style: words.copyWith(color: color)),
          ),
        ],
      );
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CivicSpacing.s20,
          vertical: CivicSpacing.s8,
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

    return civicCast(
      so.shadows,
      outline,
      CustomPaint(
        painter: CivicSurfacePainter(
          fill: hovered ? Color.lerp(fill, edge, .5)! : fill,
          edgeColor: so.sideColor ?? (share > 0 ? run.edge : edge),
          edgeHeight: depth,
          press: sink,
          focus: focus,
          focusColor: t.focus,
          barColor: t.focusBar,
          side: civicSignalSide(t, so) ?? so.side,
          shape: outline,
          textDirection: direction,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: _holdWidth, minHeight: height),
          child: ClipPath(
            clipper: _FaceClip(outline, depth * sink, direction),
            child: Padding(
              padding: EdgeInsets.only(
                top: depth * sink,
                bottom: depth * (1 - sink),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  content(
                    Color.lerp(so.foregroundColor ?? ink, t.onFocus, focus)!,
                  ),
                  if (share > 0)
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, box) => ClipRect(
                          clipper: _Upto(box.maxWidth * share, direction),
                          child: ColoredBox(
                            color: run.fill,
                            child: Center(child: content(run.words)),
                          ),
                        ),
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// The least width of a button that is held.
const double _holdWidth = 160;

// A sign beside the words or on the knob, at the reader's normal text size.
const double _sign = 22;

double _signSize(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(_sign);

// What a sign takes beside the words.
double _signRoom(BuildContext context) => _signSize(context) + CivicSpacing.s8;

// What fills the track or the button, a button's own colours: the fill, its
// words and the edge it stands on.
@immutable
class _Run {
  const _Run(this.fill, this.words, this.edge);

  factory _Run.of(CivicThemeData t, RawStyleOf so, {required bool danger}) {
    final own = danger
        ? _Run(t.destructiveFill, t.onDestructiveFill, t.destructiveEdge)
        : _Run(t.buttonFill, t.onButtonFill, t.buttonEdge);
    final given = so.backgroundColor;
    if (given == null) return own;
    return _Run(
      given,
      RawPalette.readableTone(own.words, on: [given], ratio: 4.5),
      Color.lerp(given, const Color(0xFF000000), .4)!,
    );
  }

  final Color fill, words, edge;
}

// The knob: a button on its solid edge, which sinks while it is held; the
// keyboard floods it yellow.
class _Knob extends StatelessWidget {
  const _Knob({
    required this.states,
    required this.run,
    required this.off,
    required this.focus,
    required this.depth,
    required this.shape,
    required this.sign,
  });

  final Set<WidgetState> states;
  final _Run run;
  final bool off;
  final double focus, depth;
  final OutlinedBorder shape;
  final Widget Function(Color color) sign;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final held = states.contains(WidgetState.pressed);
    return CivicSpringValue(
      value: held || states.contains(WidgetState.hovered) ? 1 : 0,
      role: CivicMotionRole.press,
      effects: true,
      builder: (context, over, _) => CivicSpringValue(
        value: held ? 1 : 0,
        role: CivicMotionRole.press,
        builder: (context, press, _) {
          final sink = t.edge.sinks ? press.clamp(0.0, 1.0) : 0.0;
          return CustomPaint(
            painter: CivicSurfacePainter(
              fill: off
                  ? t.rule
                  : Color.lerp(run.fill, run.edge, .6 * over.clamp(0.0, 1.0))!,
              edgeColor: off ? t.textDisabled : run.edge,
              edgeHeight: depth,
              press: sink,
              focus: focus,
              focusColor: t.focus,
              barColor: t.focusBar,
              shape: shape,
              textDirection: Directionality.of(context),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                top: depth * sink,
                bottom: depth * (1 - sink),
              ),
              child: Center(
                child: sign(
                  Color.lerp(
                    off ? t.textDisabled : run.words,
                    t.onFocus,
                    focus,
                  )!,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// The place at the end that confirms, once the knob was pressed: a button too.
class _EndPlace extends StatelessWidget {
  const _EndPlace({required this.shape});

  final OutlinedBorder shape;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 150),
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
      child: CustomPaint(
        painter: CivicSurfacePainter(
          fill: t.secondaryFill,
          edgeColor: t.secondaryEdge,
          edgeHeight: t.edge.depth,
          press: 0,
          focus: 0,
          focusColor: t.focus,
          barColor: t.focusBar,
          shape: shape,
          textDirection: Directionality.of(context),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: t.edge.depth),
          child: Center(
            child: CivicGlyph(
              RawGlyph.check,
              size: _sign,
              color: t.onSecondary,
              applyTextScaling: true,
            ),
          ),
        ),
      ),
    );
  }
}

// The words in the middle of a track or a button, on as many lines as large
// text takes, and set smaller before a word is broken in two.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final RawGlyph? sign;

  @override
  Widget build(BuildContext context) {
    final words = RawCapCenter(
      capHeightFactor: context.civicText.capHeight,
      child: CivicFitText(
        text,
        style: style,
        textAlign: TextAlign.center,
        most: double.infinity,
      ),
    );
    if (sign == null) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CivicSpacing.s8,
      children: [
        CivicGlyph(
          sign!,
          size: _sign,
          color: style.color,
          applyTextScaling: true,
        ),
        Flexible(child: words),
      ],
    );
  }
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

// The surface and its edge in one outline, from where a press has sunk it.
class _FaceClip extends CustomClipper<Path> {
  const _FaceClip(this.shape, this.sunk, this.direction);

  final OutlinedBorder shape;
  final double sunk;
  final TextDirection direction;

  @override
  Path getClip(Size size) => shape.getOuterPath(
    Rect.fromLTRB(0, sunk, size.width, size.height),
    textDirection: direction,
  );

  @override
  bool shouldReclip(_FaceClip old) =>
      old.shape != shape || old.sunk != sunk || old.direction != direction;
}
