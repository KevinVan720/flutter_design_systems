import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import '../theme/fonts.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';
import 'entries.dart' show FocusWithin;
import 'readout.dart';
import 'status.dart';

/// A key of the keyboard in text, as "Ctrl" or "K".
///
/// ```dart
/// Row(
///   mainAxisSize: MainAxisSize.min,
///   children: const [
///     StreamlineKbd('Ctrl'),
///     SizedBox(width: 4),
///     StreamlineKbd('K'),
///   ],
/// )
/// ```
///
/// {@category Display}
class StreamlineKbd extends StatelessWidget {
  /// A key with [label].
  const StreamlineKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// The label, shown as given.
  final String label;

  /// The name for a screen reader, as "Control"; null uses [label].
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.kbdStyle]. Uses `backgroundColor`,
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).kbdStyle],
    _build,
    ground: DressedGround.cast,
  );

  Widget _build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final m = Metal.of(context);
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: StreamlinePaint(
        painter: _Cap(m),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 3, 8, 5),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              // The text font has no command key: drawn, it stands in line
              // with the letters on the other caps.
              child: label == '\u2318'
                  ? StreamlineIcon(
                      StreamlineIcons.command,
                      size: 14,
                      color: theme.colors.onNeutral,
                    )
                  : Text(
                      label,
                      maxLines: 1,
                      style: theme.textTheme.small.copyWith(
                        color: theme.colors.onNeutral,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.2,
                        shadows: const [
                          Shadow(
                            offset: Offset(0, 0.8),
                            color: Color(0x80FFFFFF),
                          ),
                        ],
                      ),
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
    properties.add(StringProperty('label', label));
  }
}

class _Cap extends CustomPainter {
  _Cap(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final face = m.seat(c, rr(Offset.zero & s, m.corner(6)));
    m.catalin(c, face, m.neutral, PV.rest);
  }

  @override
  bool shouldRepaint(_Cap old) => old.m != m;
}

/// Whether the number of a [StreamlineStat] went up, went down or stayed.
typedef StreamlineStatTrend = RawStatTrend;

/// Shows the numbers of several stats side by side in one size, the one that
/// suits the longest.
///
/// ```dart
/// StreamlineStatGroup(
///   child: Row(
///     children: [Expanded(child: hours), Expanded(child: visits)],
///   ),
/// )
/// ```
///
/// {@category Display}
typedef StreamlineStatGroup = RawStatGroup;

/// A number that matters, with its label above it and, below it, how much it
/// changed and a small line of its past values.
///
/// Put stats that stand side by side in a [StreamlineStatGroup], so that their
/// numbers have the same size.
///
/// ```dart
/// StreamlineStat(
///   label: 'On time',
///   value: '94%',
///   change: '3%',
///   trend: StreamlineStatTrend.up,
///   comparison: 'vs last week',
/// )
/// ```
///
/// {@category Display}
class StreamlineStat extends StatelessWidget {
  /// A stat with [value] and [label].
  const StreamlineStat({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.footnote,
    this.history,
    this.historySummary,
    this.style,
  });

  /// The label.
  final String label;

  /// The number, as text.
  final String value;

  /// How much it changed, as text without a sign.
  final String? change;

  /// Whether it went up, went down or stayed.
  final StreamlineStatTrend? trend;

  /// Whether a rise is good, as for seats sold, or bad, as for minutes late.
  final bool increaseIsPositive;

  /// What the change is compared with, as "vs last week".
  final String? comparison;

  /// A note below it.
  final String? footnote;

  /// The past values, the oldest first, drawn as a line below it.
  final List<double>? history;

  /// What the line shows, for a screen reader.
  final String? historySummary;

  /// Its style, over [StreamlineThemeData.statStyle]. Uses `foregroundColor`,
  /// `textStyle` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, StreamlineTheme.of(context).statStyle], _build);

