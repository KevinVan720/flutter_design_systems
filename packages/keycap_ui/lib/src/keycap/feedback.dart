/// Keycap's feedback: what the app says about itself. [KeycapProgressBar]
/// and [KeycapMeter] fill a slot cut into the case; [KeycapSpinner] turns
/// in its own small groove; [KeycapSkeleton] holds a place while it loads;
/// [KeycapBanner] says something on a well of the page; [KeycapStatusView]
/// and [KeycapEmptyState] fill a screen that has nothing else to show.
/// None of it is a key: none of it is pressed.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

import 'button.dart';
import 'cap.dart';
import 'parts/backlight.dart';
import 'parts/series_caps.dart';
import 'theme.dart';

/// Repeats [builder] with a phase from 0 to 1 every [period], or holds
/// [still] when the platform asks for less motion.
class _Turning extends StatefulWidget {
  const _Turning({
    required this.period,
    required this.builder,
    this.still = 0.25,
  });

  final Duration period;
  final double still;
  final Widget Function(BuildContext context, double phase) builder;

  @override
  State<_Turning> createState() => _TurningState();
}

class _TurningState extends State<_Turning>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final calm = MediaQuery.disableAnimationsOf(context);
    if (calm) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) => widget.builder(
      context,
      MediaQuery.disableAnimationsOf(context) ? widget.still : _c.value,
    ),
  );
}

/// A slot cut into the case, [height] tall, with a bar of accent plastic
/// lying in it. Shared by the progress bar and the meter.
class _Slot extends StatelessWidget {
  const _Slot({
    required this.height,
    required this.fill,
    required this.color,
    this.start = 0,
    this.shape,
    this.side,
  });

  final double height;
  final double start;
  final double fill;
  final Color color;
  // The slot's outline and edge as the part's style gives them; the bar
  // inside runs concentric with it.
  final OutlinedBorder? shape;
  final BorderSide? side;

