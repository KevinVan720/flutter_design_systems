import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// How far a [BacklitTimelineEntry] has come.
///
/// {@category Containers}
enum BacklitTimelineStatus {
  /// It is over: a tick.
  done,

  /// It goes on now: its mark is full of light.
  current,

  /// It is still to come: an empty ring.
  upcoming,

  /// It went wrong: a red line.
  error,
}

/// One thing that happens on a [BacklitTimeline].
///
/// {@category Containers}
@immutable
class BacklitTimelineEntry {
  /// An entry that says [title].
  const BacklitTimelineEntry({
    required this.title,
    this.time,
    this.details,
    this.status = BacklitTimelineStatus.done,
    this.semanticStatus,
    this.mark,
  });

  /// What happens.
  final Widget title;

  /// When.
  final Widget? time;

  /// More about it.
  final Widget? details;

  /// How far it has come.
  final BacklitTimelineStatus status;

  /// How far it has come, in words for a screen reader.
  final String? semanticStatus;

  /// A mark in place of its [status]'s, at most 24 across at the usual text
  /// size, such as a `BacklitWorkMark`.
  final Widget? mark;
}

/// What happened and what is to come, from the top down along one line.
///
/// ```dart
/// const BacklitTimeline(
///   entries: [
///     BacklitTimelineEntry(title: Text('Packed'), time: Text('09:10')),
///     BacklitTimelineEntry(
///       title: Text('On its way'),
///       time: Text('11:42'),
///       status: BacklitTimelineStatus.current,
///     ),
///     BacklitTimelineEntry(
///       title: Text('Delivered'),
///       status: BacklitTimelineStatus.upcoming,
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class BacklitTimeline extends StatelessWidget {
  /// A line of [entries].
  const BacklitTimeline({super.key, required this.entries, this.style});

  /// What happens, from the top.
  final List<BacklitTimelineEntry> entries;

  /// Its look over [BacklitThemeData.timelineStyle]: the light and the face of the mark that goes on now, and the
  /// titles' words.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    // Marks of the app's own grow with the text, and then so do the others.
    final mark = entries.any((entry) => entry.mark != null)
        ? MediaQuery.textScalerOf(context).scale(24)
        : 24.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, entry) in entries.indexed)
          MergeSemantics(
            child: _entry(
              context,
              entry,
              mark: mark,
              isLast: i == entries.length - 1,
            ),
          ),
      ],
    );
  }

  Widget _entry(
    BuildContext context,
    BacklitTimelineEntry entry, {
    required double mark,
    required bool isLast,
  }) {
    final status = entry.status;
    final part = BacklitPart(
      context,
      [style, BacklitTheme.of(context).timelineStyle],
      {
        if (status == BacklitTimelineStatus.current) WidgetState.selected,
        if (status == BacklitTimelineStatus.error) WidgetState.error,
      },
    );
    final c = part.colors;
    final type = part.theme.textTheme;
    final title = part.text(
      type.bodyStrong,
      part.ink(status == BacklitTimelineStatus.upcoming ? c.inkMuted : c.ink),
    );
    final line =
        MediaQuery.textScalerOf(context).scale(title.fontSize!) * title.height!;
    final top = line > mark ? (line - mark) / 2 : 0.0;
    final time = entry.time;
    final details = entry.details;
    return Semantics(
      value: entry.semanticStatus,
      child: Stack(
        children: [
          if (!isLast)
            // From under this mark to the top of the next.
            PositionedDirectional(
              start: mark / 2 - 1.5,
              top: top + mark + 5,
              bottom: 5 - top,
              width: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.open,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: top),
                child: entry.mark == null
                    ? _mark(part, status, mark)
                    : SizedBox.square(
                        dimension: mark,
                        child: Center(child: entry.mark),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DefaultTextStyle(style: title, child: entry.title),
                      if (time != null)
                        DefaultTextStyle(
                          style: type.secondary.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          child: time,
                        ),
                      if (details != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: DefaultTextStyle(
                            style: type.body.copyWith(color: c.inkMuted),
                            child: details,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mark(BacklitPart part, BacklitTimelineStatus status, double size) {
    final c = part.colors;
    final face = BacklitFace(fill: c.raised, radius: size / 2, touch: 0);
    final (shown, child) = switch (status) {
      BacklitTimelineStatus.done => (
        face,
        BacklitIcon(
          BacklitIcons.check,
          size: size * 0.58,
          weight: 2.2,
          color: c.inkMuted,
          applyTextScaling: false,
        ),
      ),
      BacklitTimelineStatus.current => (
        BacklitFace.opening(fill: c.open, radius: size / 2, touch: 0, level: 1),
        null,
      ),
      BacklitTimelineStatus.upcoming => (
        BacklitFace.opening(
          fill: c.open,
          radius: size / 2,
          touch: 0,
          rim: c.rim,
        ),
        null,
      ),
      BacklitTimelineStatus.error => (
        face.copyWith(edge: c.danger),
        BacklitIcon(
          BacklitIcons.close,
          size: size * 0.54,
          weight: 2.2,
          color: c.danger,
          applyTextScaling: false,
        ),
      ),
    };
    return part.surface(
      shown,
      child: SizedBox.square(
        dimension: size,
        child: Center(child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
