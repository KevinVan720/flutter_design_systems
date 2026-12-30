import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../localizations.dart';
import '../../parts/cap.dart';
import '../../parts/corner.dart';
import '../../parts/face.dart';
import '../../parts/shared_words.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/styled.dart';

/// The states of a day in a [FrostedWeekStrip].
enum FrostedDayStatus {
  /// Done.
  complete,

  /// Over, and not done.
  missed,

  /// Today, and not done yet.
  current,

  /// Still to come.
  upcoming,
}

/// The seven days of a week, each with what was done, as for a habit. A done
/// day has a check mark, and the others their date.
///
/// With [onChanged] the days up to today can be pressed, but never those still
/// to come. With large text the week takes several lines.
///
/// ```dart
/// FrostedWeekStrip(start: DateTime(2026, 10, 26), days: const [FrostedDayStatus.complete, FrostedDayStatus.complete, FrostedDayStatus.missed, FrostedDayStatus.current, FrostedDayStatus.upcoming, FrostedDayStatus.upcoming, FrostedDayStatus.upcoming], onChanged: toggle)
/// ```
class FrostedWeekStrip extends StatelessWidget {
  /// A week from [start].
  const FrostedWeekStrip({
    required this.start,
    required this.days,
    this.onChanged,
    this.hue,
    this.style,
    super.key,
  }) : assert(days.length == 7, 'A week is seven days.');

  /// The first day, usually a Monday.
  final DateTime start;

  /// The states of the seven days.
  final List<FrostedDayStatus> days;

  /// Called with the date of the pressed day; null only shows the week.
  final ValueChanged<DateTime>? onChanged;

  /// The colour of the done days and of the ring round today; null uses the
  /// default.
  final FrostedHue? hue;

  /// Its style, over [FrostedComponentThemes.calendar], for the surface round
  /// it, its text and its icons. The days keep their own surfaces.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.calendar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    // The strip stands straight on the page: its words take the page's ink
    // (FrostedPageForeground), today's figure the glass plane's own.
    final t = FrostedTheme.pageOf(context);
    final plane = FrostedTheme.of(context);
    final light = hue ?? t.hues.iris;
    final scaler = MediaQuery.textScalerOf(context);
    final beadSize =
        FrostedChromeMetrics.weekBead +
        scaler.scale(t.textTheme.labelSmall.fontSize!) -
        t.textTheme.labelSmall.fontSize!;
    var cellWidth = FrostedBreakpoints.hitTargetOf(context);
    for (var i = 0; i < 7; i++) {
      final day = DateTime(start.year, start.month, start.day + i);
      final p = TextPainter(
        text: TextSpan(
          text: _dayName(context, day),
          style: t.textTheme.tab.semibold,
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      if (p.width.ceilToDouble() > cellWidth) {
        cellWidth = p.width.ceilToDouble();
      }
      p.dispose();
    }
    if (beadSize > cellWidth) cellWidth = beadSize;
    Widget day(int i) {
      final date = DateTime(start.year, start.month, start.day + i);
      final state = days[i];
      final Widget bead;
      switch (state) {
        case FrostedDayStatus.complete:
          bead = FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(t.roundEnd(beadSize / 2)),
            gradients: [light.dot],
            child: Center(
              child: FrostedGlyph(
                RawGlyph.check,
                size: FrostedChromeMetrics.checkGlyph,
                color: light.foregroundDeep,
              ),
            ),
          );
        case FrostedDayStatus.current:
          bead = DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.glass.plane,
              border: Border.all(
                color: light.b,
                width: FrostedChromeMetrics.stripDotRing,
              ),
            ),
            child: Center(
              child: _date(
                date,
                plane.textTheme.labelSmall.c(plane.colorScheme.textPrimary),
              ),
            ),
          );
        case FrostedDayStatus.missed:
          bead = FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(t.roundEnd(beadSize / 2)),
            color: t.glass.tint,
            ring: t.colorScheme.border,
            child: Center(
              child: _date(
                date,
                t.textTheme.labelSmall.c(t.colorScheme.textSecondary),
              ),
            ),
          );
        case FrostedDayStatus.upcoming:
          bead = FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(t.roundEnd(beadSize / 2)),
            color: t.glass.tint.withValues(alpha: t.glass.tint.a * 0.5),
            child: Center(
              child: _date(
                date,
                t.textTheme.labelSmall.c(t.colorScheme.textTertiary),
              ),
            ),
          );
      }
      final column = Column(
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedSpacing.s6,
        children: [
          SizedBox.square(dimension: beadSize, child: bead),
          Text(
            _dayName(context, date),
            maxLines: 1,
            // .strip-x span { 500 12/1; ink-3 }; .now { ink; 600 }
            style: state == FrostedDayStatus.current
                ? t.textTheme.tab.semibold.c(t.colorScheme.textPrimary)
                : t.textTheme.tab.c(t.colorScheme.textTertiary),
          ),
        ],
      );
      final spoken =
          '${RawWidgetsLocalizations.of(context).formatFullDate(date)}, '
          '${_dayWord(FrostedLocalizations.of(context), state)}';
      final tappable = onChanged != null && state != FrostedDayStatus.upcoming;
      if (!tappable) {
        return Semantics(label: spoken, excludeSemantics: true, child: column);
      }
      return FrostedPressable(
        onPressed: () => onChanged!(date),
        semanticLabel: spoken,
        // A button, selected while the day is kept.
        selected: state == FrostedDayStatus.complete,
        radius: t.roundEnd(FrostedChromeMetrics.weekBead / 2),
        child: column,
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, box) {
          if (!box.hasBoundedWidth || box.maxWidth >= 7 * cellWidth) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [for (var i = 0; i < 7; i++) day(i)],
            );
          }
          final count = (box.maxWidth / cellWidth).floor().clamp(1, 7);
          return Wrap(
            runSpacing: FrostedSpacing.s8,
            children: [
              for (var i = 0; i < 7; i++)
                SizedBox(width: box.maxWidth / count, child: day(i)),
            ],
          );
        },
      ),
    );
  }

  /// The number of a day, in the digits of the reader's language.
  static Widget _date(DateTime date, TextStyle style) => Builder(
    builder: (context) => frostedCapCentred(
      Text(
        RawWidgetsLocalizations.of(context).formatDecimal(date.day),
        maxLines: 1,
        style: style.tabular,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('start', start))
      ..add(IterableProperty<FrostedDayStatus>('days', days))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue, defaultValue: null));
  }
}

// A week day's state, in the app's language.
String _dayWord(FrostedLocalizations words, FrostedDayStatus status) =>
    switch (status) {
      FrostedDayStatus.complete => words.dayComplete,
      FrostedDayStatus.missed => words.dayMissed,
      FrostedDayStatus.current => words.dayCurrent,
      FrostedDayStatus.upcoming => words.dayUpcoming,
    };

// A day's short name in capitals, as the strip prints it ("WED"; "MI." in
// German).
String _dayName(BuildContext context, DateTime day) => upperCaseFor(
  FrostedSharedLocalizations.of(context).shortWeekday(day),
  Localizations.maybeLocaleOf(context),
);