  @override
  Widget build(BuildContext context) {
    final c = KeycapTheme.of(context).colors;
    final r = height / 2;
    final outline = shape;
    return SizedBox(
      height: height,
      child: KeycapWell(
        radius: BorderRadius.circular(r),
        style: outline == null && side == null
            ? null
            : KeycapStyle(
                shape: outline == null ? null : WidgetStatePropertyAll(outline),
                side: side == null ? null : WidgetStatePropertyAll(side),
              ),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final from = (start.clamp(0.0, 1.0)) * w;
            final to = ((start + fill).clamp(0.0, 1.0)) * w;
            if (to - from <= 0) return const SizedBox.expand();
            return Stack(
              children: [
                PositionedDirectional(
                  start: from,
                  width: math.max(to - from, height),
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: outline == null
                        ? BoxDecoration(
                            borderRadius: BorderRadius.circular(r),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color.lerp(
                                  color,
                                  const Color(0xFFFFFFFF),
                                  0.12,
                                )!,
                                color,
                              ],
                            ),
                            border: Border(
                              bottom: BorderSide(
                                color: Color.lerp(color, c.shadow, 0.3)!,
                                width: 1,
                              ),
                            ),
                          )
                        : ShapeDecoration(
                            shape: outline.copyWith(side: BorderSide.none),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color.lerp(
                                  color,
                                  const Color(0xFFFFFFFF),
                                  0.12,
                                )!,
                                color,
                              ],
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
  }
}

/// How far a job has gone: a slot cut into the case with a bar of accent
/// plastic lying in it, filling from the start. With no [value] the bar
/// travels the slot, slowly, while the job's length is unknown (still under
/// Reduce Motion). A screen reader hears the percentage.
///
/// ```dart
/// KeycapProgressBar(value: 0.4, semanticLabel: 'Exporting')
/// ```
class KeycapProgressBar extends StatelessWidget {
  /// A progress bar at [value] (0 to 1), or travelling when null.
  const KeycapProgressBar({
    super.key,
    this.value,
    this.semanticLabel,
    this.style,
  });

  /// How far it has gone, 0 to 1; null while unknown.
  final double? value;

  /// What it is the progress of.
  final String? semanticLabel;

  /// Overrides, over [KeycapThemeData.progressStyle]: [RawStyle.backgroundColor]
  /// the bar's plastic, [RawStyle.minimumSize] the slot's height.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final h = keycapControlSize(
      layered,
      Size(0, layered.minimumSize?.height ?? 8),
    ).height;
    final color = layered.backgroundColor ?? theme.colors.accent.top;
    final shape = keycapStyledOutline(theme, layered, RawCorner.full);
    final edge = layered.side;
    final v = value;
    final words = RawWidgetsLocalizations.of(context);
    return Semantics(
      label: semanticLabel,
      value: v == null ? words.loadingLabel : words.formatPercent(v),
      child: keycapSized(
        layered,
        v == null
            ? _Turning(
                period: const Duration(milliseconds: 1600),
                still: 0.35,
                builder: (context, t) {
                  // The bar eases across the slot and back in, a third long.
                  final eased = Curves.easeInOut.transform(t);
                  return _Slot(
                    height: h,
                    start: -0.33 + eased * 1.33,
                    fill: 0.33,
                    color: color,
                    shape: shape,
                    side: edge,
                  );
                },
              )
            : TweenAnimationBuilder<double>(
                tween: Tween(end: v.clamp(0.0, 1.0)),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                builder: (context, f, _) => _Slot(
                  height: h,
                  fill: f,
                  color: color,
                  shape: shape,
                  side: edge,
                ),
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, defaultValue: null));
  }
}

/// A small turning arc in its own groove: something is on its way. Under
/// Reduce Motion it holds still. A screen reader hears "Loading" (or
/// [semanticLabel]).
///
/// ```dart
/// const KeycapSpinner()
/// ```
class KeycapSpinner extends StatelessWidget {
  /// A spinner [size] across.
  const KeycapSpinner({
    super.key,
    this.size = 20,
    this.value,
    this.semanticLabel,
    this.color,
    this.style,
  });

  /// Its diameter.
  final double size;

  /// How far a job has gone, 0 to 1, drawn as the arc's length; null while
  /// unknown (it turns).
  final double? value;

  /// What a screen reader hears.
  final String? semanticLabel;

  /// The arc's colour; the accent when null.
  final Color? color;

  /// Overrides, over [KeycapThemeData.spinnerStyle] and
  /// [KeycapThemeData.progressStyle]: [RawStyle.backgroundColor] the arc,
  /// [RawStyle.sideColor] the track, [RawStyle.side]'s width the stroke.
  ///
  /// Reads only `fill`, `edge`, `side`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.spinnerStyle,
      theme.progressStyle,
    ], const {});
    final arc = color ?? layered.backgroundColor ?? c.accent.top;
    final track = layered.sideColor ?? c.well;
    final face = keycapControlSize(layered, Size.square(size));
    final stroke = layered.side?.width ?? math.max(2.0, face.shortestSide / 8);
    final v = value;
    return Semantics(
      label: semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
      value: v == null
          ? null
          : RawWidgetsLocalizations.of(context).formatPercent(v),
      child: SizedBox.fromSize(
        size: face,
        child: v != null
            ? CustomPaint(
                painter: _Ring(
                  start: 0,
                  sweep: v.clamp(0.0, 1.0),
                  track: track,
                  arc: arc,
                  stroke: stroke,
                ),
              )
            : _Turning(
                period: const Duration(milliseconds: 1100),
                builder: (context, t) => CustomPaint(
                  painter: _Ring(
                    start: t,
                    sweep: 0.28,
                    track: track,
                    arc: arc,
                    stroke: stroke,
                  ),
                ),
              ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring({
    required this.start,
    required this.sweep,
    required this.track,
    required this.arc,
    required this.stroke,
  });

  final double start;
  final double sweep;
  final Color track;
  final Color arc;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawOval(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (sweep <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2 + start * 2 * math.pi,
      sweep * 2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = arc,
    );
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.track != track ||
      old.arc != arc ||
      old.stroke != stroke;
}

/// A known amount out of a whole (storage used, a goal's text): its
/// [label] and its figure over a slot filled that far. Past [high] the bar
/// is moulded in the danger plastic. Unlike a progress bar it is not a job
/// under way; it does not move.
///
/// ```dart
/// KeycapMeter(label: const Text('Storage'), value: 0.72, valueLabel: const Text('7.2 of 10 GB'))
/// ```
class KeycapMeter extends StatelessWidget {
  /// A meter at [value] (0 to 1).
  const KeycapMeter({
    super.key,
    required this.label,
    required this.value,
    this.valueLabel,
    this.high,
    this.semanticLabel,
    this.style,
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A meter of several [parts]: a row of keys in the chart's colours, each as wide
  /// as its share, and under it each one's name and amount.
  ///
  /// The pointer, a tap or the arrow keys pick a part: its key goes down and is lit.
  ///
  /// ```dart
  /// KeycapMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256)
  /// ```
  const KeycapMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueLabel,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       high = null;

  /// The parts, in order ([KeycapMeter.parts]); null: it measures one thing.
  final List<RawMeterPart>? parts;

  /// The whole the [parts] are of; null, or less than they are together: their
  /// sum.
  final double? total;

  /// What is left of [total], in words ("Free"), which makes it a part to pick
  /// as the others; null: only the empty well.
  final String? freeLabel;

  /// A part's value in words ("84.2 GB"); null: the reader's number alone.
  final String Function(double value)? formatValue;

  /// Whether each part's name and value stand under the row.
  final bool legend;

  /// Hears the part picked, by its place in [parts], or [parts]' length for what
  /// is free; null: none.
  final ValueChanged<int?>? onActivePartChanged;

  /// What it measures.
  final Widget label;

  /// What a screen reader calls it: [label]'s text when it is a [Text].
  final String? semanticLabel;

  /// How full, 0 to 1.
  final double value;

  /// The amount as text ("7.2 of 10 GB"); the percentage, in the reader's
  /// digits, when null.
  final Widget? valueLabel;

  /// Past this the bar turns to the danger plastic; never when null.
  final double? high;

  /// Overrides, over [KeycapThemeData.progressStyle].
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _whole(context) : _several(context, parts!);

  // The name at the start and the figure at the end; the figure goes under the name
  // when large text leaves no room beside it.
  Widget _head(
    BuildContext context,
    RawStyleOf layered,
    Widget? figure, {
    bool over = false,
  }) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: KeycapSpacing.medium,
      runSpacing: KeycapSpacing.tight,
      children: [
        keycapText(
          label,
          style: theme.textTheme.secondary
              .merge(layered.textStyle)
              .copyWith(
                color: layered.textStyle?.color ?? c.text,
                fontWeight: layered.textStyle?.fontWeight ?? FontWeight.w500,
              ),
        ),
        if (figure != null)
          keycapText(
            figure,
            style: theme.textTheme.figure.copyWith(
              color: over ? c.dangerText : c.textMuted,
            ),
          ),
      ],
    );
  }

  Widget _several(BuildContext context, List<RawMeterPart> parts) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    return RawPartsMeter(
      parts: parts,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: semanticLabel ?? keycapTextOf(label) ?? '',
      motion: theme.motion.colour,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(context, layered, valueLabel),
          const SizedBox(height: KeycapSpacing.small),
          RawPartsMeterBar(
            child: SizedBox(
              height: keycapControlSize(
                layered,
                Size(0, layered.minimumSize?.height ?? 44),
              ).height,
              child: KeycapWell(
                radius: BorderRadius.circular(theme.radius(RawCorner.small)),
                padding: const EdgeInsets.all(KeycapSpacing.tight),
                child: _PartKeys(details: details),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: KeycapSpacing.small),
            _PartsLegend(details: details),
          ],
        ],
      ),
    );
  }

  Widget _whole(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final v = value.clamp(0.0, 1.0);
    final over = high != null && v > high!;
    final percent = RawWidgetsLocalizations.of(context).formatPercent(v);
    final figure = valueLabel ?? Text(percent);
    return Semantics(
      label: semanticLabel ?? keycapTextOf(label),
      value: valueLabel == null ? percent : keycapTextOf(valueLabel),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(context, layered, figure, over: over),
          const SizedBox(height: KeycapSpacing.small),
          keycapSized(
            layered,
            _Slot(
              height: keycapControlSize(
                layered,
                Size(0, layered.minimumSize?.height ?? 10),
              ).height,
              fill: v,
              color: over
                  ? c.danger.top
                  : layered.backgroundColor ?? c.accent.top,
              shape: keycapStyledOutline(theme, layered, RawCorner.full),
              side: layered.side,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DoubleProperty('value', value))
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

/// A place held while its content loads: a shallow well the shape of what
/// is coming (a line of text, a row, a picture), its background breathing
/// slowly (still under Reduce Motion). A screen reader passes it by; say
/// "Loading" once for the whole region.
///
/// ```dart
/// const KeycapSkeleton(height: 16, width: 180)
/// ```
class KeycapSkeleton extends StatelessWidget {
  /// A placeholder [width] by [height]; the line's width when [width] is
  /// null.
  const KeycapSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius,
    this.style,
  });

  /// A placeholder for [lines] lines of text, the last one shorter.
  static Widget lines(int lines, {double lineHeight = 16}) => LimitedBox(
    maxWidth: 160,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines; i++) ...[
          if (i > 0) const SizedBox(height: KeycapSpacing.small),
          FractionallySizedBox(
            widthFactor: i == lines - 1 && lines > 1 ? 0.6 : 1,
            child: KeycapSkeleton(height: lineHeight),
          ),
        ],
      ],
    ),
  );

  /// Its width; null fills the width it is given (160 in a [Row], which gives
  /// none).
  final double? width;

  /// Its height.
  final double height;

  /// Its corners; a third of its height (at most the well's) when null.
  final double? radius;

  /// Overrides, over [KeycapThemeData.skeletonStyle]: [RawStyle.backgroundColor] the
  /// background it breathes from, [RawStyle.sideColor] its border.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.skeletonStyle], const {});
    final floor = layered.backgroundColor ?? c.well;
    final rim = layered.sideColor ?? c.edge;
    final r =
        radius ??
        math.min(height / 3, KeycapTheme.of(context).radius(RawCorner.medium));
    final outline = keycapStyledOutline(theme, layered, RawCorner.small);
    final edge = layered.side;
    return ExcludeSemantics(
      child: keycapSized(
        layered,
        LimitedBox(
          maxWidth: width ?? 160,
          child: SizedBox(
            width: width ?? double.infinity,
            height: height,
            child: _Turning(
              period: const Duration(milliseconds: 2400),
              still: 0,
              builder: (context, t) {
                final breath = (1 - math.cos(t * 2 * math.pi)) / 2;
                // The floor deepens and comes back, never past the case's
                // colour (in dark mode a pressed well is lighter than the case),
                // and the well's edge holds its shape while it does.
                final deep = Color.alphaBlend(c.wellShade, floor);
                final shade = Color.lerp(floor, deep, breath * 0.8);
                return DecoratedBox(
                  decoration: outline == null && edge == null
                      ? BoxDecoration(
                          color: shade,
                          borderRadius: BorderRadius.circular(r),
                          border: Border.all(color: rim),
                        )
                      : ShapeDecoration(
                          color: shade,
                          shape:
                              (outline ??
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(r),
                                      ))
                                  .copyWith(
                                    side: edge ?? BorderSide(color: rim),
                                  ),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// What a [KeycapBanner] or a [KeycapStatusView] says: its glyph and text colour.
enum KeycapTone {
  /// Something to know.
  info,

  /// Something went well.
  success,

  /// Something to watch.
  warning,

  /// Something went wrong.
  danger;

  /// The tone's colour in [colors]: what a banner's glyph and text, a status
  /// view's glyph and a tag's text prints in. The four stay apart in every
  /// colourway, in light and dark mode.
  ///
  /// ```dart
  /// KeycapTone.success.inkIn(KeycapTheme.of(context).colors)
  /// ```
  Color colorIn(KeycapColors colors) => switch (this) {
    KeycapTone.info => colors.info,
    KeycapTone.success => colors.success,
    KeycapTone.warning => colors.text,
    KeycapTone.danger => colors.dangerText,
  };
}

(RawGlyph, Color) _toneOf(KeycapTone tone, KeycapColors c) => (
  switch (tone) {
    KeycapTone.info => RawGlyph.info,
    KeycapTone.success => RawGlyph.success,
    KeycapTone.warning => RawGlyph.warning,
    KeycapTone.danger => RawGlyph.error,
  },
  tone.colorIn(c),
);

/// A message on the page, in a well of its own: its glyph and text in the
/// [tone]'s colour, a [title] over a [message], and its actions printed under
/// them (or at the end, from 600 wide). [onDismissed] adds a small close
/// key. Announced as it appears.
///
/// ```dart
/// KeycapBanner(tone: KeycapTone.danger, title: const Text('Sync failed'), message: const Text('Your last 3 notes are only on this device.'), actions: [KeycapButton.text(onPressed: retry, child: const Text('Try again'))])
/// ```
class KeycapBanner extends StatelessWidget {
  /// A banner.
  const KeycapBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = KeycapTone.info,
    this.actions = const [],
    this.onDismissed,
    this.style,
  });

  /// Its headline.
  final Widget title;

  /// More text under it.
  final Widget? message;

  /// What kind of news it is.
  final KeycapTone tone;

  /// What can be done about it: printed keys (`KeycapButton.text`) or one
  /// key.
  final List<Widget> actions;

  /// Puts it away; no close key when null.
  final VoidCallback? onDismissed;

  /// Overrides, over [KeycapThemeData.bannerStyle]: [RawStyle.backgroundColor] its
  /// background.
  ///
  /// Reads only `fill`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.bannerStyle], const {});
    final (icon, ink) = _toneOf(tone, c);
    final wide = MediaQuery.widthOf(context) >= 600;
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        keycapText(
          title,
          style: theme.textTheme.body
              .merge(layered.textStyle)
              .copyWith(
                color: layered.textStyle?.color ?? c.text,
                fontWeight: layered.textStyle?.fontWeight ?? FontWeight.w500,
              ),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: KeycapSpacing.tight / 2),
            child: keycapText(message!, style: theme.textTheme.secondary),
          ),
      ],
    );
    final acts = actions.isEmpty
        ? null
        : KeycapKeyLine(
            keys: actions,
            child: Wrap(
              spacing: KeycapSpacing.small,
              runSpacing: KeycapSpacing.small,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions,
            ),
          );
    return Semantics(
      container: true,
      liveRegion: true,
      child: keycapSized(
        layered,
        KeycapWell(
          backgroundColor: layered.backgroundColor,
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsetsDirectional.fromSTEB(
                KeycapSpacing.regular,
                KeycapSpacing.medium,
                KeycapSpacing.small,
                KeycapSpacing.medium,
              ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: KeycapSpacing.hairline),
                child: keycapGlyph(context, icon, size: 20, color: ink),
              ),
              const SizedBox(width: KeycapSpacing.medium),
              Expanded(
                child: wide && acts != null
                    ? Row(
                        children: [
                          Expanded(child: words),
                          const SizedBox(width: KeycapSpacing.medium),
                          acts,
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          words,
                          if (acts != null) ...[
                            const SizedBox(height: KeycapSpacing.small),
                            acts,
                          ],
                        ],
                      ),
              ),
              if (onDismissed != null)
                KeycapIconButton(
                  icon: keycapGlyph(context, RawGlyph.close),
                  semanticLabel: RawWidgetsLocalizations.of(context)
                      .closeButtonLabel,
                  onPressed: onDismissed,
                  style: const KeycapStyle(
                    minimumSize: WidgetStatePropertyAll(Size.square(36)),
                    iconSize: WidgetStatePropertyAll(16),
                  ),
                )
              else
                const SizedBox(width: KeycapSpacing.small),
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
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(EnumProperty<KeycapTone>('tone', tone));
  }
}

/// What a [KeycapStatusView] shows.
enum KeycapStatus {
  /// Loading: a spinner over the text.
  loading,

  /// Nothing here yet.
  empty,

  /// Something went wrong.
  error,

  /// Done.
  success,
}

/// A screen, or a region of one, with nothing to show but its state:
/// loading, empty, failed, done. A glyph printed on the background of a small
/// square well, a [title], a [message], and at most one [action] key
/// under them, centred. A failure is announced.
///
/// ```dart
/// KeycapStatusView(status: KeycapStatus.error, title: const Text('Sync failed'), message: const Text('Check your connection.'), action: KeycapButton(onPressed: retry, child: const Text('Try again')))
/// ```
class KeycapStatusView extends StatelessWidget {
  /// A status view.
  const KeycapStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.secondaryAction,
    this.style,
  }) : _under = null;

  const KeycapStatusView._under(
    this._under, {
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.style,
  }) : secondaryAction = null;

  /// What it shows.
  final KeycapStatus status;

  /// Its headline.
  final Widget title;

  /// More text.
  final Widget? message;

  /// The glyph; the status's own when null.
  final Widget? icon;

  /// The one thing to do about it: a key.
  final Widget? action;

  /// A lesser thing to do: a printed key (`KeycapButton.text`).
  final Widget? secondaryAction;

  /// Overrides, over [KeycapThemeData.statusViewStyle]: [RawStyle.backgroundColor] the
  /// mark's well, [RawStyle.foregroundColor] its glyph, [RawStyle.textStyle] the
  /// headline's, [RawStyle.padding] the space round it all.
  ///
  /// Reads only `fill`, `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final KeycapStyle? style;

  // An empty state's layer, between [style] and the theme's status view.
  final KeycapStyle? _under;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      _under,
      theme.statusViewStyle,
    ], const {});
    final (glyph, tone) = switch (status) {
      KeycapStatus.loading => (null, c.textMuted),
      KeycapStatus.empty => (KeycapGlyph.empty, c.textMuted),
      KeycapStatus.error => (KeycapGlyph.offline, c.dangerText),
      KeycapStatus.success => (RawGlyph.success, c.success),
    };
    final ink = layered.foregroundColor ?? tone;
    final mark = SizedBox.square(
      dimension: 64,
      child: KeycapWell(
        radius: BorderRadius.circular(theme.radius(RawCorner.medium)),
        backgroundColor: layered.backgroundColor,
        child: Center(
          child: status == KeycapStatus.loading && icon == null
              ? KeycapSpinner(size: layered.iconSize ?? 28)
              : IconTheme.merge(
                  data: IconThemeData(size: layered.iconSize ?? 28, color: ink),
                  child: icon ?? keycapGlyph(context, glyph!),
                ),
        ),
      ),
    );
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: mark),
        const SizedBox(height: KeycapSpacing.regular),
        keycapText(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.heading
              .merge(layered.textStyle)
              .copyWith(color: layered.textStyle?.color ?? c.text),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: KeycapSpacing.small),
            child: keycapText(
              message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.body.copyWith(color: c.textMuted),
            ),
          ),
        if (action != null || secondaryAction != null) ...[
          const SizedBox(height: KeycapSpacing.large),
          KeycapKeyLine(
            keys: [action, secondaryAction],
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: KeycapSpacing.small,
              runSpacing: KeycapSpacing.small,
              children: [?action, ?secondaryAction],
            ),
          ),
        ],
      ],
    );
    return Center(
      child: ConstrainedBox(
        constraints: keycapConstraints(layered, maxWidth: 420),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(KeycapSpacing.large),
          child: Semantics(
            container: true,
            liveRegion: status == KeycapStatus.error,
            child: body,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<KeycapStatus>('status', status))
      ..add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// A list or a screen with nothing in it yet: a glyph in a small well, a
/// [title] saying what will be here, a [message] saying how, and the one
/// [action] that starts it. [KeycapStatusView] at [KeycapStatus.empty].
///
/// ```dart
/// KeycapEmptyState(icon: const Icon(LucideIcons.notebookPen), title: const Text('No notes yet'), message: const Text('Notes you write show here.'), action: KeycapButton.accent(onPressed: write, child: const Text('New note')))
/// ```
class KeycapEmptyState extends StatelessWidget {
  /// An empty state.
  const KeycapEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.style,
  });

  /// What will be here.
  final Widget title;

  /// How it gets here.
  final Widget? message;

  /// The glyph; an empty tray when null.
  final Widget? icon;

  /// The one thing to do: a key.
  final Widget? action;

  /// Overrides, over [KeycapThemeData.emptyStateStyle] and
  /// [KeycapThemeData.statusViewStyle]: as [KeycapStatusView.style].
  ///
  /// Reads only `fill`, `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => KeycapStatusView._under(
    KeycapTheme.of(context).emptyStateStyle,
    status: KeycapStatus.empty,
    title: title,
    message: message,
    icon: icon,
    action: action,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('title', title));
  }
}

