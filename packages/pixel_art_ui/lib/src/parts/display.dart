import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'containers.dart';
import 'focus.dart';
import 'kit.dart';
import 'localizations.dart';

/// A scroll view with a scroll bar that can be dragged.
///
/// The arrow keys, Page Up, Page Down, Home and End scroll it while it has the
/// focus.
///
/// ```dart
/// PixelScrollArea(
///   controller: scroll,
///   child: SingleChildScrollView(controller: scroll, child: const Text('Terms')),
/// )
/// ```
///
/// {@category Containers}
class PixelScrollArea extends StatelessWidget {
  /// A scroll bar for [child].
  const PixelScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = true,
    this.focusable = true,
    this.semanticLabel,
    this.style,
  });

  /// The controller of [child]. Give it the same one.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The direction it scrolls in.
  final Axis axis;

  /// Whether the bar is always shown, not only while it scrolls.
  final bool alwaysShown;

  /// Whether it can get the keyboard's focus.
  final bool focusable;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.scrollAreaStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.scrollAreaStyle];
    final relief = PixelStyleOf(layers, const {}).relief(theme.relief);
    return RawScrollArea(
      controller: controller,
      axis: axis,
      thickness: grid.art(6),
      minThumbLength: grid.art(10),
      visibility: alwaysShown
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      timeToFade: Duration.zero,
      focusable: focusable,
      semanticLabel: semanticLabel,
      step: grid.art(20),
      frameBuilder: (context, states, area) => PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        child: area,
      ),
      trackBuilder: (context, thumb) => PixelPaint(
        painter: (canvas) {
          if (!thumb.visible) return;
          canvas.well(colors: c, effects: relief, corner: PixelCorners.small);
        },
      ),
      thumbBuilder: (context, thumb) {
        final look = PixelStyleOf(layers, thumb.states);
        final ramp = look.ramp(c.key);
        final held =
            thumb.states.contains(WidgetState.pressed) ||
            thumb.states.contains(WidgetState.dragged);
        final hovered = thumb.states.contains(WidgetState.hovered);
        return PixelPaint(
          painter: (canvas) {
            if (!thumb.visible) return;
            final s = PixelShape.box(
              canvas.width,
              canvas.height,
              PixelCorners.small,
            );
            canvas.shape(
              s,
              held
                  ? ramp.shade
                  : (hovered
                        ? Color.lerp(ramp.face, ramp.light, 0.5)!
                        : ramp.face),
            );
            if (look.relief(theme.relief).bevels && !held) {
              final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
              canvas
                ..runs(light, ramp.light)
                ..runs(shade, ramp.shade);
            }
            canvas.runs(s.outline(), look.outline(ramp.edge));
          },
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

/// Two panes with a divider that can be dragged or moved with the arrow keys.
///
/// Enter on the divider hides the first pane, and shows it again.
///
/// ```dart
/// PixelSplitView(first: const Folders(), second: const Notes())
/// ```
///
/// {@category Containers}
class PixelSplitView extends StatefulWidget {
  /// Two panes, side by side or below each other.
  const PixelSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.semanticLabel,
    this.style,
  });

  /// The pane at the start or at the top.
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Whether the panes are side by side or below each other.
  final Axis axis;

  /// The share of the first pane, from 0 to 1; when null, the widget keeps it
  /// itself.
  final double? fraction;

  /// The share of the first pane at the beginning, when [fraction] is null.
  final double initialFraction;

  /// Called with the first pane's new share.
  final ValueChanged<double>? onChanged;

  /// The least width of the first pane, or its least height.
  final double minFirst;

  /// The least width of the second pane, or its least height.
  final double minSecond;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.splitViewStyle].
  ///
  /// Uses only `sideColor` and `foregroundColor`.
  final PixelStyle? style;

  @override
  State<PixelSplitView> createState() => _PixelSplitViewState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

