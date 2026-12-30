/// Meters: [FrostedTrack] with its legend, [FrostedBar], [FrostedMeter],
/// [FrostedDueLine] and [FrostedDoneMark].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../localizations.dart';
import '../../parts/amount_words.dart';
import '../../parts/cap.dart';
import '../../parts/face.dart';
import '../../parts/pane_words.dart';
import '../../theme.dart';
import '../marks/marks.dart';
import '../money/money.dart';
import '../pressable/pressable.dart';

import 'package:ui_core/ui_core.dart';

import '../../parts/shared_words.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

// The source's inks and hues the CSS names in place, which the theme has no
// role for; its whites and its ink's hairlines are the theme's sheens
// (FrostedSheens), so the dark appearance has its own.
// metric: the kept band's far stop, the money-in green at .22, and its ring
// at .16 (`.seg--kept`).
const Color _keptTo = Color(0x3840A874);
const Color _keptRing = Color(0x2940A874);
// metric: the done mark's glow (#6BD1D2 at .34 to nothing) and its rings'
// stops (#7FD2B0, #A9AEF0, #6BD1D2: the SVG's own) at .75/.52/.32/.18
// (`.done-rings`); the check's halo is the sheens' (`.done-check`).
const Color _doneGlow = Color(0x576BD1D2);
const List<Color> _doneRingStops = [
  Color(0xFF7FD2B0),
  Color(0xFFA9AEF0),
  Color(0xFF6BD1D2),
];
const List<double> _doneRingRadii = [58, 78, 98, 118];
const List<double> _doneRingOpacities = [0.75, 0.52, 0.32, 0.18];
const double _doneRingsBox = 240;
const double _doneRingStroke = 1.5;
// metric: the due line's rule, the pane's ink at .28, and its words in the
// hue's note ink (`.due-line::before`, `.due-l`).
const double _dueRuleOpacity = 0.28;
// metric: the width a track lays itself across when its parent sets none
// (a Wrap); in a column it fills the width it is given.
const double _looseWidth = 320;
// metric: a legend's fixed rows per column (`.legend` repeat(4, auto)) and
// a three-across legend's entries per row (`.legend--3`).
const int _legendRows = 4;

/// The padding above and below a legend's row on a desktop.
const double _allocationRowInset = 10;

/// The text size of a name in that legend.
const double _allocationName = 14;
const int _legendAcross = 3;
// metric: merchant cards across on the desktop (`.a-tm .merchants`).
// metric: compare rows 16 apart, a row's head 8 over its tube, the head's
// name and amount 12 apart (`.cmp`, `.cmp-r`, `.cmp-h`).
// metric: merchant rows 2 apart on a phone (`.merchants`).
// metric: the statement's closed bead ring 2.5, its due bead ring 1.5
// (`.stl-n--closed`, `.stl-n--due`).
// metric: the due line's second bead ring, 1.5 of the hue (`.due-line i + i`).
const double _dueBeadRing = 1.5;
// metric: a frozen card's limit stands at .45 (`.lim--off`).
const double _limitOffOpacity = 0.45;

/// Light at the top in [color], which fades out at [stop].
LinearGradient _topSheen(Color color, double stop) => RawLinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [color, color.withValues(alpha: 0)],
  stops: [0, stop],
);

/// A line that is cut off instead of wrapped: a [Text] in [style], or any other
/// widget as it is.
Widget _lineOf(
  BuildContext context,
  Widget words,
  TextStyle style, {
  TextAlign? align,
}) => frostedText(
  context,
  words,
  style,
  maxLines: 1,
  softWrap: false,
  overflow: TextOverflow.clip,
  textAlign: align,
);

Widget _line(
  String text,
  TextStyle style, {
  TextAlign? align,
  TextDirection? direction,
}) => Text(
  text,
  style: style,
  maxLines: 1,
  softWrap: false,
  overflow: TextOverflow.clip,
  textAlign: align,
  textDirection: direction,
);

/// The width of [constraints], or a default when they have none.
double _widthOf(BoxConstraints constraints) =>
    constraints.hasBoundedWidth ? constraints.maxWidth : _looseWidth;

// ---------------------------------------------------------------------------
// The prism track
// ---------------------------------------------------------------------------

/// The heights of a [FrostedTrack].
enum FrostedTrackSize {
  /// 40 high, or 56 on a desktop, with space for a [FrostedSegmentLabel].
  large,

  /// 16 high, for a card.
  small,

  /// 10 high.
  extraSmall;

  /// The height at [context].
  double heightIn(BuildContext context) => switch (this) {
    FrostedTrackSize.large =>
      FrostedBreakpoints.isWide(context)
          ? FrostedChromeMetrics.frostedTrackWide
          : FrostedChromeMetrics.frostedTrack,
    FrostedTrackSize.small => FrostedChromeMetrics.frostedTrackSmall,
    FrostedTrackSize.extraSmall => FrostedChromeMetrics.frostedTrackLeast,
  };

  /// How far the mark for the expected value reaches beyond the bar.
  double get reach => this == FrostedTrackSize.large
      ? FrostedChromeMetrics.paceReach
      : FrostedChromeMetrics.paceReachSmall;
}

/// The kinds of segment in a [FrostedTrack].
enum FrostedBandVariant {
  /// In the colour of its hue.
  hue,

  /// In a pale version of its hue, as for the rest of a category.
  part,

  /// Grey, for what is left of the whole.
  left,

  /// Pale green, for money that came in and stayed.
  kept,

  /// White with a border in the hue, for money that leaves an account.
  leave,

  /// In the hue with more light, for money that arrives.
  arrive,
}

/// Where a [FrostedSegmentLabel] is in its segment.
enum FrostedSegmentAlign {
  /// At the start.
  start,

  /// At the end, as for the second share.
  end,
}

/// A segment of a [FrostedTrack], as wide as its [weight] compared with the
/// others.
///
/// ```dart
/// FrostedBand(412.36, hue: t.hues.orchid, name: 'Groceries')
/// ```
@immutable
final class FrostedBand {
  /// A segment with a [weight].
  const FrostedBand(
    this.weight, {
    this.hue,
    this.variant = FrostedBandVariant.hue,
    this.name,
    this.label,
    this.key,
  });