  Widget _build(BuildContext context) => RawStat(
    label: label,
    value: value,
    change: change,
    trend: trend,
    increaseIsPositive: increaseIsPositive,
    comparison: comparison,
    footnote: footnote,
    history: history,
    historySummary: historySummary,
    builder: (context, s) {
      final theme = StreamlineTheme.of(context);
      final c = theme.colors;
      final ink = switch (s.sentiment) {
        RawStatSentiment.positive => toneColors(c, StreamlineTone.success).ink,
        RawStatSentiment.negative => toneColors(c, StreamlineTone.danger).ink,
        RawStatSentiment.neutral => c.inkSoft,
      };
      final moved = s.signedChange;
      final small = theme.textTheme.small.copyWith(color: c.inkSoft);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            theme.textTheme.caps(s.label, Localizations.maybeLocaleOf(context)),
            semanticsLabel: s.label,
            style: theme.textTheme.overline.copyWith(color: c.inkSoft),
          ),
          const SizedBox(height: 6),
          StreamlineReadout(
            padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
            // A figure too wide for its tile steps down to fit, in a window
            // as high as its neighbours'.
            child: SizedBox(
              height: legendHeight(
                context,
                [s.value],
                theme.textTheme.display,
                double.infinity,
              ),
              child: RawStatValue(
                fit: true,
                child: Text.rich(
                  TextSpan(
                    children: [
                      for (final p in s.valueParts)
                        TextSpan(
                          text: p.text,
                          style: p.isUnit
                              ? TextStyle(
                                  fontSize: theme.textTheme.heading.fontSize,
                                )
                              : null,
                        ),
                    ],
                  ),
                  maxLines: 1,
                ),
              ),
            ),
          ),
          if (moved != null || s.comparison != null) ...[
            const SizedBox(height: 6),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                if (moved != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (s.trend != null && s.trend != RawStatTrend.flat)
                        StreamlineIcon(
                          s.trend == RawStatTrend.up
                              ? StreamlineIcons.arrowUp
                              : StreamlineIcons.arrowDown,
                          size: 14,
                          color: ink,
                        ),
                      // A hair apart: the arrow points at the figure, it is
                      // not its first letter.
                      if (s.trend != null && s.trend != RawStatTrend.flat)
                        const Gap(3),
                      Text(
                        moved,
                        style: theme.textTheme.small.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                if (s.comparison != null) Text(s.comparison!, style: small),
              ],
            ),
          ],
          if (s.history.length > 1) ...[
            const SizedBox(height: 8),
            // The figure already says it; the trace is for the eye.
            ExcludeSemantics(
              child: SizedBox(
                height: 28,
                width: double.infinity,
                child: StreamlinePaint(painter: _Trace(s.history, c.inkSoft)),
              ),
            ),
          ],
          if (s.footnote != null) ...[
            const SizedBox(height: 6),
            Text(s.footnote!, style: small),
          ],
        ],
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(EnumProperty('trend', trend));
  }
}

/// The line of the past [values], with a dot at the last.
class _Trace extends CustomPainter {
  _Trace(this.values, this.ink);

  final List<double> values;
  final Color ink;

  @override
  void paint(Canvas c, Size s) {
    var lo = values.first, hi = values.first;
    for (final v in values) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    Offset at(int i) => Offset(
      2 + (s.width - 4) * i / (values.length - 1),
      s.height - 3 - (s.height - 6) * (values[i] - lo) / span,
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    c
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = ink,
      )
      ..disc(at(values.length - 1), 2.6, Ink(ink));
  }

  @override
  bool shouldRepaint(_Trace old) =>
      !listEquals(old.values, values) || old.ink != ink;
}

// Initials on a plate [size] across.
TextStyle _avatarLetters(
  StreamlineThemeData theme,
  double size,
  String letters,
) => streamlineScriptStyle(
  theme.textTheme.legend.copyWith(
    fontSize: size * 0.34,
    letterSpacing: size * 0.02,
  ),
  letters,
);