class _PixelSplitViewState extends State<PixelSplitView> {
  late double _fraction = widget.initialFraction;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [widget.style, theme.splitViewStyle];
    final thick = grid.art(5);
    return LayoutBuilder(
      builder: (context, box) {
        // The first pane takes a whole number of art pixels.
        final room =
            (widget.axis == Axis.horizontal ? box.maxWidth : box.maxHeight) -
            thick;
        final share = widget.fraction ?? _fraction;
        final snapped = room.isFinite && room > 0
            ? (grid.art(grid.round(room * share)) / room).clamp(0.0, 1.0)
            : share;
        return RawSplitView(
          first: widget.first,
          second: widget.second,
          axis: widget.axis,
          fraction: snapped,
          onChanged: (value) {
            if (widget.fraction == null) setState(() => _fraction = value);
            widget.onChanged?.call(value);
          },
          minFirst: widget.minFirst,
          minSecond: widget.minSecond,
          semanticLabel: widget.semanticLabel,
          dividerThickness: thick,
          hitExtent: grid.art(12),
          dividerBuilder: (context, states, axis) {
            final look = PixelStyleOf(layers, states);
            final lit =
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.dragged);
            final rule = look.outline(lit ? c.linkText : c.textFaint);
            final grip = look.words(lit ? c.linkText : c.textMuted);
            return PixelFocusMark(
              shown: states.contains(WidgetState.focused),
              gap: 0,
              child: PixelPaint(
                painter: (canvas) {
                  final w = canvas.width, h = canvas.height;
                  if (axis == Axis.horizontal) {
                    final y = h ~/ 2 - 5;
                    canvas
                      ..dotsDown(w ~/ 2, 0, y - 1, rule)
                      ..dotsDown(
                        w ~/ 2,
                        y + 12 + (y.isEven ? 0 : 1),
                        h - y - 12 - (y.isEven ? 0 : 1),
                        rule,
                      );
                    for (var i = 0; i < 3; i++) {
                      canvas.rect(w ~/ 2 - 1, y + 1 + i * 4, 3, 1, grip);
                    }
                  } else {
                    final x = w ~/ 2 - 5;
                    canvas
                      ..dots(0, h ~/ 2, x - 1, rule)
                      ..dots(
                        x + 12 + (x.isEven ? 0 : 1),
                        h ~/ 2,
                        w - x - 12 - (x.isEven ? 0 : 1),
                        rule,
                      );
                    for (var i = 0; i < 3; i++) {
                      canvas.rect(x + 1 + i * 4, h ~/ 2 - 1, 1, 3, grip);
                    }
                  }
                },
                child: const SizedBox.expand(),
              ),
            );
          },
        );
      },
    );
  }
}

/// Turns the pages of a [PixelCarousel] from outside.
///
/// {@category Containers}
typedef PixelCarouselController = RawCarouselController;