  /// The amount that it stands for.
  final num weight;

  /// Its colour; null uses the default.
  final FrostedHue? hue;

  /// Its kind.
  final FrostedBandVariant variant;

  /// Its name, for the legend and a screen reader.
  final String? name;

  /// What is inside it, usually a [FrostedSegmentLabel].
  final Widget? label;

  /// Its key.
  final Key? key;
}

/// A name above an amount, inside a segment of a [FrostedTrack].
///
/// ```dart
/// FrostedSegmentLabel('You', '\$14.00')
/// ```
class FrostedSegmentLabel extends StatelessWidget {
  /// A name with an [amount].
  const FrostedSegmentLabel(
    this.name,
    this.amount, {
    this.align = FrostedSegmentAlign.start,
    this.color,
    this.style,
    super.key,
  });

  /// The name.
  final String name;

  /// The amount, already as text.
  final String amount;

  /// At which end of the segment it is.
  final FrostedSegmentAlign align;

  /// The colour of the text; null uses that of the segment.
  final Color? color;

  /// Its style, over [FrostedComponentThemes.meter], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final color =
        this.color ??
        DefaultTextStyle.of(context).style.color ??
        t.colorScheme.textPrimary;
    final start = align == FrostedSegmentAlign.start;
    final lines = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: start
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      spacing: FrostedChromeMetrics.frostedLabelGap,
      children: [
        _line(name, t.textTheme.labelSmall.c(color)),
        _line(
          amount,
          t.textTheme.labelLarge.display.tabular.tracked(-0.01).c(color),
        ),
      ],
    );
    // The band is as tall as its track: at large text the two lines shrink
    // to fit its height rather than run past its foot. Their width stays the
    // band's, so a narrow band still clips them at its end, as the source.
    return LayoutBuilder(
      builder: (context, box) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: start
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        child: box.hasBoundedWidth
            ? SizedBox(width: box.maxWidth, child: lines)
            : lines,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('name', name))
      ..add(StringProperty('amount', amount))
      ..add(
        EnumProperty<FrostedSegmentAlign>(
          'align',
          align,
          defaultValue: FrostedSegmentAlign.start,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// The mark for the expected value on a bar: a thin line that reaches beyond
/// its edges.
///
/// ```dart
/// FrostedPaceTick(height: 20)
/// ```
class FrostedPaceTick extends StatelessWidget {
  /// A mark for the expected value.
  const FrostedPaceTick({this.height, this.style, super.key});

  /// Its height; null uses the whole height.
  final double? height;

  /// Its style, over [FrostedComponentThemes.meter], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    return SizedBox(
      width: FrostedChromeMetrics.paceTick,
      height: height,
      child: DecoratedBox(
        decoration: RawBoxDecoration(
          color: t.colorScheme.paceTick,
          borderRadius: BorderRadius.circular(FrostedCorners.rFull),
          boxShadow: [
            BoxShadow(
              color: t.colorScheme.paceTickRing,
              spreadRadius: FrostedChromeMetrics.paceRing,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties.add(DoubleProperty('height', height, defaultValue: null));
  }
}

/// The labels below a bar: one at each end, and perhaps one before the mark for
/// the expected value. When the two don't fit, both become narrower.
///
/// ```dart
/// FrostedScale(start: Text('\$0'), paceAt: 212, paceLabel: 'Budget \$250')
/// ```
class FrostedScale extends StatelessWidget {
  /// The labels below a bar.
  const FrostedScale({
    this.start,
    this.trailing,
    this.paceAt,
    this.paceLabel,
    this.style,
    super.key,
  });

  /// The label at the start.
  final Widget? start;

  /// The label at the end.
  final Widget? trailing;

  /// The distance of the mark from the start.
  final double? paceAt;

  /// The label of the mark, which ends before it.
  final String? paceLabel;

  /// Its style, over [FrostedComponentThemes.meter], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: FrostedChromeMetrics.frostedScaleHeight,
          ),
          child: DefaultTextStyle.merge(
            style: t.textTheme.labelMedium,
            child: _ScaleEnds(
              children: [
                start ?? const SizedBox.shrink(),
                trailing ?? const SizedBox.shrink(),
              ],
            ),
          ),
        ),
        if (paceAt != null && paceLabel != null)
          PositionedDirectional(
            start: paceAt! - FrostedChromeMetrics.paceLabelGap,
            top: 0,
            child: FractionalTranslation(
              translation: Offset(rtl ? 1 : -1, 0),
              child: _line(
                paceLabel!,
                t.textTheme.labelMedium.c(t.colorScheme.textPrimary),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('paceAt', paceAt, defaultValue: null))
      ..add(StringProperty('paceLabel', paceLabel, defaultValue: null));
  }
}

/// The layout of the two labels: one at the start and one at the end, both
/// narrower when they don't fit.
class _ScaleEnds extends MultiChildRenderObjectWidget {
  const _ScaleEnds({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScaleEnds(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScaleEnds renderObject,
  ) => renderObject.direction = Directionality.of(context);
}

class _ScaleEndsData extends ContainerBoxParentData<RenderBox> {}

class _RenderScaleEnds extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ScaleEndsData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ScaleEndsData> {
  _RenderScaleEnds(this._direction);

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ScaleEndsData) {
      child.parentData = _ScaleEndsData();
    }
  }

  /// The width of each label at [width]: its own, or a share of the width when
  /// they don't all fit.
  List<double> _widths(double width) {
    final own = [
      for (final c in getChildrenAsList())
        c.getMaxIntrinsicWidth(double.infinity),
    ];
    final total = own.fold(0.0, (a, b) => a + b);
    if (!width.isFinite || total <= width) return own;
    return [for (final w in own) width * w / total];
  }

  double _extent(BoxConstraints c, List<double> widths) =>
      c.hasBoundedWidth ? c.maxWidth : widths.fold(0.0, (a, b) => a + b);

  @override
  double computeMinIntrinsicWidth(double height) {
    var sum = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      sum += c.getMinIntrinsicWidth(height);
    }
    return sum;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var sum = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      sum += c.getMaxIntrinsicWidth(height);
    }
    return sum;
  }

  double _tallest(double width, double Function(RenderBox, double) measure) {
    final widths = _widths(width);
    var h = 0.0;
    var i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      h = math.max(h, measure(c, widths[i++]));
    }
    return h;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tallest(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tallest(width, (c, w) => c.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final widths = _widths(constraints.maxWidth);
    final h = _tallest(
      constraints.maxWidth,
      (c, w) => c.getDryLayout(BoxConstraints(maxWidth: w)).height,
    );
    return constraints.constrain(Size(_extent(constraints, widths), h));
  }

  @override
  void performLayout() {
    final widths = _widths(constraints.maxWidth);
    final extent = _extent(constraints, widths);
    var h = 0.0;
    var i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      c.layout(BoxConstraints(maxWidth: widths[i++]), parentUsesSize: true);
      h = math.max(h, c.size.height);
    }
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final w = c.size.width;
      // The first at the start; the last (when there are two) at the end.
      final x = c == firstChild ? 0.0 : extent - w;
      (c.parentData! as _ScaleEndsData).offset = Offset(
        _direction == TextDirection.rtl ? extent - x - w : x,
        0,
      );
    }
    size = constraints.constrain(Size(extent, h));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// A bar in several colours, one for each of its [bands], for how a whole is
/// divided. [pace] adds a mark for the expected value, and there can be labels
/// below the bar.
///
/// With [legend] the names and values of the segments are below it, and the
/// pointer, a press or the arrow keys highlight one.
///
/// ```dart
/// FrostedTrack(size: FrostedTrackSize.small, legend: true, formatValue: (v) => '$v GB', bands: [FrostedBand(84.2, hue: t.hues.iris, name: 'Photos'), FrostedBand(171.8, variant: FrostedBandVariant.left, name: 'Free')])
/// ```
///
/// ```dart
/// FrostedTrack(bands: [FrostedBand(20860, hue: t.hues.azure, name: 'Emergency fund'), FrostedBand(5460, variant: FrostedBandVariant.left, name: 'to go')])
/// ```
class FrostedTrack extends StatelessWidget {
  /// A bar with [bands].
  const FrostedTrack({
    required this.bands,
    this.size = FrostedTrackSize.large,
    this.pace,
    this.paceLabel,
    this.scaleStart,
    this.scaleEnd,
    this.scaleGap = FrostedChromeMetrics.frostedScaleGap,
    this.label,
    this.legend = false,
    this.formatValue,
    this.onActiveBandChanged,
    this.style,
    super.key,
  });

  /// The segments, from the start.
  final List<FrostedBand> bands;

  /// Whether the names and values are below the bar. All segments need a name
  /// then, except the last, which without one is the rest.
  final bool legend;

  /// Writes the value of a segment, as "84.2 GB", for the legend and a screen
  /// reader; null uses its share.
  final String Function(double value)? formatValue;

  /// Called with the index of the highlighted segment, or null for none, as to
  /// show its value elsewhere.
  final ValueChanged<int?>? onActiveBandChanged;

  // Whether a band can be picked.
  bool get _picks => legend || onActiveBandChanged != null;

  /// Its height.
  final FrostedTrackSize size;

  /// Where the mark for the expected value is, as a share of the whole; null
  /// for none.
  final double? pace;

  /// The label of that mark.
  final String? paceLabel;

  /// The label at the start, below the bar.
  final Widget? scaleStart;

  /// The label at the end, below the bar.
  final Widget? scaleEnd;

  /// The space between the bar and its labels.
  final double scaleGap;

  /// What a screen reader reads; null reads the names with their shares.
  final String? label;

  double get _total => bands.fold<double>(
    0,
    (sum, band) => sum + math.max(0, band.weight.toDouble()),
  );

  String _words(BuildContext context) {
    final digits = RawWidgetsLocalizations.of(context);
    final total = _total;
    final parts = <String>[
      for (final band in bands)
        if (band.name != null)
          total > 0
              ? '${band.name} ${digits.formatPercent(FrostedFormat.percent(math.max(0, band.weight), total) / 100)}'
              : band.name!,
    ];
    return parts.join(', ');
  }

  /// Its style, over [FrostedComponentThemes.meter], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final height = size.heightIn(context);
    final total = _total;
    // An app's outline for the track: the track takes it, and the bands at
    // its two ends take it on their outer ends (their joins square), so the
    // bands run with the track; nothing given, the look's round ends.
    final layers = FrostedStyleLayers(
      style,
      t.components.meter,
      const <WidgetState>{},
      t,
    );
    final textDirection = Directionality.of(context);
    OutlinedBorder? cutOf({required bool starts, required bool ends}) =>
        layers.within(
          FrostedCorners.full,
          alwaysRound: true,
          own: 0,
          by: 0,
          starts: starts,
          ends: ends,
          height: height,
          direction: textDirection,
        );
    final trackCut = cutOf(starts: true, ends: true);
    final hasScale =
        scaleStart != null || scaleEnd != null || paceLabel != null;
    // The track with [shares] of its width, the bands but the one [picked] pale.
    Widget drawn(
      List<double> shares, {
      RawPartsMeterDetails? details,
      int? picked,
    }) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = _widthOf(constraints);
          final n = bands.length;
          final gaps = FrostedChromeMetrics.frostedGap * math.max(0, n - 1);
          final room = math.max(0.0, width - gaps);
          double? tickX;
          if (pace != null && n > 0) {
            final f = pace!.clamp(0.0, 1.0);
            var before = 0;
            var reached = 0.0;
            for (var i = 0; i < n - 1; i++) {
              reached += shares[i];
              if (reached < f) {
                before++;
              } else {
                break;
              }
            }
            tickX = room * f + before * FrostedChromeMetrics.frostedGap;
          }
          final track = SizedBox(
            width: width,
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: trackCut == null
                        ? RawBoxDecoration(
                            color: t.glass.track,
                            borderRadius: BorderRadius.circular(
                              FrostedCorners.rFull,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: t.glass.trackEdge,
                                spreadRadius: FrostedChromeMetrics.outline,
                              ),
                            ],
                          )
                        : RawShapeDecoration(
                            color: t.glass.track,
                            shape: trackCut,
                            shadows: [
                              BoxShadow(
                                color: t.glass.trackEdge,
                                spreadRadius: FrostedChromeMetrics.outline,
                              ),
                            ],
                          ),
                  ),
                ),
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < n; i++) ...[
                        if (i > 0)
                          const SizedBox(
                            width: FrostedChromeMetrics.frostedGap,
                          ),
                        if (i == n - 1)
                          Expanded(
                            child: _BandBox(
                              key: bands[i].key,
                              band: bands[i],
                              pale: picked != null && picked != i,
                              first: i == 0,
                              last: true,
                              cut: cutOf(starts: i == 0, ends: true),
                            ),
                          )
                        else
                          SizedBox(
                            width: room * shares[i],
                            child: _BandBox(
                              key: bands[i].key,
                              band: bands[i],
                              pale: picked != null && picked != i,
                              first: i == 0,
                              last: false,
                              cut: i == 0
                                  ? cutOf(starts: true, ends: false)
                                  : null,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                if (tickX != null)
                  PositionedDirectional(
                    start: tickX - FrostedChromeMetrics.paceTick / 2,
                    top: -size.reach,
                    bottom: -size.reach,
                    child: const FrostedPaceTick(),
                  ),
              ],
            ),
          );
          final bar = details == null
              ? track
              : RawPartsMeterBar(
                  child: FrostedFocusRing(
                    shown: details.states.contains(WidgetState.focused),
                    radius: height / 2,
                    child: track,
                  ),
                );
          if (!hasScale) return bar;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: scaleGap,
            children: [
              bar,
              FrostedScale(
                start: scaleStart,
                trailing: scaleEnd,
                paceAt: tickX,
                paceLabel: paceLabel,
              ),
            ],
          );
        },
      );
    }

    if (!_picks) {
      return Semantics(
        label: label ?? _words(context),
        excludeSemantics: true,
        child: drawn([
          for (final band in bands)
            total > 0
                ? math.max(0, band.weight.toDouble()) / total
                : 1 / bands.length,
        ]),
      );
    }
    // A last band without a name is the rest of the whole.
    final rest = bands.isNotEmpty && bands.last.name == null;
    final named = rest ? bands.sublist(0, bands.length - 1) : bands;
    assert(
      named.every((band) => band.name != null),
      'A FrostedTrack whose bands can be picked needs a name for every band '
      'but the last.',
    );
    final format = formatValue;
    return RawPartsMeter(
      parts: [
        for (final band in named)
          RawMeterPart(band.name ?? '', math.max(0, band.weight.toDouble())),
      ],
      total: total,
      semanticLabel: label ?? '',
      formatValue: format,
      onActivePartChanged: onActiveBandChanged,
      builder: (context, details) {
        final shares = [for (final part in details.parts) part.share];
        final picked = details.active;
        final track = drawn(
          [
            ...shares,
            if (rest)
              math.max(
                0,
                1 - shares.fold<double>(0, (sum, share) => sum + share),
              ),
          ],
          details: details,
          picked: picked,
        );
        if (!legend) return track;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FrostedSpacing.s14,
          children: [
            track,
            _BandNames(
              bands: named,
              values: [
                for (final part in details.parts)
                  format == null
                      ? RawWidgetsLocalizations.of(context).formatPercent(
                          FrostedFormat.percent(part.value, total) / 100,
                        )
                      : part.valueText,
              ],
              picked: picked,
            ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedBand>('bands', bands))
      ..add(
        EnumProperty<FrostedTrackSize>(
          'size',
          size,
          defaultValue: FrostedTrackSize.large,
        ),
      )
      ..add(DoubleProperty('pace', pace, defaultValue: null))
      ..add(StringProperty('paceLabel', paceLabel, defaultValue: null))
      ..add(
        DoubleProperty(
          'scaleGap',
          scaleGap,
          defaultValue: FrostedChromeMetrics.frostedScaleGap,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(ObjectFlagProperty.has('formatValue', formatValue))
      ..add(ObjectFlagProperty.has('onActiveBandChanged', onActiveBandChanged))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

// The names and values under a track, in two columns where they fit: each row
// picks its band.
class _BandNames extends StatelessWidget {
  const _BandNames({
    required this.bands,
    required this.values,
    required this.picked,
  });

  final List<FrostedBand> bands;
  final List<String> values;
  final int? picked;

  static const double _gap = 26, _inset = 10;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final motion = FrostedMotion.of(context);
    final words = t.textTheme.bodyMedium
        .at(15)
        .line(20)
        .c(t.colorScheme.textPrimary);
    // The words stand under the track's ends; a picked row's tint reaches past
    // them.
    Widget row(int i) => RawPartsMeterItem(
      index: i,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            left: -_inset,
            right: -_inset,
            child: AnimatedContainer(
              duration: motion.fast,
              curve: motion.curve,
              decoration: BoxDecoration(
                color: picked == i
                    ? t.glass.tint
                    : t.glass.tint.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(
                  t.corner(RawCorner.medium, FrostedCorners.r12),
                ),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                32,
                FrostedBreakpoints.touchTargetOf(context),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                spacing: _inset,
                children: [
                  _swatch(t, bands[i]),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: _inset,
                      children: [
                        Text(bands[i].name ?? '', style: words),
                        Text(values[i], style: words.medium.tabular),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = _widthOf(constraints);
        final two =
            width >= MediaQuery.textScalerOf(context).scale(190) * 2 + _gap;
        final across = two ? (width - _gap) / 2 : width;
        return Wrap(
          spacing: _gap,
          children: [
            for (var i = 0; i < bands.length; i++)
              SizedBox(width: across, child: row(i)),
          ],
        );
      },
    );
  }

  Widget _swatch(FrostedThemeData t, FrostedBand band) =>
      band.variant == FrostedBandVariant.left
      ? Container(
          width: FrostedChromeMetrics.swatch,
          height: FrostedChromeMetrics.swatch,
          decoration: BoxDecoration(
            color: t.glass.track,
            shape: BoxShape.circle,
            border: Border.all(
              color: t.colorScheme.textTertiary,
              width: FrostedChromeMetrics.outline,
            ),
          ),
        )
      : FrostedSwatch(
          band.hue ?? t.hues.iris,
          part: band.variant == FrostedBandVariant.part,
        );
}

/// A segment of the bar, with round corners at the ends of the bar and its label
/// inside.
class _BandBox extends StatelessWidget {
  const _BandBox({
    required this.band,
    required this.first,
    required this.last,
    this.pale = false,
    this.cut,
    super.key,
  });

  // Whether another band is picked.
  final bool pale;

  final FrostedBand band;
  final bool first;
  final bool last;

  // An app's outline at the track's ends, the joins square; null keeps the
  // look's round ends.
  final OutlinedBorder? cut;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: pale ? .35 : 1,
    duration: FrostedMotion.of(context).fast,
    child: _box(context),
  );

  Widget _box(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final hue = band.hue ?? t.hues.iris;
    const full = Radius.circular(FrostedCorners.rFull);
    final radius = BorderRadiusDirectional.horizontal(
      start: first ? full : Radius.zero,
      end: last ? full : Radius.zero,
    ).resolve(Directionality.of(context));
    Widget? child;
    if (band.label != null) {
      final atEnd =
          band.label is FrostedSegmentLabel &&
          (band.label! as FrostedSegmentLabel).align == FrostedSegmentAlign.end;
      child = Padding(
        padding: EdgeInsetsDirectional.only(
          start: first
              ? FrostedChromeMetrics.frostedLabelInsetEnd
              : FrostedChromeMetrics.frostedLabelInset,
          end: atEnd
              ? FrostedChromeMetrics.frostedLabelInsetEnd
              : FrostedChromeMetrics.frostedLabelInset,
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: hue.foregroundDeep),
          child: band.label!,
        ),
      );
    }
    return switch (band.variant) {
      FrostedBandVariant.hue => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        gradients: [hue.band, _topSheen(t.sheens.bandSheen, 0.55)],
        sheen: t.sheens.bandLight,
        edge: t.sheens.bandShade,
        edges: const EdgeInsets.only(bottom: FrostedChromeMetrics.outline),
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.part => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        color: hue.tintSolid,
        ring: hue.edge,
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.left => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        color: t.glass.tint,
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.kept => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        gradients: [
          RawLinearGradient(colors: [t.colorScheme.moneyInTint, _keptTo]),
        ],
        ring: _keptRing,
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.leave => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        color: t.sheens.leaveFill,
        ring: hue.edge,
        clipChild: true,
        child: child,
      ),
      FrostedBandVariant.arrive => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        shape: cut,
        gradients: [
          RawLinearGradient(colors: [hue.b, hue.a]),
          _topSheen(t.sheens.arriveSheen, 0.7),
        ],
        ring: t.sheens.arriveRing,
        clipChild: true,
        child: child,
      ),
    };
  }
}

// ---------------------------------------------------------------------------
// The legend
// ---------------------------------------------------------------------------

/// The layouts of a [FrostedLegend].
enum FrostedLegendVariant {
  /// Two columns with four rows each.
  columns,

  /// Three entries side by side.
  threeColumns,

  /// A row for each entry, with its name, its share and its amount.
  rows,

  /// Three entries side by side on a phone, and on a desktop a row for each
  /// with thin lines between them.
  allocation,
}

class _LegendScope extends InheritedWidget {
  const _LegendScope({required this.variant, required super.child});

  final FrostedLegendVariant variant;

  static FrostedLegendVariant of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LegendScope>()?.variant ??
      FrostedLegendVariant.columns;

  @override
  bool updateShouldNotify(_LegendScope oldWidget) =>
      variant != oldWidget.variant;
}

/// The line height of an entry.
const double _partLine = 18.2;

/// An entry of a [FrostedLegend]: a dot in its [hue] with a [name], and perhaps
/// an [amount] and a [share].
///
/// ```dart
/// FrostedLegendEntry('Emergency fund', hue: t.hues.azure, amount: 20860)
/// ```
class FrostedLegendEntry extends StatelessWidget {
  /// An entry with a [name].
  const FrostedLegendEntry(
    this.name, {
    required this.hue,
    this.amount,
    this.share,
    this.part = false,
    this.current = false,
    this.style,
    super.key,
  });

  /// The name.
  final String name;

  /// The colour.
  final FrostedHue hue;

  /// The amount.
  final num? amount;

  /// The share of the whole, as a percentage.
  final int? share;

  /// Whether the dot is pale.
  final bool part;

  /// Whether it is the entry that the page is about, which has darker text.
  final bool current;

  String _words(BuildContext context) => [
    name,
    if (share case final share?)
      RawWidgetsLocalizations.of(context).formatPercent(share / 100),
    if (amount != null) frostedAmountText(context, amount!),
  ].join(', ');

  /// Its style, over [FrostedComponentThemes.charts], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.charts],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final style = _LegendScope.of(context);
    final allocationRows =
        style == FrostedLegendVariant.allocation &&
        FrostedBreakpoints.isWide(context);
    final Widget entry;
    if (style == FrostedLegendVariant.rows || allocationRows) {
      final words = allocationRows
          ? t.textTheme.labelSmall
                .at(_allocationName)
                .line(_allocationName * 1.2)
                .c(t.colorScheme.textPrimary)
          // .part { font: 400 14px/1.3 }: an 18.2 line, the row's height.
          : current
          ? t.textTheme.bodyMedium.medium
                .c(t.colorScheme.textPrimary)
                .line(_partLine)
          : t.textTheme.bodyMedium
                .c(t.colorScheme.textSecondary)
                .line(_partLine);
      // `.part { gap: 10px }`; an allocation's row is `.lg`'s grid, its
      // columns 8 apart (`.lg { column-gap: 8px }`: at 10 its names stood 2
      // right).
      entry = Row(
        spacing: allocationRows
            ? FrostedChromeMetrics.legendSwatchGap
            : FrostedChromeMetrics.partGap,
        children: [
          FrostedSwatch(hue, part: part),
          Expanded(
            child: RawWholeLetters(
              child: Text(
                name,
                style: words,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (share case final share?)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: FrostedChromeMetrics.partShareGap,
              ),
              child: Text(
                RawWidgetsLocalizations.of(context).formatPercent(share / 100),
                style: t.textTheme.labelMedium,
              ),
            ),
          if (amount != null)
            FrostedAmount(
              amount!,
              signed: false,
              size: allocationRows
                  ? FrostedAmountSize.regular
                  : FrostedAmountSize.small,
              color: t.colorScheme.textPrimary,
            ),
        ],
      );
    } else {
      final nameStyle = t.textTheme.labelSmall
          .c(t.colorScheme.textSecondary)
          .line(14.4);
      // As wide as its words: the three-across legend spreads entries by
      // their own widths; a column of the grid gives a tight width anyway.
      entry = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FrostedChromeMetrics.legendSwatchGap,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: (14.4 - FrostedChromeMetrics.swatch) / 2,
            ),
            child: FrostedSwatch(hue, part: part),
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedChromeMetrics.legendLineGap,
              children: [
                RawWholeLetters(
                  child: Text(
                    name,
                    style: nameStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (amount != null)
                  FrostedAmount(
                    amount!,
                    signed: false,
                    textAlign: TextAlign.start,
                  ),
              ],
            ),
          ),
        ],
      );
    }
    return Semantics(
      label: _words(context),
      excludeSemantics: true,
      child: entry,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('name', name))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(DiagnosticsProperty<num>('amount', amount, defaultValue: null))
      ..add(IntProperty('share', share, defaultValue: null))
      ..add(FlagProperty('part', value: part, ifTrue: 'part'))
      ..add(FlagProperty('current', value: current, ifTrue: 'current'));
  }
}