// The key of a meter's part: a dot printed on it from the sixth on, where the colours
// come round again, so that no two parts look alike.
class _PartKey extends StatelessWidget {
  const _PartKey({
    required this.index,
    required this.part,
    required this.walls,
    this.picked = false,
  });

  final int index;
  final RawMeterPartDetails part;
  final KeycapWalls walls;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final cap = keycapSeriesCap(theme.colors, index, part.color);
    final face = keycapSeriesFace(theme, cap, picked: picked);
    return AnimatedKeycapCap(
      decoration: face.copyWith(travel: picked ? 1 : 0),
      walls: walls,
      seated: false,
      child: index < 5
          ? null
          : Center(
              child: SizedBox.square(
                dimension: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: face.legend,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
    );
  }
}

// A meter's parts as keys side by side, each as wide as its share.
class _PartKeys extends StatelessWidget {
  const _PartKeys({required this.details});

  final RawPartsMeterDetails details;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final walls = keycapWalls(theme, box.maxHeight);
        final keys = <Widget>[];
        var from = 0.0;
        for (final (i, part) in details.parts.indexed) {
          if (part.share <= 0) continue;
          // The gap after a key is taken from it; the smallest stays a key.
          final to = math.min(
            math.max(from + 6, (part.start + part.share) * box.maxWidth - 2),
            box.maxWidth,
          );
          final wide = to - from;
          if (wide <= 0) break;
          keys.add(
            PositionedDirectional(
              start: from,
              width: wide,
              top: 0,
              bottom: 0,
              child: _PartKey(
                index: i,
                part: part,
                picked: details.active == i,
                walls: (
                  side: math.min(walls.side, wide / 4),
                  back: walls.back,
                  front: walls.front,
                ),
              ),
            ),
          );
          from = to + 2;
        }
        return Stack(
          children: [
            // What is free is the empty well, lit when it is the one picked.
            if (from < box.maxWidth)
              PositionedDirectional(
                start: from,
                end: 0,
                top: 0,
                bottom: 0,
                child: KeycapLit(
                  lit: details.active == details.parts.length,
                  light: KeycapLight.floor,
                  radius: BorderRadius.circular(
                    keycapSmallCorner(theme, box.maxHeight),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ...keys,
          ],
        );
      },
    );
  }
}

// A meter's parts in words: a small key of each, its name and its amount.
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
            ? (box.maxWidth - KeycapSpacing.regular) / 2
            : box.maxWidth;
        return Wrap(
          spacing: KeycapSpacing.regular,
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(width: width, child: _row(context, i, part)),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int i, RawMeterPartDetails part) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final active = details.active == i;
    return RawPartsMeterItem(
      index: i,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.pageSelected.withValues(alpha: active ? 1 : 0),
          borderRadius: BorderRadius.circular(
            theme.radius(RawCorner.extraSmall),
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: const EdgeInsets.all(KeycapSpacing.small),
            child: Row(
              spacing: KeycapSpacing.small,
              children: [
                SizedBox.square(
                  dimension: MediaQuery.textScalerOf(context).scale(16),
                  child: i == details.parts.length
                      ? KeycapWell(
                          radius: BorderRadius.circular(
                            keycapSmallCorner(theme, 16),
                          ),
                          backgroundColor: c.well,
                        )
                      : _PartKey(
                          index: i,
                          part: part,
                          walls: const (side: 1, back: .5, front: 2),
                        ),
                ),
                // The amount goes under its name where both have no room.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: KeycapSpacing.small,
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