/// Pages, such as pictures or cards, that are turned with a swipe, with the
/// buttons and dots below, or with the arrow keys.
///
/// ```dart
/// PixelCarousel(
///   itemCount: 3,
///   itemBuilder: (context, index) => Center(child: Text('Slide ${index + 1}')),
/// )
/// ```
///
/// {@category Containers}
class PixelCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const PixelCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.initialPage = 0,
    this.aspectRatio = 16 / 9,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.style,
  });

  /// The number of slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Turns the pages from outside; null creates one.
  final PixelCarouselController? controller;

  /// The page shown at first. With a [controller], leave it at 0.
  final int initialPage;

  /// The width divided by the height.
  final double aspectRatio;

  /// Whether the first page follows the last.
  final bool loop;

  /// The time after which it turns by itself; null for never. It waits while
  /// the pointer or the focus is on it, and never turns when the user asked for
  /// less motion.
  final Duration? autoplayInterval;

  /// Called with the index of the page when it changes.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons and dots are shown below it.
  final bool showControls;

  /// Its style, over [PixelThemeData.carouselStyle].
  ///
  /// Uses only `sideColor`, `corners` and `slots` for the frame, and
  /// `foregroundColor` for the dot of the current page.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.carouselStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      controller: controller,
      initialPage: initialPage,
      loop: loop,
      autoplayInterval: autoplayInterval,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      motion: theme.motion.travel(4),
      layoutBuilder: (context, viewport, controls) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PixelFocusMark(
            shown: controls.focused,
            child: PixelPaint(
              painter: (canvas) => canvas.well(
                colors: c,
                effects: look.relief(theme.relief),
                corner: look.cornerSteps(
                  PixelCorners.medium,
                  height: canvas.height,
                ),
                edge: look.sideColor,
              ),
              child: Padding(
                padding: EdgeInsets.all(2 * u),
                child: _ArtAspect(ratio: aspectRatio, child: viewport),
              ),
            ),
          ),
          if (showControls) ...[
            const PixelGapY(3),
            // The keys and dots wrap where a narrow width can't hold them.
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PixelIconButton(
                  icon: const PixelIcon(PixelIcons.chevronStart),
                  semanticLabel: words.previousPageTooltip,
                  onPressed: controls.previous,
                ),
                const PixelGapX(4),
                for (var i = 0; i < controls.count; i++)
                  RawButton(
                    onPressed: () => controls.goToPage(i),
                    semanticLabel: words.carouselSlideLabel(i, controls.count),
                    selected: i == controls.page,
                    mouseCursor: const WidgetStateMouseCursor.resolveWith(
                      pixelClickCursor,
                    ),
                    builder: (context, states, _) {
                      final on = i == controls.page;
                      final lit = states.contains(WidgetState.hovered);
                      return RawTapTargetPadding(
                        child: PixelFocusMark(
                          shown: states.contains(WidgetState.focused),
                          gap: -1,
                          child: PixelPaint(
                            size: (10, 12),
                            painter: (canvas) {
                              final s = PixelShape.box(
                                6,
                                6,
                                PixelCorners.small,
                              );
                              canvas.shape(
                                s,
                                on
                                    ? look.words(c.fill.face)
                                    : (lit ? c.well.light : c.well.face),
                                dx: 2,
                                dy: 3,
                              );
                              canvas.runs(
                                s.outline(),
                                on ? c.fill.edge : c.well.edge,
                                dx: 2,
                                dy: 3,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                const PixelGapX(4),
                PixelIconButton(
                  icon: const PixelIcon(PixelIcons.chevronEnd),
                  semanticLabel: words.nextPageTooltip,
                  onPressed: controls.next,
                ),
                if (controls.togglePlay case final toggle?) ...[
                  const PixelGapX(4),
                  PixelIconButton(
                    icon: PixelIcon(
                      controls.playing ? PixelIcons.pause : PixelIcons.play,
                    ),
                    semanticLabel: controls.playing
                        ? PixelLocalizations.of(context).pauseLabel
                        : PixelLocalizations.of(context).playLabel,
                    onPressed: toggle,
                  ),
                ],
              ],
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
      ..add(IntProperty('itemCount', itemCount))
      ..add(FlagProperty('loop', value: loop, ifTrue: 'loops'));
  }
}

// [child] at [ratio] (width over height), its height a whole number of art
// pixels.
class _ArtAspect extends StatelessWidget {
  const _ArtAspect({required this.ratio, required this.child});

  final double ratio;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: grid.art(grid.round(constraints.maxWidth / ratio)),
        child: child,
      ),
    );
  }
}

/// Whether an entry of a [PixelTimeline] is done, happening now or still to
/// come.
///
/// {@category Containers}
enum PixelTimelineStatus {
  /// It is done, with a check mark.
  done,

  /// It is happening now, in the main colour.
  current,

  /// It is still to come, with an empty circle.
  upcoming,
}

/// One entry of a [PixelTimeline].
///
/// {@category Containers}
@immutable
class PixelTimelineEntry {
  /// An entry with [title].
  const PixelTimelineEntry({
    required this.title,
    this.subtitle,
    this.time,
    this.status = PixelTimelineStatus.done,
    this.child,
    this.mark,
  });

  /// The title.
  final String title;

  /// A line under the title.
  final String? subtitle;

  /// The time or the date.
  final String? time;

  /// The status, which sets the mark.
  final PixelTimelineStatus status;

  /// Something below the text, such as a card or a picture.
  final Widget? child;

  /// A mark of your own in place of the usual one, 20 wide at the normal text
  /// size, such as a `PixelWorkMark`.
  final Widget? mark;
}

/// A list of events in the order of time, such as the history of an order.
///
/// ```dart
/// PixelTimeline(entries: const [
///   PixelTimelineEntry(title: 'Sketch', time: '09:00'),
///   PixelTimelineEntry(title: 'Ink', status: PixelTimelineStatus.current),
///   PixelTimelineEntry(title: 'Print', status: PixelTimelineStatus.upcoming),
/// ])
/// ```
///
/// {@category Containers}
class PixelTimeline extends StatelessWidget {
  /// A timeline of [entries].
  const PixelTimeline({super.key, required this.entries, this.style});

  /// The entries, in order.
  final List<PixelTimelineEntry> entries;

  /// Its style, over [PixelThemeData.timelineStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `textStyle`
  /// and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    // The column of gems, wider where marks stand in it.
    final mark = grid.round(20 * PixelTheme.textScaleOf(context));
    final column = entries.any((e) => e.mark != null) ? math.max(9, mark) : 9;
    final markTop = math.max(
      0,
      1 + (pixelLineArt(context, theme.textTheme.label) - mark) ~/ 2,
    );
    final look = PixelStyleOf([style, theme.timelineStyle], const {});
    final ramp = look.ramp(c.fill);
    final line = look.outline(c.edge);
    return Semantics(
      role: SemanticsRole.list,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, entry) in entries.indexed)
            Semantics(
              role: SemanticsRole.listItem,
              container: true,
              child: PixelPaint(
                painter: (canvas) {
                  // The gem sits 3 pixels down, 9 across; the line runs
                  // from under it to the next entry's gem.
                  final x = column ~/ 2;
                  final own = entry.mark != null;
                  final under = own ? markTop + mark + 1 : 12;
                  if (i < entries.length - 1) {
                    final next = entries[i + 1].status;
                    final end = entries[i + 1].mark == null ? 3 : markTop - 1;
                    if (next == PixelTimelineStatus.upcoming) {
                      canvas.dotsDown(
                        canvas.rtl ? canvas.width - x - 1 : x,
                        under + 1,
                        canvas.height - under + end - 1,
                        c.textFaint,
                      );
                    } else {
                      canvas.startRect(
                        x,
                        under,
                        1,
                        canvas.height - under + end,
                        line,
                      );
                    }
                  }
                  if (own) return;
                  final gem = PixelShape.box(9, 9, PixelCorners.medium);
                  final inset = (column - 9) ~/ 2;
                  final gx = canvas.rtl ? canvas.width - 9 - inset : inset;
                  switch (entry.status) {
                    case PixelTimelineStatus.upcoming:
                      canvas
                        ..shape(gem, c.well.face, dx: gx, dy: 3)
                        ..runs(gem.outline(), c.textFaint, dx: gx, dy: 3);
                    case PixelTimelineStatus.current:
                      canvas
                        ..shape(gem, ramp.face, dx: gx, dy: 3)
                        ..runs(gem.outline(), ramp.edge, dx: gx, dy: 3)
                        ..rect(gx + 3, 5, 2, 1, ramp.light)
                        ..rect(gx + 2, 6, 1, 2, ramp.light);
                    case PixelTimelineStatus.done:
                      canvas
                        ..shape(gem, c.key.shade, dx: gx, dy: 3)
                        ..runs(gem.outline(), line, dx: gx, dy: 3);
                      canvas.bitmap(_tick, gx + 2, 6, line);
                  }
                },
                child: _marked(
                  entry.mark,
                  start: (column - mark) ~/ 2 * u,
                  top: markTop * u,
                  least:
                      (markTop + mark + (i < entries.length - 1 ? 4 : 0)) * u,
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      (column + 5) * u,
                      u,
                      0,
                      (i < entries.length - 1 ? 6 : 1) * u,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // The time at the title's end while both fit on its line,
                        // else on a line of its own under it.
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: PixelGrid.of(context).art(3),
                          children: [
                            pixelLabel(
                              Text(entry.title),
                              style: look.text(theme.textTheme.label),
                              color:
                                  entry.status == PixelTimelineStatus.upcoming
                                  ? c.textMuted
                                  : look.words(c.text),
                              maxLines: 2,
                            ),
                            if (entry.time case final time?)
                              pixelLabel(
                                Text(time),
                                style: theme.textTheme.caption,
                                color: c.textMuted,
                                // Read whole: on a line of its own it wraps,
                                // where a title is cut.
                                maxLines: null,
                              ),
                          ],
                        ),
                        if (entry.subtitle case final sub?)
                          pixelLabel(
                            Text(sub),
                            style: theme.textTheme.caption,
                            color: c.textMuted,
                            maxLines: 3,
                          ),
                        if (entry.child case final more?) ...[
                          const PixelGapY(3),
                          more,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static final PixelBitmap _tick = PixelBitmap(const [
    '....#',
    '#..#.',
    '.##..',
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

// [child] with [mark] in the timeline's column, at least [least] tall so that
// the next mark stays clear of it.
Widget _marked(
  Widget? mark, {
  required double start,
  required double top,
  required double least,
  required Widget child,
}) => mark == null
    ? child
    : Stack(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: least),
            child: child,
          ),
          PositionedDirectional(start: start, top: top, child: mark),
        ],
      );

/// The avatars of several people, partly on top of each other, with "+3" for
/// the rest.
///
/// ```dart
/// PixelAvatarGroup(max: 3, semanticLabel: 'Five people', children: const [
///   PixelAvatar(initials: 'MR'), PixelAvatar(initials: 'JO', tone: 1),
/// ])
/// ```
///
/// {@category Containers}

class PixelAvatarGroup extends StatelessWidget {
  /// A group of [children].
  const PixelAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.overlap = 4,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// The avatars. Give each of them the same size as [size].
  final List<Widget> children;

  /// How many are shown; the rest are counted. Null shows all.
  final int? max;

  /// How many art pixels of each are covered by the one before it. They are
  /// fewer when letters would be covered.
  final int overlap;

  /// The size of the avatars in art pixels. The count has it too.
  final int size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.avatarStyle]: that of the count.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `textStyle`
  /// and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.avatarStyle], const {});
    final most = max;
    final shown = most == null || children.length <= most
        ? children
        : children.sublist(0, most);
    final rest = children.length - shown.length;
    final ramp = look.ramp(c.key);
    // As wide as the avatars before it, which grow with the text.
    final n = pixelAvatarDisc(
      grid,
      size,
      PixelStyleOf([theme.avatarStyle], const {}).text(theme.textTheme.label),
    );
    // The disc on top ends a pixel short of the letters under it.
    var over = overlap;
    void clear(int disc, double width) => over = math.max(
      0,
      math.min(over, grid.floor((grid.art(disc) - width) / 2) - 1),
    );
    for (final item in shown.skip(1)) {
      if (item is! PixelAvatar || item.child != null) continue;
      final style = PixelStyleOf([
        item.style,
        theme.avatarStyle,
      ], const {}).text(theme.textTheme.label);
      final disc = pixelAvatarDisc(grid, item.size, style);
      clear(
        disc,
        pixelAvatarLetters(grid, disc, item.initials ?? '', style).$2,
      );
    }
    if (rest > 0) {
      clear(
        n,
        pixelAvatarLetters(
          grid,
          n,
          '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
          look.text(theme.textTheme.caption),
          count: true,
        ).$2,
      );
    }
    final items = <Widget>[
      ...shown,
      if (rest > 0)
        PixelPaint(
          size: (n, n),
          painter: (canvas) {
            final s = PixelShape.box(n, n, PixelCorners.circle(n));
            canvas
              ..shape(s, ramp.face)
              ..runs(s.outline(), ramp.edge);
          },
          child: Center(
            child: pixelLabel(
              // "+2" in either direction.
              Text(
                '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
                textDirection: TextDirection.ltr,
              ),
              style: look.text(theme.textTheme.caption),
              color: look.words(ramp.onFace),
              alignment: Alignment.center,
            ),
          ),
        ),
    ];
    // Laid out last to first so the first paints on top.
    return Semantics(
      label: semanticLabel,
      container: true,
      child: ExcludeSemantics(
        excluding: semanticLabel != null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: Directionality.of(context) == TextDirection.rtl
              ? TextDirection.ltr
              : TextDirection.rtl,
          children: [
            for (final (i, item) in items.reversed.indexed)
              if (i == 0) item else _Overlap(by: grid.art(over), child: item),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IntProperty('max', max, defaultValue: null));
  }
}

// A box [by] narrower than its child, which paints over what comes after
// it in the row.
class _Overlap extends SingleChildRenderObjectWidget {
  const _Overlap({required this.by, super.child});

  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOverlap(by, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderOverlap renderObject) {
    renderObject
      ..by = by
      ..direction = Directionality.of(context);
  }
}

class _RenderOverlap extends RenderShiftedBox {
  _RenderOverlap(this._by, this._direction) : super(null);

  double _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  double _less(double width) => math.max(0, width - _by);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _less(super.computeMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _less(super.computeMaxIntrinsicWidth(height));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final box = child?.getDryLayout(constraints.loosen()) ?? Size.zero;
    return constraints.constrain(Size(_less(box.width), box.height));
  }

  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      size = constraints.smallest;
      return;
    }
    box.layout(constraints.loosen(), parentUsesSize: true);
    final cut = _by.clamp(0.0, box.size.width);
    size = constraints.constrain(Size(box.size.width - cut, box.size.height));
    // The row runs against the reading direction, so the part that
    // overlaps hangs over the end the row started from.
    (box.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.rtl ? -cut : 0,
      0,
    );
  }
}

/// The colour of a [PixelBadge].
///
/// {@category Containers}
enum PixelBadgeTone {
  /// The main colour.
  fill,

  /// The colour of a secondary button, for something less important.
  neutral,

  /// Success.
  success,

  /// A warning.
  warning,

  /// An error, or a count that needs attention.
  danger,

  /// Information.
  info,
}

/// A small label or a count, such as of unread messages.
///
/// With a [child] it is at its corner. Without a [label] it is a dot.
///
/// ```dart
/// PixelBadge(label: '3', semanticLabel: '3 unread', child: const PixelIcon(PixelIcons.bell))
/// ```
///
/// {@category Containers}
class PixelBadge extends StatelessWidget {
  /// A badge with [label].
  const PixelBadge({
    super.key,
    this.label,
    this.child,
    this.tone = PixelBadgeTone.danger,
    this.icon,
    this.semanticLabel,
    this.style,
  });

  /// The label; null for a dot.
  final String? label;

  /// What it is at the corner of; null for a badge by itself.
  final Widget? child;

  /// The colour.
  final PixelBadgeTone tone;

  /// An icon before the label.
  final PixelIconData? icon;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.badgeStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `corners`, `textStyle` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.badgeStyle], const {});
    final ramp = look.ramp(switch (tone) {
      PixelBadgeTone.fill => c.fill,
      PixelBadgeTone.neutral => c.key,
      PixelBadgeTone.success => c.success,
      PixelBadgeTone.warning => c.warning,
      PixelBadgeTone.danger => c.danger,
      PixelBadgeTone.info => c.info,
    });
    final words = label;
    final glyph = icon;
    void face(PixelCanvas canvas) {
      final s = PixelShape.box(
        canvas.width,
        canvas.height,
        look.cornerSteps(
          words == null ? PixelCorners.small : PixelCorners.medium,
          height: canvas.height,
        ),
      );
      canvas.shape(s, ramp.face);
      if (look.relief(theme.relief).bevels && words != null) {
        final (light, _) = s.erode().bevel(rtl: canvas.rtl);
        canvas.runs(light, ramp.light);
      }
      canvas.runs(s.outline(), ramp.edge);
    }

    final Widget tag = words == null
        ? PixelPaint(size: (6, 6), painter: face)
        : PixelPaint(
            minSize: (10, 10),
            painter: face,
            child: Padding(
              padding: EdgeInsets.fromLTRB(3 * u, u, 3 * u, u),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (glyph != null) ...[
                    PixelIcon(glyph, color: look.glyph(ramp.onFace)),
                    const PixelGapX(2),
                  ],
                  Flexible(
                    child: pixelLabel(
                      Text(words),
                      style: look.text(theme.textTheme.caption),
                      color: look.words(ramp.onFace),
                      alignment: Alignment.center,
                    ),
                  ),
                ],
              ),
            ),
          );
    final said = Semantics(
      label: semanticLabel ?? words,
      child: ExcludeSemantics(child: tag),
    );
    final host = child;
    if (host == null) return said;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        host,
        PositionedDirectional(
          top: -grid.art(words == null ? 2 : 6),
          end: -grid.art(words == null ? 2 : 8),
          child: said,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(EnumProperty<PixelBadgeTone>('tone', tone));
  }
}

