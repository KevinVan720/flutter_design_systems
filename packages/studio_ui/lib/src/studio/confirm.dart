/// Confirmations nobody gives by accident: a fader slid to the end of its slot,
/// and a key held until all its lamps are on.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'feedback.dart';
import 'glyphs.dart';
import 'parts/control_light.dart';
import 'parts/whole_words.dart';
import 'pointer_light.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm: a fader slid to the end of its slot, for a step that should
/// never happen by accident, like paying. Its cap goes with the finger or the
/// mouse and the slot lights up behind it. At the end it confirms; let go
/// before, it goes back.
///
/// [onConfirm] may return a Future: the cap shows the work and
/// then a check, or goes back when it fails. Done stays
/// done; to start again, give it a new key.
///
/// Without sliding: press the cap, then its place at the end. With the
/// keyboard, the arrow keys and End move the cap and Enter confirms at the
/// end. In a right-to-left page it runs to the left.
///
/// ```dart
/// StudioSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class StudioSlideToConfirm extends StatelessWidget {
  /// A fader that says [label] and calls [onConfirm] at its end.
  const StudioSlideToConfirm({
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

  /// The words in the slot: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "Working".
  final String? workingLabel;

  /// The words once it is done; null: "Done".
  final String? doneLabel;

  /// A sign on the cap; null: the line across it that a fader has.
  final Widget? icon;

  /// Whether it deletes something: the light behind the cap is the danger
  /// colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.confirm].
  ///
  /// Reads only `fill` (the light behind the cap), `foreground` (the words),
  /// `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`, `depth`
  /// and `shadows`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final height = RawControlBox.grownHeight(
      context,
      _slotHeight,
      theme.textTheme.label,
    );
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: _capWidth + 2 * _inset,
      builder: (context, details) => _draw(context, details, height),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final so = RawStyleOf([style, theme.components.confirm], states);
    final direction = Directionality.of(context);
    final off = states.contains(WidgetState.disabled);
    final focused = states.contains(WidgetState.focused);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final slot = so.frameOn(
      StudioDecoration(
        fill: c.slot,
        fillLow: Color.lerp(c.slot, c.shadow, 0.3)!,
        depth: StudioDepth.sunk,
        radius: theme.radiusBank,
        recessGlow: c.danger.withValues(alpha: failed ? 0.85 : 0),
        focus: focused ? c.focusRing : c.focusRing.withValues(alpha: 0),
      ),
    );
    final (light, onLight) = _lightOf(c, so, danger: isDestructiveAction);
    final words = theme.textTheme.label.merge(so.textStyle);
    const extent = _capWidth + 2 * _inset;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: AnimatedStudioSurface(
            decoration: slot,
            motion: theme.motion.lamp,
            child: LayoutBuilder(
              builder: (context, box) {
                final at = (box.maxWidth - extent) * details.progress;
                // In the middle, clear of the cap at both ends; words longer
                // than that take the room up to the end the cap isn't at.
                const clear = extent + StudioSpacing.tight;
                final armed = details.isArmed;
                final atEnd = settled || armed && details.progress > 0.5;
                // Armed, the cap has stepped forward.
                final start = clear + (armed && !atEnd ? at : 0);
                final long =
                    _widthOf(context, details.label, words) +
                        (failed ? 6 + StudioSpacing.small : 0) >
                    box.maxWidth - 2 * start;
                final before = !long
                    ? clear
                    : atEnd
                    ? StudioSpacing.regular
                    : start;
                final after = long && !atEnd && !armed
                    ? StudioSpacing.regular
                    : clear;
                Widget line(TextStyle style) => Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: before,
                    end: after,
                    top: StudioSpacing.small,
                    bottom: StudioSpacing.small,
                  ),
                  child: ExcludeSemantics(
                    child: _Words(details.label, style: style, failed: failed),
                  ),
                );
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    line(
                      words.copyWith(
                        color: off
                            ? Color.lerp(c.onLitKeyOff, c.slot, 0.35)
                            : failed
                            ? c.onLitKeyDanger
                            : so.foregroundColor ?? _onSlot(c),
                      ),
                    ),
                    if (details.progress > 0) ...[
                      PositionedDirectional(
                        start: _lip,
                        top: _lip,
                        bottom: _lip,
                        width: math.max(0, at + extent - 2 * _lip),
                        // It comes on as the cap leaves its place.
                        child: Opacity(
                          opacity: (at / extent * 4).clamp(0.0, 1.0),
                          child: _Light(
                            light,
                            radius: math.max(0, slot.radius - _lip),
                          ),
                        ),
                      ),
                      // The same words, dark on the light, where it has come.
                      Positioned.fill(
                        child: ClipRect(
                          clipper: _Upto(at + extent / 2, direction),
                          child: Center(
                            child: line(words.copyWith(color: onLight)),
                          ),
                        ),
                      ),
                    ],
                    if (armed)
                      PositionedDirectional(
                        end: _inset,
                        width: _capWidth,
                        top: _inset,
                        bottom: _inset,
                        child: _Seat(light: light, radius: theme.radiusKey),
                      ),
                    PositionedDirectional(
                      start: _inset + at,
                      width: _capWidth,
                      top: _inset,
                      bottom: _inset,
                      child: _cap(context, details, off: off),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: StudioMetrics.lip),
        // The scale the cap runs along, engraved in the metal.
        SizedBox(
          height: _scaleHeight,
          child: CustomPaint(painter: _Scale(c.groove, c.edgeLight)),
        ),
      ],
    );
  }

  Widget _cap(
    BuildContext context,
    RawConfirmDetails details, {
    required bool off,
  }) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final states = settled ? const <WidgetState>{} : details.states;
    final held =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.dragged);
    // The line across the cap warms under a pointer, as a fader's does.
    final line = Color.lerp(
      const StudioColors.light().legend,
      c.lightInDark,
      states.contains(WidgetState.focused)
          ? 0.85
          : states.contains(WidgetState.hovered) || held
          ? 0.5
          : 0,
    )!;
    return AnimatedStudioSurface(
      decoration: StudioDecoration(
        fill: off ? Color.lerp(c.cap, c.panelLow, 0.4)! : c.cap,
        fillLow: off ? Color.lerp(c.capLow, c.panelLow, 0.4)! : c.capLow,
        depth: StudioDepth.raised,
        radius: theme.radiusKey,
        travel: held ? 0.5 : 0,
        focus: studioEdgeLight(c, states),
        brushed: true,
      ),
      child: switch (details.state) {
        RawWorkState.working => const Center(child: _Busy()),
        RawWorkState.done => Center(
          child: _sign(
            const StudioGlyph(RawGlyph.check),
            color: const StudioColors.light().legend,
          ),
        ),
        _ => CustomPaint(
          painter: _Grip(
            line: icon == null ? (off ? c.disabled : line) : null,
            dark: c.shadow.withValues(alpha: off ? 0.12 : 0.24),
            light: const Color(0x66FFFFFF),
          ),
          child: icon == null
              ? null
              : Center(child: _sign(icon!, color: off ? c.disabled : line)),
        ),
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm: a key that sinks as it is held, for a step that should never
/// happen by accident, like deleting. The lamps along its foot come on one after
/// the other; with the last, it confirms. Let go before, they go out again and it
/// says to keep holding.
///
/// [onConfirm] may return a Future: the key shows the work, then a check, or
/// says that it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// StudioHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class StudioHoldToConfirm extends StatelessWidget {
  /// A key that says [label] and calls [onConfirm] once its lamps are on.
  const StudioHoldToConfirm({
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

  /// Whether it deletes something: its words and its lamps are in the danger
  /// colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.confirm].
  ///
  /// Reads only `fill` (the lamps' light), `foreground` (its icon and words),
  /// `edge`, `side`, `shape`, `borderRadius`, `corners`, `textStyle`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final StudioStyle? style;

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
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final so = RawStyleOf([style, theme.components.confirm], states);
    final state = details.state;
    final off = states.contains(WidgetState.disabled);
    final danger = isDestructiveAction || state == RawWorkState.failed;
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final (light, _) = _lightOf(c, so, danger: danger);
    final ink = off
        ? studioUnpoweredInk(
            c,
            seated: StudioGroundScope.of(context) == StudioGround.plate,
          )
        : so.foregroundColor ?? (danger ? c.keyDangerLegend : c.onKey);
    final key = so.frameOn(
      c.keyDecoration.copyWith(
        radius: theme.radiusKey,
        travel: states.contains(WidgetState.pressed) || share > 0 ? 1 : 0,
        focus: studioEdgeLight(c, states),
        foreground: ink,
        fill: off ? Color.lerp(c.key, c.panelLow, 0.5) : null,
        presence: off ? studioUnpowered : 1,
      ),
    );
    final words = theme.textTheme.label
        .merge(so.textStyle)
        .copyWith(color: ink, shadows: theme.legend.shadows(c, ink));

    final sign = switch (state) {
      RawWorkState.waiting => icon == null ? null : _sign(icon!, color: ink),
      RawWorkState.done => _sign(
        const StudioGlyph(RawGlyph.check),
        color: danger ? ink : c.litLegend,
      ),
      RawWorkState.failed => StudioLamp(on: true, color: c.danger, size: 6),
      _ => const _Busy(),
    };
    Widget line(Widget? sign, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: StudioSpacing.small,
      children: [
        ?sign,
        Flexible(child: _Words(text, style: words)),
      ],
    );

    return RawTapTargetPadding(
      minSize: studioMinTapTargetSize(context, so.tapTargetSize),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: _holdWidth,
          minHeight: RawControlBox.grownHeight(
            context,
            theme.controlHeight,
            theme.textTheme.label,
          ),
        ),
        child: AnimatedStudioSurface(
          seated: true,
          decoration: key,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: StudioSpacing.regular + 2,
                  vertical: StudioSpacing.small,
                ),
                child: ExcludeSemantics(
                  // As wide as the words at rest, so that a word of help in
                  // their place moves nothing beside the key.
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Visibility.maintain(
                        visible: false,
                        child: line(
                          icon == null
                              ? null
                              : SizedBox(width: _signSize(context)),
                          label,
                        ),
                      ),
                      line(sign, details.label),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                start: StudioSpacing.small,
                end: StudioSpacing.small,
                bottom: StudioSpacing.tight,
                height: 3,
                child: CustomPaint(
                  painter: _Lamps(
                    share: share,
                    light: light,
                    off: c.slot.withValues(alpha: off ? 0.15 : 0.3),
                    rtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
              ),
            ],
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

// The slot's height, the cap's width, the room round the cap and round the
// light in the slot, the scale's height, and the least width of a key that is
// held.
const double _slotHeight = 48;
const double _capWidth = 44;
const double _inset = StudioMetrics.recessInset;
const double _lip = StudioMetrics.lip;
const double _scaleHeight = 7;
const double _holdWidth = 160;

// A sign beside the words or on the cap, at the reader's text size.
double _signSize(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(StudioIconSizes.medium);

Widget _sign(Widget icon, {Color? color}) => IconTheme.merge(
  data: IconThemeData(
    size: StudioIconSizes.medium,
    color: color,
    applyTextScaling: true,
  ),
  child: icon,
);

// The words in the slot, which is dark in light mode too.
Color _onSlot(StudioColors c) => RawPalette.readableTone(
  Color.lerp(c.onLitKeyOff, const Color(0xFFFFFFFF), 0.7)!,
  on: [c.slot],
  ratio: 4.5,
);

// The light behind the cap and in the lamps, and the words on it.
(Color, Color) _lightOf(StudioColors c, RawStyleOf so, {required bool danger}) {
  final onLight = danger ? c.onDanger : c.onIndicator;
  final given = so.backgroundColor;
  if (given == null) return (danger ? c.danger : c.lightInDark, onLight);
  return (given, RawPalette.readableTone(onLight, on: [given], ratio: 4.5));
}

// Work under way, in the place of a sign.
class _Busy extends StatelessWidget {
  const _Busy();

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: StudioSpinner(size: _signSize(context)));
}

// The words in the middle of a slot or a key, on as many lines as large text
// takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.failed = false});

  final String text;
  final TextStyle style;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final words = StudioWholeWords(
      child: RawCapCenter(
        capHeightFactor: theme.capHeightFactor,
        child: Text(text, textAlign: TextAlign.center, style: style),
      ),
    );
    if (!failed) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: StudioSpacing.small,
      children: [
        StudioLamp(on: true, color: theme.colors.danger, size: 6),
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

// The slot lit from behind its glass, up to the cap.
class _Light extends StatelessWidget {
  const _Light(this.color, {required this.radius});

  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color,
          Color.lerp(color, const Color(0xFFFFFFFF), 0.22)!,
          color,
        ],
      ),
      boxShadow: [
        BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 6),
      ],
    ),
  );
}

// The place at the end that confirms, once the cap was pressed: the cap's
// outline in light.
class _Seat extends StatelessWidget {
  const _Seat({required this.light, required this.radius});

  final Color light;
  final double radius;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 160),
    builder: (context, shown, child) => Opacity(opacity: shown, child: child),
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: light.withValues(alpha: 0.16),
        border: Border.all(color: light, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: light.withValues(alpha: 0.5),
            blurRadius: 8,
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: Center(
        child: _sign(const StudioGlyph(RawGlyph.check), color: light),
      ),
    ),
  );
}

