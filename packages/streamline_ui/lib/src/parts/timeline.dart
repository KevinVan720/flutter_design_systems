import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'status.dart';

/// Where an entry of a [StreamlineTimeline] stands.
///
/// {@category Lists}
enum StreamlineTimelineStatus {
  /// Done: its lamp is lit.
  done,

  /// Under way: a larger lamp, cut as a jewel.
  current,

  /// Held up by something wrong: a larger lamp, red, with the sign of an
  /// error on it. The entry's words say what.
  problem,

  /// Still to come: its lamp is dark.
  upcoming,
}

/// One entry of a [StreamlineTimeline].
///
/// {@category Lists}
@immutable
class StreamlineTimelineEntry {
  /// An entry titled [title].
  const StreamlineTimelineEntry({
    required this.title,
    this.subtitle,
    this.time,
    this.status = StreamlineTimelineStatus.done,
    this.child,
    this.mark,
  });

  /// What happened.
  final String title;

  /// A line under it.
  final String? subtitle;

  /// When, as words ("09:40", "Yesterday").
  final String? time;

  /// Where it stands.
  final StreamlineTimelineStatus status;

  /// More under it: a card, a key.
  final Widget? child;

  /// A small mark in the lamp's place, 20 across at the reader's normal text
  /// size: a `StreamlineWorkMark`. [status] lights no lamp then.
  final Widget? mark;
}

/// Events in order down an engraved line, a pilot lamp at each: lit once it
/// is done, a larger jewel while it is under way, dark while it is still to
/// come. One held up by a problem has a red lamp with an error's sign.
///
/// ```dart
/// StreamlineTimeline(
///   entries: const [
///     StreamlineTimelineEntry(title: 'Left Paris', time: '20:05'),
///     StreamlineTimelineEntry(
///       title: 'Dijon',
///       subtitle: 'Platform 3',
///       time: '22:41',
///       status: StreamlineTimelineStatus.current,
///     ),
///     StreamlineTimelineEntry(
///       title: 'Milan',
///       time: '05:35',
///       status: StreamlineTimelineStatus.upcoming,
///     ),
///   ],
/// )
/// ```
///
/// {@category Lists}
class StreamlineTimeline extends StatelessWidget {
  /// A timeline of [entries], the first at the top.
  const StreamlineTimeline({super.key, required this.entries, this.style});

  /// The entries.
  final List<StreamlineTimelineEntry> entries;

  /// Its style over [StreamlineThemeData.timelineStyle]: `foregroundColor` and
  /// `textStyle` (its words), and its own light
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).timelineStyle,
  ], _build);

  Widget _build(BuildContext context) {
    // A list of what has happened needs no word for it on each entry.
    final mixed = entries.any((e) => e.status != StreamlineTimelineStatus.done);
    final mark = MediaQuery.textScalerOf(context).scale(20);
    final rail = entries.any((e) => e.mark != null)
        ? math.max(24.0, mark + 4)
        : 24.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, entry) in entries.indexed)
          _Entry(
            entry: entry,
            rail: rail,
            mark: mark,
            first: i == 0,
            last: i == entries.length - 1,
            says: mixed,
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.rail,
    required this.mark,
    required this.first,
    required this.last,
    required this.says,
  });

  final StreamlineTimelineEntry entry;
  final bool first;
  final bool last;
  final bool says;

  /// The width of the lamps' column.
  final double rail;

  /// How wide a mark in a lamp's place is.
  final double mark;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final type = m.theme.textTheme;
    final status = entry.status;
    final current =
        status == StreamlineTimelineStatus.current ||
        status == StreamlineTimelineStatus.problem;
    final title = streamlineScriptStyle(
      type.body.copyWith(
        color: status == StreamlineTimelineStatus.upcoming
            ? m.colors.inkSoft
            : m.colors.ink,
        fontWeight: current ? FontWeight.w600 : FontWeight.w500,
      ),
      entry.title,
    );
    // The time stands on the title's line.
    final strut = StrutStyle.fromTextStyle(title, forceStrutHeight: true);
    final line =
        MediaQuery.textScalerOf(context).scale(title.fontSize!) *
        (title.height ?? 1.2);
    final lamp = StreamlinePaint(
      painter: _Rail(
        m,
        rail: rail,
        mark: entry.mark == null ? null : mark,
        status: status,
        at: line / 2,
        first: first,
        last: last,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: rail + 12,
          bottom: last ? 0 : 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Semantics(
                selected: says ? current : null,
                value: says
                    ? switch (status) {
                        StreamlineTimelineStatus.done =>
                          RawWidgetsLocalizations.of(context).doneButtonLabel,
                        StreamlineTimelineStatus.problem =>
                          RawWidgetsLocalizations.of(context).errorLabel,
                        _ => null,
                      }
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Beside the title where both fit on the line, under it
                    // where they do not.
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 16,
                      children: [
                        Text(entry.title, style: title, strutStyle: strut),
                        if (entry.time case final time?)
                          Text(
                            time,
                            strutStyle: strut,
                            style: type.small.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (entry.subtitle case final subtitle?)
                      Text(subtitle, style: type.small),
                  ],
                ),
              ),
            ),
            if (entry.child case final child?)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: AppContent(child: child),
              ),
          ],
        ),
      ),
    );
    final own = entry.mark;
    if (own == null) return lamp;
    return Stack(
      children: [
        lamp,
        PositionedDirectional(
          start: (rail - mark) / 2,
          top: math.max(0, (line - mark) / 2),
          child: own,
        ),
      ],
    );
  }
}