/// A picture in a frame, with a caption. While there is none, it shows an icon.
///
/// ```dart
/// PixelMedia(aspectRatio: 4 / 3, caption: const Text('The studio, May'), semanticLabel: 'A desk by a window', child: photo)
/// ```
///
/// {@category Containers}
class PixelMedia extends StatelessWidget {
  /// A frame for [child].
  const PixelMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon = PixelIcons.file,
    this.semanticLabel,
    this.style,
  });

  /// The picture; null while there is none.
  final Widget? child;

  /// The width divided by the height; that of the picture when null.
  final double? aspectRatio;

  /// A text under the picture.
  final Widget? caption;

  /// The icon while there is no picture.
  final PixelIconData placeholderIcon;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.mediaStyle].
  ///
  /// Uses only `sideColor`, `corners` and `slots` for the frame, and
  /// `foregroundColor` and `textStyle` for the caption.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.mediaStyle], const {});
    final picture = child;
    final ratio = aspectRatio;
    Widget inner =
        picture ??
        PixelPaint(
          painter: (canvas) =>
              canvas.dither(0, 0, canvas.width, canvas.height, c.well.band, 5),
          child: Center(
            child: PixelIcon(placeholderIcon, color: c.textMuted, scale: 2),
          ),
        );
    if (ratio != null) inner = _ArtAspect(ratio: ratio, child: inner);
    final words = caption;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: semanticLabel,
          image: true,
          child: ExcludeSemantics(
            excluding: semanticLabel != null,
            child: PixelPaint(
              painter: (canvas) => canvas.well(
                colors: c,
                effects: look.relief(theme.relief),
                corner: look.cornerSteps(
                  PixelCorners.medium,
                  height: canvas.height,
                ),
                edge: look.sideColor,
              ),
              child: Padding(
                padding: EdgeInsets.all(2 * u),
                child: ClipRect(child: inner),
              ),
            ),
          ),
        ),
        if (words != null) ...[
          const PixelGapY(2),
          pixelLabel(
            words,
            style: look.text(theme.textTheme.caption),
            color: look.words(c.textMuted),
            maxLines: 3,
          ),
        ],
      ],
    );
  }
}