/// The legend of a [FrostedTrack], with the colour, the name and the amount of
/// each segment.
///
/// ```dart
/// FrostedLegend(variant: FrostedLegendVariant.threeColumns, children: [FrostedLegendEntry('Emergency fund', hue: t.hues.azure, amount: 20860)])
/// ```
class FrostedLegend extends StatelessWidget {
  /// A legend with entries.
  const FrostedLegend({
    required this.children,
    this.variant = FrostedLegendVariant.columns,
    this.style,
    super.key,
  });

  /// The entries, in the order of the segments.
  final List<FrostedLegendEntry> children;

  /// The layout.
  final FrostedLegendVariant variant;

  /// Its style, over [FrostedComponentThemes.charts], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.charts],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final Widget body;
    switch (variant) {
      case FrostedLegendVariant.columns:
        final columns = <List<Widget>>[];
        for (var i = 0; i < children.length; i += _legendRows) {
          columns.add(
            children.sublist(i, math.min(i + _legendRows, children.length)),
          );
        }
        if (columns.length < 2) columns.add(const <Widget>[]);
        body = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: FrostedChromeMetrics.legendColumnGap,
          children: [
            for (final column in columns)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: FrostedChromeMetrics.legendRowGap,
                  children: column,
                ),
              ),
          ],
        );
      case FrostedLegendVariant.threeColumns:
        body = _three();
      case FrostedLegendVariant.allocation:
        if (!FrostedBreakpoints.isWide(context)) {
          body = _three();
        } else {
          final t = FrostedTheme.pageOf(context);
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // `.lg { padding: 10px 0 } .lg + .lg { border-top: 1px }`: the
              // rule is the lower row's own, over its 10 (a decoration
              // alone takes no room: every row stood 1 short).
              for (var i = 0; i < children.length; i++)
                Container(
                  decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : Border(
                            top: BorderSide(
                              color: t.colorScheme.border,
                              width: FrostedChromeMetrics.outline,
                            ),
                          ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: _allocationRowInset,
                  ),
                  child: children[i],
                ),
            ],
          );
        }
      case FrostedLegendVariant.rows:
        body = Padding(
          padding: const EdgeInsets.only(top: FrostedChromeMetrics.partsTop),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedChromeMetrics.partsGap,
            children: children,
          ),
        );
    }
    return _LegendScope(variant: variant, child: body);
  }

  /// The layout with three entries side by side, each as wide as its text.
  /// Entries that don't fit go to the next line.
  Widget _three() {
    final rows = <List<Widget>>[];
    for (var i = 0; i < children.length; i += _legendAcross) {
      rows.add(
        children.sublist(i, math.min(i + _legendAcross, children.length)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostedChromeMetrics.legendRowGap,
      children: [
        for (final row in rows)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: FrostedChromeMetrics.legendColumnGap,
            runSpacing: FrostedChromeMetrics.legendRowGap,
            children: row,
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedLegendEntry>('children', children))
      ..add(
        EnumProperty<FrostedLegendVariant>(
          'variant',
          variant,
          defaultValue: FrostedLegendVariant.columns,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Bars, tubes and meters
// ---------------------------------------------------------------------------

/// The kinds of [FrostedBar].
enum FrostedBarVariant {
  /// 6 high.
  bar,

  /// 4 high.
  thin,

  /// 8 high, on glass.
  tube,

  /// 12 high, on glass.
  tubeLarge;

  double get _height => switch (this) {
    FrostedBarVariant.bar => FrostedChromeMetrics.bar,
    FrostedBarVariant.thin => FrostedChromeMetrics.barThin,
    FrostedBarVariant.tube => FrostedChromeMetrics.tube,
    FrostedBarVariant.tubeLarge => FrostedChromeMetrics.tubeLarge,
  };

  bool get _glass =>
      this == FrostedBarVariant.tube || this == FrostedBarVariant.tubeLarge;
}

/// A bar for a share of a whole, as for a goal. A [tick] marks a value, and
/// there can be a label at each end.
///
/// ```dart
/// FrostedBar(0.71, hue: t.hues.sunset)
/// ```
class FrostedBar extends StatelessWidget {
  /// A bar filled to [fraction].
  const FrostedBar(
    this.fraction, {
    required this.hue,
    this.variant = FrostedBarVariant.tube,
    this.tick,
    this.scaleStart,
    this.scaleEnd,
    this.dimmed = false,
    this.label,
    this.style,
    super.key,
  }) : assert(fraction >= 0, 'A bar\'s fill is not negative.');

  /// How much is filled, from 0 to 1.
  final double fraction;

  /// The colour.
  final FrostedHue hue;

  /// The kind of bar.
  final FrostedBarVariant variant;

  /// Where the mark is, from 0 to 1; null for none.
  final double? tick;

  /// The label at the start, below the bar.
  final String? scaleStart;

  /// The label at the end, below the bar.
  final String? scaleEnd;

  /// Whether it is pale, as for a frozen card.
  final bool dimmed;

  /// What a screen reader reads; null reads the percentage.
  final String? label;

  /// Its style, over [FrostedComponentThemes.meter], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final f = fraction.clamp(0.0, 1.0);
    final height = variant._height;
    const reach =
        (FrostedChromeMetrics.tubeTickHeight - FrostedChromeMetrics.tubeLarge) /
        2;
    final full = BorderRadius.circular(FrostedCorners.rFull);
    final track = DecoratedBox(
      decoration: RawBoxDecoration(
        color: variant._glass ? t.glass.track : t.glass.tint,
        borderRadius: full,
        boxShadow: variant._glass
            ? [
                BoxShadow(
                  color: t.sheens.tubeRing,
                  spreadRadius: FrostedChromeMetrics.outline,
                ),
              ]
            : null,
      ),
    );
    final fill = FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: f,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: full,
        gradients: [
          hue.band,
          if (variant._glass) _topSheen(t.sheens.tubeSheen, 0.6),
        ],
        sheen: variant._glass ? t.sheens.tubeLight : null,
      ),
    );
    Widget bar = LayoutBuilder(
      builder: (context, constraints) {
        final width = _widthOf(constraints);
        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: track),
              Positioned.fill(child: fill),
              if (tick != null)
                PositionedDirectional(
                  start:
                      width * tick!.clamp(0.0, 1.0) -
                      FrostedChromeMetrics.paceTick / 2,
                  top: -reach,
                  bottom: -reach,
                  child: const FrostedPaceTick(),
                ),
            ],
          ),
        );
      },
    );
    if (scaleStart != null || scaleEnd != null) {
      final caption = t.textTheme.labelMedium.line(
        FrostedChromeMetrics.overBarScale,
      );
      bar = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FrostedChromeMetrics.overBarScaleGap,
        children: [
          bar,
          SizedBox(
            // Grown with large text: a 14 row cut 200% words in half.
            height: frostedGrownHeight(
              context,
              FrostedChromeMetrics.overBarScale,
              caption,
            ),
            child: Stack(
              children: [
                if (scaleStart != null)
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    child: _line(scaleStart!, caption),
                  ),
                if (scaleEnd != null)
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    child: _line(scaleEnd!, caption),
                  ),
              ],
            ),
          ),
        ],
      );
    }
    if (dimmed) {
      bar = Opacity(opacity: _limitOffOpacity, child: bar);
    }
    return Semantics(
      label: label ?? RawWidgetsLocalizations.of(context).formatPercent(f),
      excludeSemantics: true,
      child: bar,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('fraction', fraction))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(
        EnumProperty<FrostedBarVariant>(
          'variant',
          variant,
          defaultValue: FrostedBarVariant.tube,
        ),
      )
      ..add(DoubleProperty('tick', tick, defaultValue: null))
      ..add(StringProperty('scaleStart', scaleStart, defaultValue: null))
      ..add(StringProperty('scaleEnd', scaleEnd, defaultValue: null))
      ..add(FlagProperty('dimmed', value: dimmed, ifTrue: 'dimmed'))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// The heights of a [FrostedMeter].
