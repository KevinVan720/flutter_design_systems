import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// How far an [AuroraTimelineEntry] has come.
///
/// {@category Containers}
enum AuroraTimelineStatus {
  /// It is over: a tick.
  done,

  /// It goes on now: lit from below.
  current,

  /// It is still to come: an empty ring.
  upcoming,

  /// It went wrong: a red line.
  error,
}

/// One thing that happens on an [AuroraTimeline].
///
/// {@category Containers}
@immutable
class AuroraTimelineEntry {
  /// An entry that says [title].
  const AuroraTimelineEntry({
    required this.title,
    this.time,
    this.details,
    this.status = AuroraTimelineStatus.done,
    this.semanticStatus,
  });

  /// What happens.
  final Widget title;

  /// When.
  final Widget? time;

  /// More about it.
  final Widget? details;

  /// How far it has come.
  final AuroraTimelineStatus status;

  /// How far it has come, in words for a screen reader.
  final String? semanticStatus;
}

/// What happened and what is to come, from the top down along one line.
///
/// ```dart
/// const AuroraTimeline(
///   entries: [
///     AuroraTimelineEntry(title: Text('Packed'), time: Text('09:10')),
///     AuroraTimelineEntry(
///       title: Text('On its way'),
///       time: Text('11:42'),
///       status: AuroraTimelineStatus.current,
///     ),
///     AuroraTimelineEntry(
///       title: Text('Delivered'),
///       status: AuroraTimelineStatus.upcoming,
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class AuroraTimeline extends StatelessWidget {
  /// A line of [entries].
  const AuroraTimeline({super.key, required this.entries, this.style});

  /// What happens, from the top.
  final List<AuroraTimelineEntry> entries;

  /// Its look over [AuroraThemeData.timelineStyle]: the light and the face of the mark that goes on now, and the
  /// titles' words.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, entry) in entries.indexed)
        MergeSemantics(
          child: _entry(context, entry, isLast: i == entries.length - 1),
        ),
    ],
  );

  Widget _entry(
    BuildContext context,
    AuroraTimelineEntry entry, {
    required bool isLast,
  }) {
    final status = entry.status;
    final part = AuroraPart(
      context,
      [style, AuroraTheme.of(context).timelineStyle],
      {
        if (status == AuroraTimelineStatus.current) WidgetState.selected,
        if (status == AuroraTimelineStatus.error) WidgetState.error,
      },
    );
    final c = part.colors;
    final type = part.theme.textTheme;
    final title = part.text(
      type.bodyStrong,
      part.ink(status == AuroraTimelineStatus.upcoming ? c.inkMuted : c.ink),
    );
    final line =
        MediaQuery.textScalerOf(context).scale(title.fontSize!) * title.height!;
    const mark = 20.0;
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
              start: mark / 2 - 0.5,
              top: top + mark + 4,
              bottom: 4 - top,
              width: 1,
              child: ColoredBox(color: c.rule),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: top),
                child: _mark(part, status, mark),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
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

  Widget _mark(AuroraPart part, AuroraTimelineStatus status, double size) {
    final c = part.colors;
    final face = AuroraFace(
      fill: c.raised,
      hairline: 0.09,
      radius: size / 2,
      reach: 0,
    );
    final (shown, child) = switch (status) {
      AuroraTimelineStatus.done => (
        face,
        AuroraIcon(
          AuroraIcons.check,
          size: 12,
          weight: 2.2,
          color: c.inkMuted,
          applyTextScaling: false,
        ),
      ),
      AuroraTimelineStatus.current when part.isPlain => (
        face.copyWith(fill: c.ink, hairline: 0),
        _Dot(color: c.onInk),
      ),
      AuroraTimelineStatus.current => (
        face.copyWith(
          fill: c.lit,
          hairline: 0.16,
          flare: const AuroraFlare(width: 0.95, height: 15),
        ),
        _Dot(color: c.ink),
      ),
      AuroraTimelineStatus.upcoming => (
        face.copyWith(fill: c.well, hairline: 0.16),
        null,
      ),
      AuroraTimelineStatus.error => (
        face.copyWith(edge: c.danger),
        AuroraIcon(
          AuroraIcons.close,
          size: 11,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    child: const SizedBox.square(dimension: 7),
  );
}