/// A row of a [PixelDescriptionList]: a term and its value.
///
/// {@category Containers}
@immutable
class PixelDescription {
  /// The value [details] for [term].
  const PixelDescription(this.term, this.details);

  /// The term, such as "Status".
  final String term;

  /// The value, such as a [Text].
  final Widget details;
}

/// Terms with their values, such as the details of an order.
///
/// They are side by side, or below each other in a narrow list.
///
/// ```dart
/// PixelDescriptionList(items: const [
///   PixelDescription('Status', Text('Open')),
///   PixelDescription('Owner', Text('Maya Ruiz')),
/// ])
/// ```
///
/// {@category Containers}
class PixelDescriptionList extends StatelessWidget {
  /// A list of [items].
  const PixelDescriptionList({
    super.key,
    required this.items,
    this.stacked,
    this.termFlex = 2,
    this.detailsFlex = 3,
    this.style,
  });

  /// The rows, in order.
  final List<PixelDescription> items;

  /// Whether the values are always below their terms; when null, only in a list
  /// narrower than 120 art pixels.
  final bool? stacked;

  /// The names' share of the width, when side by side.
  final int termFlex;

  /// The details' share of the width, when side by side.
  final int detailsFlex;

  /// Its style, over [PixelThemeData.descriptionListStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `padding` and `textStyle`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.descriptionListStyle], const {});
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 3, top: 2, right: 3, bottom: 2);
    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = stacked ?? constraints.maxWidth < grid.art(120);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed)
              MergeSemantics(
                child: PixelPaint(
                  foregroundPainter: (canvas) {
                    if (i < items.length - 1) {
                      canvas.dots(
                        0,
                        canvas.height - 1,
                        canvas.width,
                        look.outline(c.textFaint),
                      );
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      room.left * u,
                      room.top * u,
                      room.right * u,
                      (room.bottom + 1) * u,
                    ),
                    child: Builder(
                      builder: (context) {
                        final term = pixelLabel(
                          Text(item.term),
                          style: theme.textTheme.caption,
                          color: c.textMuted,
                          maxLines: 2,
                        );
                        final details = pixelLabel(
                          item.details,
                          style: look.text(theme.textTheme.body),
                          color: look.words(c.text),
                          maxLines: null,
                        );
                        return stack
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [term, details],
                              )
                            // The term on its details' first line: smaller
                            // type, on the same baseline.
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Expanded(flex: termFlex, child: term),
                                  const PixelGapX(4),
                                  Expanded(flex: detailsFlex, child: details),
                                ],
                              );
                      },
                    ),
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
    properties.add(IntProperty('items', items.length));
  }
}