/// A person's picture or initials, round in a chrome ring. With initials it
/// grows with the user's text size, up to 1.6 times; with a picture it keeps
/// [size].
///
/// ```dart
/// const StreamlineAvatar(initials: 'AL', semanticLabel: 'Ada Lund')
/// ```
///
/// {@category Display}
class StreamlineAvatar extends StatelessWidget {
  /// An avatar with [initials] or with a picture as its [child].
  const StreamlineAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 40,
    this.semanticLabel,
    this.style,
  }) : assert(initials != null || child != null);

  /// One or two letters, shown when there is no [child].
  final String? initials;

  /// The picture, usually an [Image], cut to a circle.
  final Widget? child;

  /// The width and height.
  final double size;

  /// The person's name, for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.avatarStyle]. Uses `backgroundColor`,
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).avatarStyle],
    _build,
    ground: DressedGround.cast,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final picture = child;
    final Widget face;
    final double d;
    if (picture != null) {
      d = size;
      final rim = math.max(2.0, size * 0.065);
      face = StreamlinePaint(
        painter: _Rim(m, rim),
        foregroundPainter: _Glass(m, rim),
        child: Padding(
          padding: EdgeInsets.all(m.rim(rim)),
          child: ClipOval(
            child: SizedBox.expand(child: AppContent(child: picture)),
          ),
        ),
      );
    } else {
      final text = MediaQuery.textScalerOf(context).scale(size) / size;
      d = size * math.min(text, 1.6);
      final letters = initials ?? '';
      face = StreamlinePaint(
        painter: _BadgePainter(m),
        child: Center(
          child: Text(
            letters,
            maxLines: 1,
            textScaler: TextScaler.noScaling,
            style: _avatarLetters(
              theme,
              d,
              letters,
              // The plate is cream enamel in light and dark mode.
            ).copyWith(color: theme.colors.onNeutral),
          ),
        ),
      );
    }
    return Semantics(
      label: semanticLabel,
      image: picture != null,
      excludeSemantics: semanticLabel != null,
      child: SizedBox.square(dimension: d, child: face),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 40));
  }
}

class _BadgePainter extends CustomPainter {
  _BadgePainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final face = m.bezel(c, stadium(Offset.zero & s), 2.6, shadow: 0.6);
    c.rrect(
      face,
      radial(face.center - Offset(0, face.height * 0.25), face.width * 0.8, [
        lighten(m.colors.cream, m.night ? 0.1 : 0.35),
        m.colors.cream,
      ]),
    );
    innerShadowAll(c, face, 1.6, const Color(0x40000000), dy: 0.8);
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.m != m;
}

class _Rim extends CustomPainter {
  _Rim(this.m, this.rim);

  final Metal m;
  final double rim;

  @override
  void paint(Canvas c, Size s) {
    final face = m.bezel(c, stadium(Offset.zero & s), rim, shadow: 0.6);
    c.rrect(face, Ink(m.colors.dial));
  }

  @override
  bool shouldRepaint(_Rim old) => old.m != m || old.rim != rim;
}

/// The glass over a picture.
class _Glass extends CustomPainter {
  _Glass(this.m, this.rim);

  final Metal m;
  final double rim;

  @override
  void paint(Canvas c, Size s) {
    final face = stadium(Offset.zero & s).deflate(m.rim(rim));
    innerShadowAll(
      c,
      face,
      math.max(1.6, rim * 0.8),
      Color.fromRGBO(0, 0, 0, m.night ? 0.6 : 0.28),
      dy: 1,
    );
    final sky = Rect.fromLTWH(
      face.left + face.width * 0.2,
      face.top + 1.5,
      face.width * 0.6,
      face.height * 0.28,
    );
    c.sheen(sky, m.night ? const Color(0x1AFFFFFF) : const Color(0x47FFFFFF));
  }

  @override
  bool shouldRepaint(_Glass old) => old.m != m || old.rim != rim;
}

