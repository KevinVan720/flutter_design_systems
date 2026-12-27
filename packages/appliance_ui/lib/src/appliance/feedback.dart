/// Appliance's feedback: [ApplianceProgressBar] (a slot lit as far as the
/// work has gone), [ApplianceProgressRing] (a dial's ring lit round),
/// [ApplianceSkeleton] (unlit plates where words will be),
/// [ApplianceStatusView] (a whole page's outcome, under its lamp) and
/// [ApplianceMeter] (a needle over a printed scale).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

import 'finish.dart';
import 'material.dart';
import 'shared/corners.dart';
import 'shared/slot.dart';
import 'shared/spring_value.dart';
import 'shared/window.dart';
import 'theme.dart';

/// Whether the platform asks for less motion.
bool _still(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// A progress bar: a dark slot cut in the panel, lit in the signal colour
/// as far as the work has gone. With no [value] a highlighted run sweeps along it
/// (it stands still, half lit, under Reduce Motion).
///
/// ```dart
/// ApplianceProgressBar(value: 0.4, semanticLabel: 'Uploading')
/// ```
class ApplianceProgressBar extends StatefulWidget {
  /// A bar at [value] (0 to 1), or sweeping when null.
  const ApplianceProgressBar({
    super.key,
    this.value,
    this.semanticLabel,
    this.height = 6,
    this.style,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// How far, 0 to 1; null while unknown.
  final double? value;

  /// What is under way, for a screen reader.
  final String? semanticLabel;

  /// The slot's height.
  final double height;

  /// Its style: `fill` (the slot) and `foreground` (its light), over
  /// [ApplianceThemeData.progressStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceProgressBar> createState() => _ApplianceProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, defaultValue: null));
  }
}

class _ApplianceProgressBarState extends State<ApplianceProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(ApplianceProgressBar old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    final sweeping = widget.value == null && !_still(context);
    if (sweeping && !_sweep.isAnimating) {
      _sweep.repeat();
    } else if (!sweeping && _sweep.isAnimating) {
      _sweep.stop();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.progressStyle], const {});
    final value = widget.value;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // A style's sizes hold the slot: its height, and a width of its own.
    final box = layered.sizeOf(Size(double.infinity, widget.height));
    return Semantics(
      label: widget.semanticLabel,
      value: value == null
          ? null
          : RawWidgetsLocalizations.of(context).formatPercent(value),
      child: LimitedBox(
        maxWidth: box.width.isFinite ? box.width : 160,
        child: SizedBox(
          width: box.width,
          height: box.height,
          child: AnimatedBuilder(
            animation: _sweep,
            builder: (context, _) => CustomPaint(
              painter: _SlotBarPainter(
                slot: layered.backgroundColor ?? c.slot,
                light: layered.foregroundColor ?? c.signal,
                shade: c.highlight,
                from: value == null
                    ? (_still(context) ? 0 : _sweep.value * 1.4 - 0.4)
                    : 0,
                to: value ?? (_still(context) ? 0.5 : _sweep.value * 1.4),
                rtl: rtl,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SlotBarPainter extends CustomPainter {
  _SlotBarPainter({
    required this.slot,
    required this.light,
    required this.shade,
    required this.from,
    required this.to,
    required this.rtl,
  });

  final Color slot;
  final Color light;
  final Color shade;
  final double from;
  final double to;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    final whole = RRect.fromRectAndRadius(Offset.zero & size, r);
    canvas
      ..drawRRect(whole, Paint()..color = slot)
      // The slot's lower lip catches the light.
      ..drawLine(
        Offset(r.x, size.height - 0.5),
        Offset(size.width - r.x, size.height - 0.5),
        Paint()
          ..color = shade.withValues(alpha: 0.5)
          ..strokeWidth = 1,
      );
    final inset = math.min(1.0, size.shortestSide / 2);
    final inside = (Offset.zero & size).deflate(inset);
    final a = from.clamp(0.0, 1.0) * inside.width;
    final b = to.clamp(0.0, 1.0) * inside.width;
    if (b - a <= 0) return;
    final lit = rtl
        ? Rect.fromLTRB(
            inside.right - b,
            inside.top,
            inside.right - a,
            inside.bottom,
          )
        : Rect.fromLTRB(
            inside.left + a,
            inside.top,
            inside.left + b,
            inside.bottom,
          );
    canvas
      ..save()
      ..clipRRect(whole)
      ..drawRRect(
        RRect.fromRectAndRadius(lit, Radius.circular(inside.height / 2)),
        Paint()..color = light,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SlotBarPainter old) =>
      old.from != from ||
      old.to != to ||
      old.slot != slot ||
      old.light != light ||
      old.rtl != rtl;
}

/// A progress ring: a dial's dark ring, lit round in the signal colour as
/// far as the work has gone; with no [value] a highlighted arc turns in it (still,
/// a quarter lit, under Reduce Motion).
///
/// ```dart
/// ApplianceProgressRing(value: 0.7, semanticLabel: 'Saving')
/// ```
class ApplianceProgressRing extends StatefulWidget {
  /// A ring at [value] (0 to 1), or turning when null.
  const ApplianceProgressRing({
    super.key,
    this.value,
    this.semanticLabel,
    this.size = 32,
    this.stroke = 4,
    this.style,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// How far, 0 to 1; null while unknown.
  final double? value;

  /// What is under way, for a screen reader.
  final String? semanticLabel;

  /// Its diameter.
  final double size;

  /// The ring's width.
  final double stroke;

  /// Its style: `fill` (the dark ring) and `foreground` (its lit arc), over
  /// [ApplianceThemeData.progressStyle].
  ///
  /// Reads only `fill`, `foreground`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceProgressRing> createState() => _ApplianceProgressRingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, defaultValue: null));
  }
}

class _ApplianceProgressRingState extends State<ApplianceProgressRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(ApplianceProgressRing old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    final turning = widget.value == null && !_still(context);
    if (turning && !_turn.isAnimating) {
      _turn.repeat();
    } else if (!turning && _turn.isAnimating) {
      _turn.stop();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.progressStyle], const {});
    final value = widget.value;
    return Semantics(
      label: widget.semanticLabel,
      value: value == null
          ? null
          : RawWidgetsLocalizations.of(context).formatPercent(value),
      child: SizedBox.square(
        dimension: layered.squareOf(widget.size),
        child: AnimatedBuilder(
          animation: _turn,
          builder: (context, _) => CustomPaint(
            painter: _RingPainter(
              slot: layered.backgroundColor ?? c.slot,
              light: layered.foregroundColor ?? c.signal,
              stroke: widget.stroke,
              start: value == null ? _turn.value * 2 * math.pi : 0,
              sweep: value == null ? math.pi / 2 : value * 2 * math.pi,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.slot,
    required this.light,
    required this.stroke,
    required this.start,
    required this.sweep,
  });

  final Color slot;
  final Color light;
  final double stroke;
  final double start;
  final double sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = slot
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (sweep <= 0) return;
    canvas.drawArc(
      rect.deflate(0.75),
      start - math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = light
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke - 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.slot != slot ||
      old.light != light;
}

/// A skeleton: unlit plates pressed into the panel where words and
/// pictures will stand, breathing slowly while they load (still under
/// Reduce Motion). Give it the shape the content will take.
///
/// ```dart
/// const ApplianceSkeleton(width: 160, height: 14)
/// ```
class ApplianceSkeleton extends StatefulWidget {
  /// A plate [width] by [height] (null: as wide as it is let).
  const ApplianceSkeleton({
    super.key,
    this.width,
    required this.height,
    this.circle = false,
    this.style,
  });

  /// Its width; null fills the width it is given (160 in a [Row], which gives
  /// none).
  final double? width;

  /// Its height.
  final double height;

  /// Whether it is round (an avatar's place).
  final bool circle;

  /// Its style: `fill` (the unlit plate), over
  /// [ApplianceThemeData.progressStyle].
  ///
  /// `depth` doesn't apply: a skeleton is pressed flat into the panel.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners` and
  /// `shadows`.
  final ApplianceStyle? style;

  @override
  State<ApplianceSkeleton> createState() => _ApplianceSkeletonState();
}

class _ApplianceSkeletonState extends State<ApplianceSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still(context)) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([widget.style, theme.progressStyle], const {});
    final plate = look.backgroundColor ?? c.trough;
    // A style's corners, or the plate's own: a small key's tightest, or a
    // disc.
    final outer = applianceOuterCorners(
      theme,
      look,
      widget.circle
          ? widget.height / 2
          : math.min(ApplianceSpacing.tight, widget.height / 2),
      Directionality.of(context),
    );
    final side = look.side;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _breath,
        builder: (context, _) => LimitedBox(
          maxWidth: widget.width ?? 160,
          child: Container(
            width: widget.width ?? double.infinity,
            height: widget.height,
            decoration: BoxDecoration(
              color: Color.lerp(
                plate,
                c.well,
                Curves.easeInOut.transform(_breath.value) * 0.45,
              ),
              shape: widget.circle && outer == null
                  ? BoxShape.circle
                  : BoxShape.rectangle,
              borderRadius:
                  outer ??
                  (widget.circle
                      ? null
                      : BorderRadius.circular(
                          math.min(ApplianceSpacing.tight, widget.height / 2),
                        )),
              border: side == null
                  ? Border(
                      top: BorderSide(
                        color: c.seamShade.withValues(alpha: 0.5),
                      ),
                    )
                  : Border.fromBorderSide(side),
              boxShadow: look.shadows,
            ),
          ),
        ),
      ),
    );
  }
}

/// What an [ApplianceStatusView] reports.
enum ApplianceStatus {
  /// It worked: the lamp in green.
  success,

  /// It failed: the lamp in red.
  error,

  /// Something to know: the lamp lit in the signal colour.
  info,

  /// Still working: the ring turning.
  working,
}

/// A status view: a whole page's outcome. A large lamp (or a turning ring
/// while it works) in a sunk bezel, a heading, what happened, and the keys
/// that go on from it.
///
/// ```dart
/// ApplianceStatusView(status: ApplianceStatus.error, title: const Text('Payment failed'), message: const Text('Your card was declined. Nothing was taken.'))
/// ```
class ApplianceStatusView extends StatelessWidget {
  /// A [status] report.
  const ApplianceStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.actions = const [],
    this.style,
  });

  /// What it reports.
  final ApplianceStatus status;

  /// The heading: a [Text] in Appliance's heading surface, or any widget as
  /// given.
  final Widget title;

  /// What happened.
  final Widget? message;

  /// Keys that go on from it, the main one first.
  final List<Widget> actions;

  /// Its style: `fill` (the sunk bezel) and `foreground` (the lamp), over
  /// [ApplianceThemeData.displayStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layered = RawStyleOf([style, theme.displayStyle], const {});
    final lamp =
        layered.foregroundColor ??
        switch (status) {
          ApplianceStatus.success => c.ready,
          ApplianceStatus.error => c.danger,
          ApplianceStatus.info => c.signal,
          ApplianceStatus.working => c.signal,
        };
    // The bezel: round, 64 across, unless a style sizes or shapes it.
    final side = layered.squareOf(64);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: side,
            child: ApplianceSurface(
              decoration: layered.on(
                ApplianceSurfaceDecoration.well(
                  c,
                  fill: layered.backgroundColor ?? c.trough,
                  radius: theme.radiusWell,
                ).copyWith(radius: BorderRadius.circular(side / 2)),
              ),
              child: Center(
                child: status == ApplianceStatus.working
                    ? ApplianceProgressRing(size: 36 * side / 64)
                    // A pill or a bar keeps within the well.
                    : ApplianceLamp(
                        lit: true,
                        size: applianceLampFit(
                          theme.lamp.form,
                          22 * side / 64,
                          side - 2 * ApplianceSpacing.small,
                        ),
                        color: lamp,
                      ),
              ),
            ),
          ),
          const SizedBox(height: ApplianceSpacing.regular),
          Semantics(
            header: true,
            child: applianceSlot(
              title,
              layered.text(t.heading.copyWith(color: c.text)),
              (words, style) =>
                  Text(words, textAlign: TextAlign.center, style: style),
            ),
          ),
          if (message case final message?) ...[
            const SizedBox(height: ApplianceSpacing.small),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ApplianceMetrics.readingWidth,
              ),
              child: applianceSlot(
                message,
                t.body.copyWith(color: c.textMuted),
                (words, style) =>
                    Text(words, textAlign: TextAlign.center, style: style),
              ),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: ApplianceSpacing.large),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: ApplianceSpacing.small,
              runSpacing: ApplianceSpacing.small,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ApplianceStatus>('status', status))
      ..add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// A meter: a needle over a printed scale in a small window, as a gauge on
/// a panel reads. The scale's last stretch from [high] is printed red;
/// the needle swings to a new reading on the lamp's spring.
///
/// ```dart
/// ApplianceMeter(value: 0.62, label: const Text('Storage'), valueText: '6.2 of 10 GB')
/// ```
class ApplianceMeter extends StatelessWidget {
  /// A meter reading [value] (0 to 1).
  const ApplianceMeter({
    super.key,
    required this.value,
    required this.label,
    this.valueText,
    this.high = 0.85,
    this.width = 160,
    this.direction = Axis.vertical,
    this.style,
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null,
       assert(value >= 0 && value <= 1),
       assert(high > 0 && high <= 1);

  /// A meter of several [parts]: a display with a bar for each, as long as its
  /// share, and under it each one's name and amount. The bars stand in the
  /// display's two inks: whole, then in strokes, then in rows.
  ///
  /// The pointer, a tap or the arrow keys pick a part: an arrow in the display points
  /// at it, and the others are dimmed.
  ///
  /// ```dart
  /// ApplianceMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256)
  /// ```
  const ApplianceMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueText,
    this.style,
  }) : value = 0,
       high = .85,
       width = double.infinity,
       direction = Axis.vertical;

  /// The parts, in order ([ApplianceMeter.parts]); null: it measures one thing.
  final List<RawMeterPart>? parts;

  /// The whole the [parts] are of; null, or less than they are together: their
  /// sum.
  final double? total;

  /// What is left of [total], in words ("Free"), which makes it a part to pick
  /// as the others; null: only the empty display.
  final String? freeLabel;

  /// A part's value in words ("84.2 GB"); null: the reader's number alone.
  final String Function(double value)? formatValue;

  /// Whether each part's name and value stand under the display.
  final bool legend;

  /// Hears the part picked, by its place in [parts], or [parts]' length for what
  /// is free; null: none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The reading, 0 to 1.
  final double value;

  /// What it measures: a [Text] printed as a legend, or any widget as given.
  final Widget label;

  /// The reading in words ("6.2 of 10 GB"); the percentage otherwise.
  final String? valueText;

  /// Where the red stretch begins, 0 to 1.
  final double high;

  /// The window's width.
  final double width;

  /// How the window and its words stand: [Axis.vertical], the legend and
  /// the figure centred under the window, as a gauge on a panel is printed;
  /// [Axis.horizontal], the two beside the window at its reading end, from
  /// its start. A meter in a form's column takes horizontal, where words
  /// centred under the window float in the column's middle.
  final Axis direction;

  /// Its style: `fill` (the window) and `foreground` (the needle), over
  /// [ApplianceThemeData.displayStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _gauge(context) : _several(context, parts!);

  Widget _several(BuildContext context, List<RawMeterPart> parts) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.displayStyle], const {});
    return RawPartsMeter(
      parts: parts,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: applianceTextOf(label) ?? '',
      motion: theme.motion.lamp,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: ApplianceSpacing.medium,
            runSpacing: ApplianceSpacing.tight,
            children: [
              applianceSlot(
                label,
                theme.textTheme.label.copyWith(color: c.text),
                (words, style) => Text(words, style: style),
              ),
              if (valueText case final words?)
                Text(
                  words,
                  style: layered.text(
                    theme.textTheme.figure.copyWith(color: c.textMuted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: ApplianceSpacing.small),
          RawPartsMeterBar(
            child: applianceGlass(
              theme,
              padding: const EdgeInsets.all(ApplianceSpacing.small),
              child: SizedBox(
                height: layered.minimumSize?.height ?? 44,
                child: _PartBars(details: details),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: ApplianceSpacing.small),
            _PartsLegend(details: details),
          ],
        ],
      ),
    );
  }

  Widget _gauge(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final words =
        valueText ?? RawWidgetsLocalizations.of(context).formatPercent(value);
    final layered = RawStyleOf([style, theme.displayStyle], const {});
    final named = applianceTextOf(label);
    final window = SizedBox.fromSize(
      size: layered.sizeOf(Size(width, width * 0.58)),
      child: ApplianceSurface(
        decoration: layered.borderOn(
          applianceCornersOn(
            ApplianceSurfaceDecoration.well(
              c,
              fill: layered.backgroundColor ?? c.well,
              radius: theme.radiusWell,
            ),
            layered,
          ),
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(ApplianceSpacing.small),
          child: ApplianceSpringValue(
            value: value,
            spring: applianceSpringOf(ApplianceTheme.of(context).motion.lamp),
            builder: (context, v, _) => CustomPaint(
              painter: _GaugePainter(
                value: v,
                high: high,
                print: c.text,
                muted: c.textMuted,
                danger: c.danger,
                needle: layered.foregroundColor ?? c.signal,
                hub: c.metalDark,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    final legend = applianceSlot(
      label,
      t.legend.copyWith(color: c.textMuted),
      (words, style) => Text(words, style: style),
    );
    final figure = Text(
      words,
      style: layered.text(t.figure.copyWith(color: c.text)),
    );
    return Semantics(
      label: named,
      value: words,
      child: ExcludeSemantics(
        excluding: named != null,
        child: switch (direction) {
          Axis.vertical => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              window,
              const SizedBox(height: ApplianceSpacing.small),
              legend,
              figure,
            ],
          ),
          // The words beside the window, from its start, as a field's label
          // and value read.
          Axis.horizontal => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              window,
              const SizedBox(width: ApplianceSpacing.medium),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [legend, figure],
                ),
              ),
            ],
          ),
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.value,
    required this.high,
    required this.print,
    required this.muted,
    required this.danger,
    required this.needle,
    required this.hub,
  });

  final double value;
  final double high;
  final Color print;
  final Color muted;
  final Color danger;
  final Color needle;
  final Color hub;

  static const double _from = math.pi * 1.15;
  static const double _sweep = math.pi * 0.7;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height * 0.98);
    final r = math.min(size.width / 2, size.height) * 0.92;
    final arc = Rect.fromCircle(center: centre, radius: r);
    // The scale: a fine arc, its red stretch, and ticks every tenth.
    canvas
      ..drawArc(
        arc,
        _from,
        _sweep * high,
        false,
        Paint()
          ..color = muted
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawArc(
        arc,
        _from + _sweep * high,
        _sweep * (1 - high),
        false,
        Paint()
          ..color = danger
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    for (var i = 0; i <= 10; i++) {
      final a = _from + _sweep * i / 10;
      final long = i % 5 == 0;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        centre + dir * r,
        centre + dir * (r - (long ? 9 : 5)),
        Paint()
          ..color = i / 10 >= high ? danger : print
          ..strokeWidth = long ? 1.6 : 1,
      );
    }
    // The needle, and its hub.
    final a = _from + _sweep * value.clamp(0.0, 1.0);
    final dir = Offset(math.cos(a), math.sin(a));
    canvas
      ..drawLine(
        centre,
        centre + dir * (r - 4),
        Paint()
          ..color = needle
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(centre, 5, Paint()..color = hub);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value ||
      old.high != high ||
      old.print != print ||
      old.needle != needle;
}

// How a part's bar is cut: whole, in strokes, in two rows.
enum _Cut { whole, strokes, rows }

// The display has two inks. Each comes whole, then in strokes, then in rows, and
// after that a step softer, so that no two parts of twelve look alike.
_Cut _cutOf(int index) => _Cut.values[(index ~/ 2) % _Cut.values.length];

Color _inkOf(ApplianceColors c, int index, RawMeterPartDetails part) =>
    part.color ?? applianceTraces(c)[index % 2 + (index ~/ 6) % 2 * 2];

// A meter's parts as bars in the display, an arrow over the one picked and a scale
// under them.
class _PartBars extends StatelessWidget {
  const _PartBars({required this.details});

  final RawPartsMeterDetails details;

  static const double _arrow = 8;
  static const double _scale = 8;

  @override
  Widget build(BuildContext context) {
    final c = ApplianceTheme.of(context).colors;
    final active = details.active;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth;
        final bars = <Widget>[];
        var from = 0.0;
        double? middle;
        for (final (i, part) in details.parts.indexed) {
          if (part.share <= 0) continue;
          // The gap after a bar is taken from it; the smallest stays a bar.
          final to = math.min(
            math.max(from + 4, (part.start + part.share) * wide - 2),
            wide,
          );
          if (to <= from) break;
          if (active == i) middle = (from + to) / 2;
          bars.add(
            PositionedDirectional(
              start: from,
              width: to - from,
              top: _arrow + 2,
              bottom: _scale + 2,
              child: AnimatedOpacity(
                opacity: active == null || active == i ? 1 : .4,
                duration: const Duration(milliseconds: 120),
                child: CustomPaint(
                  painter: _BarPainter(_inkOf(c, i, part), _cutOf(i)),
                ),
              ),
            ),
          );
          from = to + 2;
        }
        if (active == details.parts.length) middle = (from + wide) / 2;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (from < wide)
              PositionedDirectional(
                start: from,
                end: 0,
                top: _arrow + 2,
                bottom: _scale + 2,
                child: ColoredBox(color: applianceDisplaySlot(c)),
              ),
            ...bars,
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              height: _scale - 2,
              child: CustomPaint(
                painter: _ScalePainter(applianceDisplayFaint(c, .5)),
              ),
            ),
            if (middle case final middle?)
              PositionedDirectional(
                start: middle - _arrow,
                width: 2 * _arrow,
                top: 0,
                height: _arrow,
                child: CustomPaint(painter: _ArrowPainter(c.onDisplay)),
              ),
          ],
        );
      },
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.color, this.cut);

  final Color color;
  final _Cut cut;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    switch (cut) {
      case _Cut.whole:
        canvas.drawRect(Offset.zero & size, paint);
      case _Cut.strokes:
        for (var x = 0.0; x < size.width; x += 4) {
          canvas.drawRect(
            Rect.fromLTWH(x, 0, math.min(2, size.width - x), size.height),
            paint,
          );
        }
      case _Cut.rows:
        final tall = (size.height - 3) / 2;
        canvas
          ..drawRect(Rect.fromLTWH(0, 0, size.width, tall), paint)
          ..drawRect(
            Rect.fromLTWH(0, size.height - tall, size.width, tall),
            paint,
          );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.color != color || old.cut != cut;
}

// Ticks every tenth, longer at the ends and in the middle.
class _ScalePainter extends CustomPainter {
  const _ScalePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var i = 0; i <= 10; i++) {
      final tall = i % 5 == 0 ? size.height : size.height * .5;
      canvas.drawRect(
        Rect.fromLTWH((size.width - 1) * i / 10, 0, 1, tall),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ScalePainter old) => old.color != color;
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(size.width * .2, 0)
      ..lineTo(size.width * .8, 0)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}

// A meter's parts in words: a small window with its bar, its name and its amount.
class _PartsLegend extends StatelessWidget {
  const _PartsLegend({required this.details});

  final RawPartsMeterDetails details;

  @override
  Widget build(BuildContext context) {
    final all = [...details.parts, ?details.free];
    return LayoutBuilder(
      builder: (context, box) {
        // Two to a line where a name and its amount have the room.
        final two = box.maxWidth >= MediaQuery.textScalerOf(context).scale(380);
        final width = two
            ? (box.maxWidth - ApplianceSpacing.regular) / 2
            : box.maxWidth;
        return Wrap(
          spacing: ApplianceSpacing.regular,
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(width: width, child: _row(context, i, part)),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int i, RawMeterPartDetails part) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final active = details.active == i;
    return RawPartsMeterItem(
      index: i,
      child: AnimatedApplianceSurface(
        // Backlit as a menu's row is.
        decoration: ApplianceSurfaceDecoration(
          top: c.signal.withValues(alpha: active ? .16 : 0),
          bottom: c.signal.withValues(alpha: active ? .16 : 0),
          radius: BorderRadius.circular(theme.radiusSmallKey),
          foreground: c.text,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: const EdgeInsets.all(ApplianceSpacing.small),
            child: Row(
              spacing: ApplianceSpacing.small,
              children: [
                SizedBox.square(
                  dimension: MediaQuery.textScalerOf(context).scale(18),
                  child: applianceGlass(
                    theme,
                    padding: const EdgeInsets.all(ApplianceSpacing.tight),
                    child: i == details.parts.length
                        ? ColoredBox(color: applianceDisplaySlot(c))
                        : CustomPaint(
                            painter: _BarPainter(_inkOf(c, i, part), _cutOf(i)),
                            child: const SizedBox.expand(),
                          ),
                  ),
                ),
                // The amount goes under its name where both have no room.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: ApplianceSpacing.small,
                    children: [
                      Text(
                        part.label,
                        style: theme.textTheme.secondary.copyWith(
                          color: c.text,
                        ),
                      ),
                      Text(
                        part.valueText,
                        style: theme.textTheme.figure.copyWith(
                          color: active ? c.text : c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
