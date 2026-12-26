import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// One event in a [CivicTimeline]: what happened ([title]), when ([date]),
/// and anything more ([child]: a sentence, a document's link, an action).
@immutable
class CivicTimelineEntry {
  /// An event.
  const CivicTimelineEntry({
    required this.title,
    required this.date,
    this.child,
    this.mark,
  });

  /// What happened: Application received, Permit approved.
  final String title;

  /// When, in words: 3 November 2026, 10:42am.
  final String date;

  /// What more there is to say or do.
  final Widget? child;

  /// A mark of your own on the line in the dot's place, such as a
  /// `CivicWorkMark`; null: the dot.
  final Widget? mark;
}

/// A record's history, newest first: each event's title in bold, its date
/// under it, then what it means, down a text-coloured rule at the start edge with a
/// solid square mark at each event (each has happened); where things stand
/// now is the first.
///
/// A screen reader reads it as a list, each event one item: its title, its
/// date, then its text.
///
/// Reads [CivicStyle]'s edge (the rule), fill (the marks) and textStyle
/// (the titles): its `style:`, then [CivicThemeData.timelineStyle].
///
/// ```dart
/// CivicTimeline(
///   entries: [
///     CivicTimelineEntry(
///       title: 'Proof of address checked',
///       date: '5 November 2026',
///     ),
///     CivicTimelineEntry(
///       title: 'Application received',
///       date: '3 November 2026',
///       child: Text('We will check it within 10 working days.'),
///     ),
///   ],
/// )
/// ```
class CivicTimeline extends StatelessWidget {
  /// A history of [entries], newest first.
  const CivicTimeline({super.key, required this.entries, this.style});

  /// The events, newest first.
  final List<CivicTimelineEntry> entries;

  /// Overrides for this timeline's look.
  ///
  /// Reads only `fill`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final direction = Directionality.of(context);
    final so = RawStyleOf([style, t.timelineStyle], const {});
    final titles = text.label.merge(so.textStyle);
    final markCentre = MediaQuery.textScalerOf(context)
        .scale((titles.fontSize ?? 0) * (titles.height ?? 1) / 2);
    // A mark of the app's own grows with the text, and the gutter with it.
    final markSide = entries.any((e) => e.mark != null)
        ? MediaQuery.textScalerOf(context).scale(_markSide)
        : _markSide;
    final column = _Gutter._mark + markSide - _markSide;
    return civicSized(
      so,
      Semantics(
        role: SemanticsRole.list,
        explicitChildNodes: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, entry) in entries.indexed)
              Semantics(
                role: SemanticsRole.listItem,
                container: true,
                child: CustomPaint(
                  painter: _Gutter(
                    last: i == entries.length - 1,
                    hasMark: entry.mark != null,
                    nextHasMark:
                        i + 1 < entries.length && entries[i + 1].mark != null,
                    rule: so.sideColor ?? t.rule,
                    mark: so.backgroundColor ?? t.action,
                    direction: direction,
                    // The mark sits on the title's first line.
                    markCentre: markCentre,
                    column: column,
                    markSide: markSide,
                  ),
                  child: _marked(
                    entry.mark,
                    markCentre,
                    column,
                    Padding(
                      // An app's padding is an entry's room past the gutter.
                      padding:
                          EdgeInsetsDirectional.only(
                            start: _gutter + markSide - _markSide,
                          ).add(
                            so.padding(direction) ??
                                EdgeInsetsDirectional.only(
                                  bottom: i == entries.length - 1
                                      ? 0
                                      : CivicSpacing.s32,
                                ),
                          ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(entry.title, style: titles),
                          const SizedBox(height: CivicSpacing.s4),
                          Text(entry.date, style: text.caption),
                          if (entry.child case final child?) ...[
                            const SizedBox(height: CivicSpacing.s8),
                            DefaultTextStyle.merge(
                              style: text.body,
                              child: child,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // An entry with the app's own mark in the dot's place, whatever its size.
  static Widget _marked(
    Widget? mark,
    double centre,
    double column,
    Widget entry,
  ) => mark == null
      ? entry
      : Stack(
          children: [
            entry,
            PositionedDirectional(
              start: 0,
              top: 0,
              width: column,
              height: centre * 2,
              child: OverflowBox(
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: mark,
              ),
            ),
          ],
        );

  /// The space at the start for the rule and the marks.
  static const double _gutter = CivicSpacing.s40;

  // A mark's side at 100 % text.
  static const double _markSide = CivicSpacing.s20;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _Gutter extends CustomPainter {
  _Gutter({
    required this.last,
    required this.hasMark,
    required this.nextHasMark,
    required this.rule,
    required this.mark,
    required this.direction,
    required this.markCentre,
    required this.column,
    required this.markSide,
  });

  final bool last;

  /// Whether the app's own mark stands here, and at the next entry: the rule
  /// leaves it room.
  final bool hasMark;
  final bool nextHasMark;
  final Color rule;
  final Color mark;
  final TextDirection direction;
  final double markCentre;

  /// How wide the marks' column is, and how high an app's own mark.
  final double column;
  final double markSide;

  static const double _mark = CivicSpacing.s16;

  @override
  void paint(Canvas canvas, Size size) {
    final x = direction == TextDirection.ltr
        ? column / 2
        : size.width - column / 2;
    final room = markSide / 2 + 6;
    // The rule joins this event's mark to the next one's, under the words.
    if (!last) {
      canvas.drawRect(
        Rect.fromLTRB(
          x - CivicMetrics.edge / 2,
          markCentre + (hasMark ? room : 0),
          x + CivicMetrics.edge / 2,
          size.height + markCentre - (nextHasMark ? room : 0),
        ),
        Paint()..color = rule,
      );
    }
    if (hasMark) return;
    final box = Rect.fromCenter(
      center: Offset(x, markCentre),
      width: _mark,
      height: _mark,
    );
    canvas.drawOval(box, Paint()..color = mark);
  }

  @override
  bool shouldRepaint(_Gutter old) =>
      old.last != last ||
      old.hasMark != hasMark ||
      old.nextHasMark != nextHasMark ||
      old.rule != rule ||
      old.mark != mark ||
      old.direction != direction ||
      old.markCentre != markCentre ||
      old.column != column ||
      old.markSide != markSide;
}