/// A row of [StreamlineAvatar]s that overlap, the first on top. After [max] of
/// them one more shows how many are left.
///
/// ```dart
/// const StreamlineAvatarGroup(
///   max: 3,
///   children: [
///     StreamlineAvatar(initials: 'AL'),
///     StreamlineAvatar(initials: 'BK'),
///     StreamlineAvatar(initials: 'CM'),
///     StreamlineAvatar(initials: 'DN'),
///   ],
/// )
/// ```
///
/// {@category Display}
class StreamlineAvatarGroup extends StatelessWidget {
  /// A row of [children].
  const StreamlineAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.size = 40,
    this.overlap = 8,
    this.semanticLabel,
  });

  /// The avatars, each [size] across.
  final List<Widget> children;

  /// How many it shows before the count of the rest; null shows all.
  final int? max;

  /// The width of each avatar.
  final double size;

  /// How far each covers the next.
  final double overlap;

  /// The names for a screen reader, as "Ada, Ben and 2 more".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cap = max;
    final shown = cap == null ? children : children.take(cap).toList();
    final rest = children.length - shown.length;
    final discs = [
      ...shown,
      // The count reads "+2" right to left too (the mark keeps it left to
      // right).
      if (rest > 0)
        StreamlineAvatar(
          initials:
              '\u200E+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
          size: size,
        ),
    ];
    final theme = StreamlineTheme.of(context);
    // The porthole on top ends short of the letters of the one under it.
    final step = avatarGroupStep(
      context,
      step: size - overlap,
      size: size,
      ring: 0,
      initials: [
        for (final disc in discs.skip(1))
          if (disc case StreamlineAvatar(child: null, :final initials?))
            (
              initials,
              _avatarLetters(theme, disc.size, initials).merge(
                RawStyleOf([disc.style, theme.avatarStyle], const {}).textStyle,
              ),
            ),
      ],
    );
    // Every porthole keeps [size], so they lie evenly over each other; the
    // group's label carries the names.
    return Semantics(
      container: true,
      label: semanticLabel,
      child: MediaQuery.withNoTextScaling(
        child: SizedBox(
          height: size,
          width: size + step * (discs.length - 1),
          child: Stack(
            children: [
              // Drawn last to first: the first porthole lies on top.
              for (var i = discs.length - 1; i >= 0; i--)
                PositionedDirectional(
                  start: step * i,
                  top: 0,
                  width: size,
                  height: size,
                  child: discs[i],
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
      ..add(IntProperty('children', children.length))
      ..add(IntProperty('max', max));
  }
}

/// One line of a [StreamlineDescriptionList].
@immutable
class StreamlineDescription {
  /// [details] for [term].
  const StreamlineDescription(this.term, this.details);

  /// The name of the line, as "Departs".
  final String term;

  /// What it says, usually a [Text].
  final Widget details;
}

/// A list of facts, each with its name at the start and the details beside it.
/// In a narrow space or with large text the details go below the name.
///
/// ```dart
/// const StreamlineDescriptionList(
///   items: [
///     StreamlineDescription('Departs', Text('Fenwick, 08:40')),
///     StreamlineDescription('Arrives', Text('Dorley, 11:05')),
///   ],
/// )
/// ```
///
/// {@category Display}
class StreamlineDescriptionList extends StatelessWidget {
  /// A list of [items].
  const StreamlineDescriptionList({
    super.key,
    required this.items,
    this.stacked,
    this.termFlex = 2,
    this.detailsFlex = 3,
    this.style,
  });

  /// The lines.
  final List<StreamlineDescription> items;

  /// Whether the details stand below their name; null does so in less than 360
  /// width and with large text.
  final bool? stacked;

  /// The names' share of the width, when side by side.
  final int termFlex;

  /// The details' share of the width, when side by side.
  final int detailsFlex;

  /// Its style, over [StreamlineThemeData.descriptionListStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).descriptionListStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    final termStyle = theme.textTheme.small.copyWith(
      color: c.inkSoft,
      fontWeight: FontWeight.w600,
    );
    final detailStyle = theme.textTheme.body.copyWith(color: c.ink);
    return LayoutBuilder(
      builder: (context, constraints) {
        final big = MediaQuery.textScalerOf(context).scale(10) > 15;
        final under =
            stacked ??
            (big ||
                (constraints.hasBoundedWidth && constraints.maxWidth < 360));
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                child: MergeSemantics(
                  child: under
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.term, style: termStyle),
                            const SizedBox(height: 2),
                            DefaultTextStyle.merge(
                              style: detailStyle,
                              child: AppContent.orWords(item.details),
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              flex: termFlex,
                              child: Text(item.term, style: termStyle),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: detailsFlex,
                              child: DefaultTextStyle.merge(
                                style: detailStyle,
                                child: AppContent.orWords(item.details),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('stacked', value: stacked, ifTrue: 'stacked'));
  }
}

/// A row of small lights that shows which page is open. With [onPageChanged] a
/// press on one opens its page.
///
/// ```dart
/// StreamlinePageDots(
///   pageCount: 4,
///   page: page,
///   onPageChanged: (i) => setState(() => page = i),
/// )
/// ```
///
/// {@category Navigation}
class StreamlinePageDots extends StatelessWidget {
  /// Dots for [pageCount] pages, of which [page] is open.
  const StreamlinePageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.pageLabel,
    this.style,
  });

  /// The number of pages.
  final int pageCount;

  /// The index of the open page.
  final int page;

  /// Called with the index of the pressed page; null only shows the dots.
  final ValueChanged<int>? onPageChanged;

  /// The name of a page for a screen reader; null says "Slide 2 of 4" in the
  /// user's language.
  final String Function(int index, int count)? pageLabel;

  /// The space for each dot, wide enough for a finger.
  static const double _cell = 24;

  /// Its style, over [StreamlineThemeData.pageDotsStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).pageDotsStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    String label(int i) =>
        pageLabel?.call(i, pageCount) ?? words.carouselSlideLabel(i, pageCount);
    final tap = onPageChanged;
    // Where the lamps take a tap, a cell is at least the reach a finger or a
    // pointer needs; the lamps stay as drawn, spaced to their cells.
    final reach = tap == null ? Size.zero : RawTapTargets.of(context).sizeOn();
    return Semantics(
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < pageCount; i++)
            SizedBox(
              width: math.max(_cell, reach.width),
              height: math.max(_cell + 4, reach.height),
              child: tap == null
                  ? Semantics(
                      label: label(i),
                      selected: i == page,
                      child: _PageLamp(current: i == page, states: const {}),
                    )
                  : RawButton(
                      onPressed: () => tap(i),
                      semanticLabel: label(i),
                      semanticSelected: i == page,
                      builder: (context, states, _) =>
                          _PageLamp(current: i == page, states: states),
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
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page));
  }
}

class _PageLamp extends StatelessWidget {
  const _PageLamp({required this.current, required this.states});

  final bool current;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return MetalPart(
      states: states,
      on: current ? 1 : 0,
      onDuration: const Duration(milliseconds: 180),
      offDuration: const Duration(milliseconds: 260),
      onCurve: Curves.easeOutCubic,
      paint: (c, s, v) {
        final o = s.center(Offset.zero);
        m
          ..pool(c, rr((Offset.zero & s).deflate(1), m.corner(8)), v.focus)
          ..jewel(c, o, 4, math.max(v.on, 0.4 * v.press).clamp(0.0, 1.0))
          // The reflection on the lamp's chrome bezel and its glass.
          ..streak(
            c,
            RRect.fromRectAndRadius(
              Rect.fromCircle(center: o, radius: 6),
              const Radius.circular(6),
            ),
            v,
          );
      },
    );
  }
}

/// A rating: a row of [count] lights, on up to [value]. With [allowHalf] one
/// can be half on. A mouse over it shows faintly what a press would set, and
/// the arrow keys change it.
///
/// ```dart
/// StreamlineRating(
///   value: stars,
///   onChanged: (v) => setState(() => stars = v),
///   semanticLabel: 'Your rating',
/// )
/// ```
///
/// {@category Inputs}
class StreamlineRating extends StatelessWidget {
  /// A rating with [value].
  const StreamlineRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 28,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The rating, from 0 to [count].
  final double value;

  /// Called with the new rating; null disables it.
  final ValueChanged<double>? onChanged;

  /// The number of lights.
  final int count;

  /// Whether halves can be set.
  final bool allowHalf;

  /// Whether it only shows a rating, without focus or input.
  final bool readOnly;

  /// The width and height of each light.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [StreamlineThemeData.ratingStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).ratingStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final off = onChanged == null && !readOnly;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return FocusWithin(
      builder: (context, focused) => RawRating(
        value: value,
        onChanged: onChanged,
        itemCount: count,
        allowHalf: allowHalf,
        readOnly: readOnly,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        autofocus: autofocus,
        layoutBuilder: (context, items) {
          final row = Row(mainAxisSize: MainAxisSize.min, children: items);
          if (readOnly) return row;
          // Keyboard focus: the copper lamp under the row of jewels.
          return TweenAnimationBuilder<double>(
            tween: Tween(end: focused ? 1 : 0),
            duration: const Duration(milliseconds: 120),
            builder: (context, f, child) =>
                StreamlinePaint(painter: _RatingPool(m, f), child: child),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: row,
            ),
          );
        },
        itemBuilder: (context, item) {
          final target = item.fill <= 0
              ? 0.0
              : (item.isPreview ? 0.5 : 1.0) * (off ? 0.5 : 1);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: target),
              duration: const Duration(milliseconds: 120),
              builder: (context, lit, _) => StreamlinePaint(
                size: Size.square(size),
                painter: _RatingLamp(
                  m,
                  lit: lit,
                  half: item.fill > 0 && item.fill < 1,
                  rtl: rtl,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: 5))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'));
  }
}