/// The line past one entry, cut in the enamel, and the lamp on it.
class _Rail extends CustomPainter {
  _Rail(
    this.m, {
    required this.rail,
    required this.mark,
    required this.status,
    required this.at,
    required this.first,
    required this.last,
    required this.rtl,
  });

  final Metal m;
  final double rail;

  /// How wide a mark stands in the lamp's place, if one does.
  final double? mark;
  final StreamlineTimelineStatus status;

  /// How far down the lamp stands.
  final double at;
  final bool first;
  final bool last;
  final bool rtl;

  @override
  void paint(Canvas c, Size s) {
    final x = rtl ? s.width - rail / 2 : rail / 2;
    final large =
        status == StreamlineTimelineStatus.current ||
        status == StreamlineTimelineStatus.problem;
    final mark = this.mark;
    final clear = (mark != null ? mark / 2 : (large ? 10.0 : 7.5)) + 4;
    void line(double top, double foot) {
      if (foot <= top) return;
      c
        ..drawRect(
          Rect.fromLTRB(x - 1, top, x + 1, foot),
          fill(m.night ? const Color(0xB3000000) : const Color(0x591C2630)),
        )
        ..drawRect(
          Rect.fromLTRB(x + 1, top, x + 2, foot),
          fill(m.night ? const Color(0x24FFFFFF) : const Color(0xB3FFFFFF)),
        );
    }

    if (!first) line(0, at - clear);
    if (!last) line(at + clear, s.height);
    if (mark != null) return;
    final o = Offset(x, at);
    final jade = toneColors(m.colors, StreamlineTone.success).glass;
    switch (status) {
      case StreamlineTimelineStatus.current:
        m.jewel(
          c,
          o,
          7,
          1,
          // Lit, its glass pales: deeper on the pale day enamel.
          color: m.night ? jade : darken(jade, 0.14),
          glow: 0.8,
        );
      case StreamlineTimelineStatus.problem:
        final red = toneColors(m.colors, StreamlineTone.danger);
        m.pilot(c, o, 8, red.glass, lit: 1);
        final sign = fill(red.onGlass);
        c
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(o.dx - 1, o.dy - 5, o.dx + 1, o.dy + 1.2),
              const Radius.circular(1),
            ),
            sign,
          )
          ..drawCircle(o + const Offset(0, 4), 1.2, sign);
      case StreamlineTimelineStatus.done || StreamlineTimelineStatus.upcoming:
        m.pilot(
          c,
          o,
          5.5,
          jade,
          lit: status == StreamlineTimelineStatus.done ? 1 : 0,
        );
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Rail old) =>
      old.m != m ||
      old.rail != rail ||
      old.mark != mark ||
      old.status != status ||
      old.at != at ||
      old.first != first ||
      old.last != last ||
      old.rtl != rtl;
}