// A fader's cap: the line across its middle, and the grooves a finger finds
// beside it.
class _Grip extends CustomPainter {
  const _Grip({required this.line, required this.dark, required this.light});

  final Color? line;
  final Color dark, light;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final top = size.height * 0.2, foot = size.height * 0.8;
    for (final off in const [-15.0, -11.0, 10.0, 14.0]) {
      canvas
        ..drawRect(
          Rect.fromLTRB(x + off, top, x + off + 1, foot),
          Paint()..color = dark,
        )
        ..drawRect(
          Rect.fromLTRB(x + off + 1, top, x + off + 2, foot),
          Paint()..color = light,
        );
    }
    if (line case final line?) {
      canvas.drawRect(
        Rect.fromLTRB(
          x - 1,
          StudioSpacing.tight,
          x + 1,
          size.height - StudioSpacing.tight,
        ),
        Paint()..color = line,
      );
    }
  }

  @override
  bool shouldRepaint(_Grip old) =>
      old.line != line || old.dark != dark || old.light != light;
}

// The scale under the slot, from the middle of the cap at its start to the
// middle of the cap at its end.
class _Scale extends CustomPainter {
  const _Scale(this.dark, this.light);

  final Color dark, light;

  static const int _steps = 20;

  @override
  void paint(Canvas canvas, Size size) {
    const from = _inset + _capWidth / 2;
    final run = size.width - 2 * from;
    if (run <= 0) return;
    for (var i = 0; i <= _steps; i++) {
      final x = (from + run * i / _steps).roundToDouble();
      final length = i % 10 == 0 ? size.height : size.height * 0.55;
      canvas
        ..drawRect(Rect.fromLTWH(x, 0, 1, length), Paint()..color = dark)
        ..drawRect(Rect.fromLTWH(x + 1, 0, 1, length), Paint()..color = light);
    }
  }

  @override
  bool shouldRepaint(_Scale old) => old.dark != dark || old.light != light;
}

// The lamps along a key's foot, on from the start up to [share].
class _Lamps extends CustomPainter {
  const _Lamps({
    required this.share,
    required this.light,
    required this.off,
    required this.rtl,
  });

  final double share;
  final Color light, off;
  final bool rtl;

  static const double _least = 8;
  static const double _gap = 3;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final count = math.max(1, ((size.width + _gap) / (_least + _gap)).floor());
    final width = (size.width - _gap * (count - 1)) / count;
    final on = (share * count).floor();
    for (var i = 0; i < count; i++) {
      final lamp = RRect.fromRectAndRadius(
        Rect.fromLTWH(i * (width + _gap), 0, width, size.height),
        const Radius.circular(1.5),
      );
      if (i < on) {
        canvas.drawRRect(
          lamp,
          Paint()
            ..color = light.withValues(alpha: 0.6)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
        );
      }
      canvas.drawRRect(lamp, Paint()..color = i < on ? light : off);
    }
  }

  @override
  bool shouldRepaint(_Lamps old) =>
      old.share != share ||
      old.light != light ||
      old.off != off ||
      old.rtl != rtl;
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