class _RatingPool extends CustomPainter {
  _RatingPool(this.m, this.focus);

  final Metal m;
  final double focus;

  @override
  void paint(Canvas c, Size s) =>
      m.pool(c, rr(Offset.zero & s, s.height / 2), focus);

  @override
  bool shouldRepaint(_RatingPool old) => old.m != m || old.focus != focus;
}

class _RatingLamp extends CustomPainter {
  _RatingLamp(
    this.m, {
    required this.lit,
    required this.half,
    required this.rtl,
  });

  final Metal m;
  final double lit;
  final bool half;
  final bool rtl;

  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    final r = s.shortestSide * 0.3;
    final glass = m.colors.lamp;
    // Lamps side by side: each throws a little light, not a pool each.
    if (!half) {
      m.jewel(c, o, r, lit, color: glass, glow: 0.3);
      return;
    }
    // Half a score: the glass's start half lit, its end half dark, inside
    // the chrome ring.
    m.jewel(c, o, r, 0, color: glass);
    c
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r + 0.2)))
      ..clipRect(
        rtl
            ? Rect.fromLTRB(o.dx, 0, s.width, s.height)
            : Rect.fromLTRB(0, 0, o.dx, s.height),
      );
    m.jewel(c, o, r, lit, color: glass, glow: 0);
    c.restore();
  }

  @override
  bool shouldRepaint(_RatingLamp old) =>
      old.m != m || old.lit != lit || old.half != half || old.rtl != rtl;
}

