/// Slide to confirm and hold to confirm: a step that should not happen by accident.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'feedback.dart';
import 'hud_marks.dart';
import 'label.dart';
import 'theme.dart';
import 'whole_words.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a sled pushed along a channel onto a guarded place at its
/// end, for a step that should not happen by accident. Segments light behind it, and
/// the guard's stripes open for it.
///
/// [onConfirm] may return a Future: the sled stays at the end while the work runs, then shows a check, or goes back
/// if it fails, and a screen reader hears each. Done stays
/// done; to start again, give it a new key.
///
/// Without sliding: press the sled, then its place at the end. With the
/// keyboard, the arrow keys and End move the sled and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// CyberdeckSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class CyberdeckSlideToConfirm extends StatelessWidget {
  /// A track whose sled confirms at its end.
  const CyberdeckSlideToConfirm({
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

  /// In the sled at rest, such as an [Icon]; null draws an arrow the way it slides.
  final Widget? icon;

  /// For what cannot be undone: the sled, the segments and the guard in the danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// This part's style, over [CyberdeckThemeData.confirmStyle]: `fill` the sled and
  /// the segments, `foreground` and `textStyle` the words, `side` or `edge` the
  /// channel's line, `shape`, `borderRadius` or `corners` its cuts.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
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
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.confirmStyle], states);
    final off = states.contains(WidgetState.disabled);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final lit = off
        ? c.edge
        : layered.backgroundColor ??
              (isDestructiveAction ? c.danger : _litOf(c));
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final ink = off
        ? c.textFaint
        : failed
        ? c.danger
        : layered.foregroundColor ?? c.text;
    final words = _lettering(context, theme, details.label, layered);
    return CyberdeckPips(
      shown: states.contains(WidgetState.focused),
      color: c.focusMark,
      border: border,
      spec: CyberdeckPipSpec.cut(defaultCut),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.well,
          shape: border.copyWith(
            side:
                layered.side ??
                BorderSide(
                  color: cyberdeckStateEdge(layered, off ? c.rule : c.edge),
                  width: theme.stroke,
                ),
          ),
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: border,
            textDirection: Directionality.of(context),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: LayoutBuilder(
              builder: (context, box) {
                final at = (box.maxWidth - height) * details.progress;
                final clear = height + CyberdeckSpacing.small;
                // Words too long for the middle take the room of the guard too, but
                // where it is waited for or holds.
                final long =
                    !settled &&
                    !details.isArmed &&
                    _widthOf(context, words.$1, words.$2) +
                            (failed ? _sign + CyberdeckSpacing.small : 0) >
                        box.maxWidth - 2 * clear;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: settled ? CyberdeckSpacing.regular : clear,
                        end: long ? CyberdeckSpacing.regular : clear,
                        top: CyberdeckSpacing.small,
                        bottom: CyberdeckSpacing.medium,
                      ),
                      child: ExcludeSemantics(
                        child: _Words(
                          words.$1,
                          style: words.$2.copyWith(color: ink),
                          sign: failed
                              ? cyberdeckGlyph(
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
                      start: _edge,
                      end: height + _edge,
                      bottom: _edge,
                      height: _bead,
                      child: CustomPaint(
                        painter: _Magazine(
                          lit: lit,
                          off: c.rule,
                          share: settled ? 1 : details.progress,
                          direction: Directionality.of(context),
                        ),
                      ),
                    ),
                    if (!long)
                      PositionedDirectional(
                        end: 0,
                        top: 0,
                        bottom: 0,
                        width: height,
                        child: _guard(context, details, lit),
                      ),
                    PositionedDirectional(
                      start: at + _edge,
                      top: _edge,
                      bottom: _edge,
                      width: height - 2 * _edge,
                      child: _sled(context, details, lit),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // The place that confirms, behind its stripes; once the sled was pressed they
  // open on a check.
  Widget _guard(BuildContext context, RawConfirmDetails details, Color lit) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final armed = details.isArmed;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: armed ? lit : c.edge, width: theme.stroke),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (armed)
            Center(
              child: cyberdeckGlyph(
                context,
                RawGlyph.check,
                size: _sign,
                color: lit,
              ),
            ),
          if (theme.effects.hazardStripes)
            AnimatedFractionallySizedBox(
              duration: RawMotion.durationOf(CyberdeckMotion.of(context).strip),
              curve: RawMotion.curveOf(CyberdeckMotion.of(context).strip),
              alignment: Alignment.topCenter,
              heightFactor: armed ? .12 : 1,
              child: CustomPaint(
                painter: CyberdeckHazardPainter(
                  lit.withValues(alpha: .6),
                  stripes: theme.effects.stripes,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // The sled: a cut block with an arrow. Held, it is lighter.
  Widget _sled(BuildContext context, RawConfirmDetails details, Color lit) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final off = states.contains(WidgetState.disabled);
    final held = states.contains(WidgetState.pressed);
    final onLit = off ? c.textFaint : _onLit(c, lit, isDestructiveAction);
    return CyberdeckSurface(
      border: cyberdeckBorder(theme, RawCorner.small),
      fill: off
          ? c.disabled
          : held
          ? cyberdeckMix(lit, const Color(0xFFFFFFFF), .16)
          : lit,
      edge: off ? c.disabled : lit,
      width: theme.stroke,
      foreground: onLit,
      builder: (context, ink) => Center(
        child: switch (details.state) {
          RawWorkState.working => ExcludeSemantics(
            child: CyberdeckSpinner(size: _sign, color: ink),
          ),
          RawWorkState.done => cyberdeckGlyph(
            context,
            RawGlyph.check,
            size: _sign,
            color: ink,
          ),
          _ => IconTheme.merge(
            data: IconThemeData(size: _sign, color: ink),
            child:
                icon ??
                cyberdeckGlyph(
                  context,
                  RawGlyph.forward,
                  size: _sign,
                  color: ink,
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a button that acts once it was held down for [duration], for a
/// step that should not happen by accident. Segments load across it, and drop when it
/// is let go.
///
/// [onConfirm] may return a Future: the button shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// CyberdeckHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class CyberdeckHoldToConfirm extends StatelessWidget {
  /// A button that confirms when it is held.
  const CyberdeckHoldToConfirm({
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

  /// For what cannot be undone: the words, the line and the segments in the danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// This part's style, over [CyberdeckThemeData.confirmStyle]: `fill` the segments,
  /// `foreground` and `textStyle` the words, `side` or `edge` the line, `shape`,
  /// `borderRadius` or `corners` the cuts.
  final CyberdeckStyle? style;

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
    final theme = CyberdeckTheme.of(context);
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
    final lit =
        layered.backgroundColor ??
        (danger ? c.danger : (full ? c.fill : _litOf(c)));
    final rest = _lettering(context, theme, label, layered);
    final now = _lettering(context, theme, details.label, layered);
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final line = off ? c.disabled : (danger ? c.danger : c.line);
    return cyberdeckTarget(
      layered,
      CyberdeckPips(
        shown: states.contains(WidgetState.focused),
        color: c.focusMark,
        border: border,
        spec: CyberdeckPipSpec.cut(defaultCut),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _least,
            minHeight: cyberdeckGrownHeight(context, theme.controlHeight + 4),
          ),
          child: CyberdeckSurface(
            style: layered,
            border: border,
            fill: off
                ? c.disabled
                : full
                ? lit
                : states.contains(WidgetState.hovered) && share == 0
                ? cyberdeckOver(c.surface, line, .14)
                : c.surface,
            edge: cyberdeckStateEdge(layered, line),
            width: layered.side?.width ?? theme.stroke,
            foreground: off
                ? c.textFaint
                : full
                ? _onLit(c, lit, danger)
                : layered.foregroundColor ?? (danger ? c.danger : c.text),
            duration: RawMotion.durationOf(
              CyberdeckMotion.of(context, own: layered.motion).state,
            ),
            builder: (context, ink) => Stack(
              fit: StackFit.passthrough,
              children: [
                if (!full && !off)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _Magazine(
                        lit: lit,
                        wash: cyberdeckMix(c.surface, lit, .18),
                        off: c.rule,
                        share: share,
                        loads: true,
                        direction: Directionality.of(context),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    18,
                    CyberdeckSpacing.small,
                    18,
                    CyberdeckSpacing.medium,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: ExcludeSemantics(
                      // As wide as the words at rest, so that a word of help in their
                      // place moves nothing beside the button.
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Visibility.maintain(
                            visible: false,
                            child: _Words(
                              rest.$1,
                              style: rest.$2,
                              sign: icon == null ? null : const SizedBox(),
                            ),
                          ),
                          _Words(
                            now.$1,
                            style: now.$2.copyWith(color: ink),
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
        RawWorkState.done => cyberdeckGlyph(
          context,
          RawGlyph.check,
          size: _sign,
          color: ink,
        ),
        RawWorkState.failed => cyberdeckGlyph(
          context,
          RawGlyph.error,
          size: _sign,
          color: ink,
        ),
        _ => CyberdeckSpinner(size: _sign, color: ink),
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

// The channel's height, the room round the sled, a segment's height in the row, a
// sign's side, and the least width of a button that is held.
const double _channel = 56;
const double _edge = 5;
const double _bead = 5;
const double _sign = 18;
const double _least = 160;

Color _litOf(CyberdeckColors c) =>
    c.brightness == Brightness.dark ? c.fill : c.fillEdge;

// What is written on [lit].
Color _onLit(CyberdeckColors c, Color lit, bool danger) => danger
    ? c.onDanger
    : lit == c.fill
    ? c.onFill
    : lit.computeLuminance() > .3
    ? const Color(0xFF000000)
    : const Color(0xFFFFFFFF);

// [words] as a button letters them, and their style.
(String, TextStyle) _lettering(
  BuildContext context,
  CyberdeckThemeData theme,
  String words,
  RawStyleOf layered,
) => (
  cyberdeckLettered(theme, words, Localizations.maybeLocaleOf(context)),
  cyberdeckLabelStyle(context, theme.textTheme.label).merge(layered.textStyle),
);

// How high the channel is for its words at the reader's text size: on two lines
// where the text is large.
double _wordsHeight(BuildContext context, CyberdeckThemeData theme) {
  final style = theme.textTheme.label;
  final scaler = MediaQuery.textScalerOf(context);
  final size = scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.2);
  return size * (scaler.scale(10) > 13 ? 2 : 1) + 2 * CyberdeckSpacing.medium;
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

// The words in the middle of a channel or a button, on as many lines as large
// text takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.sign});

  final String text;
  final TextStyle style;
  final Widget? sign;

  @override
  Widget build(BuildContext context) {
    final words = RawCapCenter(
      capHeightFactor: CyberdeckTheme.of(context).textTheme.typeface.capHeight,
      child: CyberdeckWholeWords(
        child: Text(text, textAlign: TextAlign.center, style: style),
      ),
    );
    final sign = this.sign;
    if (sign == null) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CyberdeckSpacing.small,
      children: [
        SizedBox.square(dimension: _sign, child: sign),
        Flexible(child: words),
      ],
    );
  }
}

// A row of segments, lit up to [share]. With [loads] it runs along a block's foot
// at rest, and each segment that lights stands the block's whole height.
class _Magazine extends CustomPainter {
  const _Magazine({
    required this.lit,
    required this.off,
    required this.share,
    required this.direction,
    this.wash,
    this.loads = false,
  });

  final Color lit;
  final Color off;
  // What stands over a loaded segment's foot, behind the words.
  final Color? wash;
  final double share;
  final bool loads;
  final TextDirection direction;

  static const double _wide = 6;
  static const double _step = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = loads ? _step + _edge : 0.0;
    final room = size.width - 2 * inset;
    final count = ((room + _step - _wide) / _step).floor();
    if (count <= 0) return;
    // In the middle of its room, whole segments only.
    final from = inset + (room - (count * _step - _step + _wide)) / 2;
    final on = share <= 0 ? 0 : math.max(1, (count * share).round());
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final x = from + i * _step;
      final left = direction == TextDirection.rtl ? size.width - x - _wide : x;
      final whole = loads && i < on;
      if (whole && wash != null) {
        canvas.drawRect(
          Rect.fromLTWH(left, _edge, _wide, size.height - 2 * _edge),
          paint..color = wash!,
        );
      }
      final foot = whole ? _bead : 3.0;
      canvas.drawRect(
        loads
            ? Rect.fromLTWH(left, size.height - _edge - foot, _wide, foot)
            : Rect.fromLTWH(left, 0, _wide, size.height),
        paint..color = i < on ? lit : off,
      );
    }
  }

  @override
  bool shouldRepaint(_Magazine old) =>
      old.lit != lit ||
      old.off != off ||
      old.wash != wash ||
      old.share != share ||
      old.loads != loads ||
      old.direction != direction;
}