enum FrostedMeterSize {
  /// 4 high.
  regular,

  /// 3 high, for a small panel.
  small,
}

/// A thin bar at the bottom of a panel, for how much of a budget is spent. When
/// it is [over], what is above the budget is red.
///
/// ```dart
/// FrostedMeter(0.92, hue: t.hues.orchid)
/// ```
class FrostedMeter extends StatelessWidget {
  /// A meter filled to [fraction].
  const FrostedMeter(
    this.fraction, {
    required this.hue,
    this.over = false,
    this.size = FrostedMeterSize.regular,
    this.label,
    this.style,
    super.key,
  }) : assert(fraction >= 0, 'A meter\'s fill is not negative.');

  /// How much is filled, from 0 to 1. When it is [over], the budget divided by
  /// what was spent.
  final double fraction;

  /// The colour.
  final FrostedHue hue;

  /// Whether more than the budget was spent.
  final bool over;

  /// Its height.
  final FrostedMeterSize size;

  /// What a screen reader reads; null reads the percentage.
  final String? label;

  /// Its style, over [FrostedComponentThemes.meter], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final f = fraction.clamp(0.0, 1.0);
    final height = size == FrostedMeterSize.small
        ? FrostedChromeMetrics.meterSmall
        : FrostedChromeMetrics.meter;
    const full = Radius.circular(FrostedCorners.rFull);
    final Widget meter;
    if (over) {
      meter = LayoutBuilder(
        builder: (context, constraints) {
          final width = _widthOf(constraints);
          final room = math.max(0.0, width - FrostedChromeMetrics.meterGap);
          return SizedBox(
            width: width,
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: room * f,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: hue.band,
                      borderRadius: const BorderRadiusDirectional.horizontal(
                        start: full,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: FrostedChromeMetrics.meterGap),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.colorScheme.over,
                      borderRadius: const BorderRadiusDirectional.horizontal(
                        end: full,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } else {
      meter = SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.colorScheme.meterTrack,
            borderRadius: BorderRadius.circular(FrostedCorners.rFull),
          ),
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: f,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: hue.band,
                borderRadius: BorderRadius.circular(FrostedCorners.rFull),
              ),
            ),
          ),
        ),
      );
    }
    return Semantics(
      label:
          label ??
          (over
              ? FrostedLocalizations.of(context).overBudget
              : RawWidgetsLocalizations.of(context).formatPercent(f)),
      excludeSemantics: true,
      // Its height is known before its width is: a row as high as its highest
      // child asks for it.
      child: SizedBox(height: height, child: meter),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('fraction', fraction))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(FlagProperty('over', value: over, ifTrue: 'over'))
      ..add(
        EnumProperty<FrostedMeterSize>(
          'size',
          size,
          defaultValue: FrostedMeterSize.regular,
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Compare and merchant bars
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// In against out, the split
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// The statement timeline, the visit strip, the due line
// ---------------------------------------------------------------------------

/// A line from the last due date to the next, with a dot and a text at each
/// end.
///
/// ```dart
/// FrostedDueLine(hue: t.hues.periwinkle, start: Text('Paid Oct 1'), end: Text('Next due Nov 1'))
/// ```
class FrostedDueLine extends StatelessWidget {
  /// A line with two due dates.
  const FrostedDueLine({
    required this.hue,
    required this.start,
    required this.end,
    this.color,
    this.style,
    super.key,
  });

  /// The colour of the dots.
  final FrostedHue hue;

  /// The text below the first dot.
  final Widget start;

  /// The text below the second dot.
  final Widget end;

  /// The colour of the line and the text; null uses the text colour around it,
  /// or that of the hue.
  final Color? color;

  /// Its style, over [FrostedComponentThemes.meter], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.meter],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final color =
        this.color ??
        DefaultTextStyle.of(context).style.color ??
        hue.foreground;
    final words = t.textTheme.labelSmall
        .line(15)
        .c(frostedPaneQuiet(hue, color: color, note: true));
    const bead = FrostedChromeMetrics.dueBead;
    return Semantics(
      label: [?frostedPlainText(start), ?frostedPlainText(end)].join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FrostedChromeMetrics.paneFooterGap,
        children: [
          SizedBox(
            height: FrostedChromeMetrics.dueLine,
            child: Stack(
              children: [
                PositionedDirectional(
                  start: FrostedChromeMetrics.dueInset,
                  end: FrostedChromeMetrics.dueInset,
                  top:
                      (FrostedChromeMetrics.dueLine -
                          FrostedChromeMetrics.outline) /
                      2,
                  height: FrostedChromeMetrics.outline,
                  child: ColoredBox(
                    color: color.withValues(alpha: color.a * _dueRuleOpacity),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: bead,
                      height: bead,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: hue.dot,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: bead,
                      height: bead,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: t.sheens.arriveRing,
                          border: Border.all(color: hue.a, width: _dueBeadRing),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: FrostedChromeMetrics.dueLabelGap,
            children: [
              Flexible(child: _lineOf(context, start, words)),
              Flexible(
                child: _lineOf(context, end, words, align: TextAlign.end),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(DiagnosticsProperty<Widget>('start', start))
      ..add(DiagnosticsProperty<Widget>('end', end))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Balance changes
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// The route beam, the done mark
// ---------------------------------------------------------------------------

/// A check mark with coloured rings, for the end of a task such as a transfer.
///
/// ```dart
/// FrostedDoneMark()
/// ```
class FrostedDoneMark extends StatelessWidget {
  /// A check mark with coloured rings.
  const FrostedDoneMark({
    this.glyph = const FrostedGlyph(RawGlyph.check),
    this.label,
    this.style,
    super.key,
  });

  /// The icon in the middle.
  final Widget glyph;

  /// What a screen reader reads; null reads "Done".
  final String? label;

  /// Its style, over [FrostedComponentThemes.mark], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final label = this.label ?? FrostedSharedLocalizations.of(context).done;
    final t = FrostedTheme.pageOf(context);
    const art = FrostedChromeMetrics.doneArt;
    const pull =
        FrostedChromeMetrics.doneArtPullTop +
        FrostedChromeMetrics.doneArtPullBottom;
    // The art stands 200 tall but takes 16 less in the column: its top 12
    // above the box and its foot 4 below.
    const alignY =
        (-FrostedChromeMetrics.doneArtPullTop * 2) / (art - pull - art) - 1;
    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        height: art - pull,
        child: OverflowBox(
          alignment: const Alignment(0, alignY),
          minHeight: art,
          maxHeight: art,
          minWidth: art,
          maxWidth: art,
          child: SizedBox(
            width: art,
            height: art,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const CustomPaint(painter: _DoneRings()),
                Center(
                  child: SizedBox(
                    width: FrostedChromeMetrics.doneCheck,
                    height: FrostedChromeMetrics.doneCheck,
                    child: DecoratedBox(
                      decoration: RawBoxDecoration(
                        shape: BoxShape.circle,
                        gradient: t.colorScheme.buttonFill,
                        boxShadow: [
                          BoxShadow(
                            color: t.sheens.halo,
                            spreadRadius: FrostedChromeMetrics.doneCheckRing,
                          ),
                          ...t.shadows.button,
                        ],
                      ),
                      child: Center(
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: FrostedChromeMetrics.doneCheckGlyph,
                            color: t.colorScheme.onButton,
                          ),
                          child: glyph,
                        ),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<Widget>(
          'glyph',
          glyph,
          defaultValue: const FrostedGlyph(RawGlyph.check),
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// Draws the rings and the soft light behind them.
class _DoneRings extends CustomPainter {
  const _DoneRings();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _doneRingsBox;
    final centre = size.center(Offset.zero);
    final half = _doneRingsBox / 2 * scale;
    canvas.drawCircle(
      centre,
      half,
      Paint()
        ..shader = RawRadialGradient(
          colors: [_doneGlow, _doneGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: centre, radius: half)),
    );
    final shader =
        const RawLinearGradient(
          colors: _doneRingStops,
          stops: [0, 0.5, 1],
        ).createShader(
          Rect.fromLTWH(20 * scale, 20 * scale, 200 * scale, 200 * scale),
        );
    for (var i = 0; i < _doneRingRadii.length; i++) {
      canvas.drawCircle(
        centre,
        _doneRingRadii[i] * scale,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _doneRingStroke * scale
          ..shader = shader
          ..color = const Color(0xFF000000)
              .withValues(alpha: _doneRingOpacities[i]),
      );
    }
  }

  @override
  bool shouldRepaint(_DoneRings oldDelegate) => false;
}