/// Turns a [StreamlineCarousel] from outside. It is ui_core's
/// [RawCarouselController].
typedef StreamlineCarouselController = RawCarouselController;

/// A carousel, which shows one slide at a time. A swipe, the buttons below it
/// or the [StreamlinePageDots] between them turn it.
///
/// ```dart
/// StreamlineCarousel(
///   height: 220,
///   itemCount: rooms.length,
///   itemBuilder: (context, i) => Image.asset(rooms[i], fit: BoxFit.cover),
///   semanticLabel: 'Rooms',
/// )
/// ```
///
/// {@category Display}
class StreamlineCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides that [itemBuilder] builds.
  const StreamlineCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.initialPage = 0,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.height,
    this.style,
  });

  /// The number of slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Turns the slides from outside.
  final StreamlineCarouselController? controller;

  /// The index of the first slide shown.
  final int initialPage;

  /// How much of the width a slide takes. Below 1 the next one shows at the
  /// edge.
  final double viewportFraction;

  /// Whether the first slide follows the last.
  final bool loop;

  /// How often it turns by itself; null never does. It stops under a mouse,
  /// while it has the focus, and with Reduce Motion.
  final Duration? autoplayInterval;

  /// Called with the index of the new slide.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons and dots below it show.
  final bool showControls;

  /// The height of the slides; null takes the available height, or 240 where
  /// that is unlimited.
  final double? height;

  /// The width of the chrome edge.
  static const double _rim = 5;

  /// Its style, over [StreamlineThemeData.carouselStyle]. Uses `borderRadius`
  /// and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).carouselStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: (context, index) =>
          AppContent.builder(builder: (context) => itemBuilder(context, index)),
      controller: controller,
      initialPage: initialPage,
      viewportFraction: viewportFraction,
      loop: loop,
      autoplayInterval: autoplayInterval,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      slidePadding: EdgeInsets.symmetric(
        horizontal: viewportFraction < 1 ? 4 : 0,
      ),
      // The frame's window cuts the slides, with its own round corners.
      clipBehavior: Clip.none,
      layoutBuilder: (context, viewport, controls) => LayoutBuilder(
        builder: (context, box) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height:
                  height ??
                  (box.hasBoundedHeight
                      ? math.max(0, box.maxHeight - (showControls ? 52 : 0))
                      : 240),
              child: _Window(focused: controls.focused, child: viewport),
            ),
            if (showControls) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  StreamlineIconButton(
                    small: true,
                    onPressed: controls.previous,
                    semanticLabel: words.previousPageTooltip,
                    icon: const StreamlineIcon(StreamlineIcons.chevronStart),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: StreamlinePageDots(
                        pageCount: controls.count,
                        page: controls.page,
                        onPageChanged: controls.goToPage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  StreamlineIconButton(
                    small: true,
                    onPressed: controls.next,
                    semanticLabel: words.nextPageTooltip,
                    icon: const StreamlineIcon(StreamlineIcons.chevronEnd),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(DoubleProperty('viewportFraction', viewportFraction))
      ..add(FlagProperty('loop', value: loop, ifTrue: 'loop'));
  }
}

/// The edge round the slides, lit from below while it has the keyboard focus.
class _Window extends StatelessWidget {
  const _Window({required this.focused, required this.child});

  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, StreamlineCarousel);
    final r = m.theme.shapes.card;
    final inset = seated ? 1.4 : m.rim(StreamlineCarousel._rim);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: focused ? 1 : 0),
      duration: const Duration(milliseconds: 120),
      builder: (context, f, child) =>
          StreamlinePaint(painter: _WindowFrame(m, seated, r, f), child: child),
      child: Padding(
        padding: EdgeInsets.all(inset),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(math.max(0, r - inset)),
          child: child,
        ),
      ),
    );
  }
}

class _WindowFrame extends CustomPainter {
  _WindowFrame(this.m, this.seated, this.radius, this.focus);

  final Metal m;
  final bool seated;
  final double radius;
  final double focus;

  @override
  void paint(Canvas c, Size s) {
    final face = m.frame(
      c,
      rr(Offset.zero & s, radius),
      StreamlineCarousel._rim,
      seated,
      focus: focus,
    );
    c.rrect(face, Ink(m.colors.dial));
  }

  @override
  bool shouldRepaint(_WindowFrame old) =>
      old.m != m ||
      old.seated != seated ||
      old.radius != radius ||
      old.focus != focus;
}
