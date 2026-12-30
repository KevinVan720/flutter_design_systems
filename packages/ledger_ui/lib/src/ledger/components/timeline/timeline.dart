/// What happened, in order.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show upperCaseFor;

import '../../localizations.dart';
import '../../theme.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// Where an entry of a [LedgerTimeline] is.
enum LedgerTimelineState {
  /// It is done.
  done,

  /// It is going on now.
  current,

  /// It is still to come.
  upcoming,
}

/// An entry of a [LedgerTimeline].
@immutable
class LedgerTimelineEntry {
  /// An entry that says [title].
  const LedgerTimelineEntry({
    required this.when,
    required this.title,
    this.note,
    this.state = LedgerTimelineState.done,
    this.mark,
  });

  /// When it was, as text.
  final String when;

  /// What happened.
  final String title;

  /// The text below the title.
  final String? note;

  /// Whether it is done, going on or still to come.
  final LedgerTimelineState state;

  /// A mark of your own, such as a [LedgerWorkMark]; null shows the [state].
  ///
  /// A screen reader then reads this mark and not the [state].
  final Widget? mark;
}

/// What happened to something, in order, such as to a payment that was sent.
///
/// ```dart
/// LedgerTimeline(entries: const [LedgerTimelineEntry(when: 'Oct 26', title: 'Sent'), LedgerTimelineEntry(when: 'Oct 28', title: 'Cleared', state: LedgerTimelineState.current)])
/// ```
class LedgerTimeline extends StatelessWidget {
  /// The [entries] below each other.
  const LedgerTimeline({required this.entries, this.style, super.key});

  /// The entries, the oldest first.
  final List<LedgerTimelineEntry> entries;

  /// Its style, over [LedgerComponentThemes.timeline].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<LedgerTimelineEntry>('entries', entries));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.timeline], const {});
    final mark = so.sized(BoxConstraints.tight(const Size.square(_mark)));
    final words = LedgerLocalizations.of(context);
    final hasMarks = entries.any((e) => e.mark != null);
    // A mark of the app's own grows with the text, and its room with it.
    final grown = MediaQuery.textScalerOf(context).scale(_markRoom) / _markRoom;
    final middle = (_markTop + _mark / 2) * grown;
    final markRoom = _markRoom * grown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          _heard(
            e,
            words,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LedgerSpacing.s12,
                children: [
                  SizedBox(
                    width: hasMarks
                        ? math.max(mark.minWidth, markRoom)
                        : mark.minWidth,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // The rule to the next mark, inked when this one is
                        // done.
                        if (i < entries.length - 1)
                          Positioned(
                            top: e.mark == null
                                ? _markTop + mark.minHeight
                                : middle + markRoom / 2 + 2,
                            bottom: entries[i + 1].mark == null
                                ? 0
                                : markRoom / 2 - middle + 2,
                            child: SizedBox(
                              width: e.state == LedgerTimelineState.done
                                  ? 2
                                  : 1,
                              child: ColoredBox(
                                color: e.state == LedgerTimelineState.done
                                    ? so.foregroundColor ?? t.textPrimary
                                    : so.sideColor ?? t.border,
                              ),
                            ),
                          ),
                        if (e.mark case final own?)
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 2 * middle,
                            child: OverflowBox(
                              maxWidth: double.infinity,
                              maxHeight: double.infinity,
                              child: own,
                            ),
                          )
                        else
                          Positioned(
                            top: _markTop,
                            child: Container(
                              constraints: mark,
                              decoration:
                                  LedgerStyleOf(
                                    [style, t.components.timeline],
                                    {
                                      if (e.state == LedgerTimelineState.done)
                                        WidgetState.selected,
                                      if (e.state ==
                                          LedgerTimelineState.upcoming)
                                        WidgetState.disabled,
                                    },
                                  ).paper(
                                    BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: e.state == LedgerTimelineState.done
                                          ? t.textPrimary
                                          : t.surface,
                                      border: Border.all(
                                        color:
                                            e.state ==
                                                LedgerTimelineState.upcoming
                                            ? t.border
                                            : t.textPrimary,
                                        width:
                                            e.state ==
                                                LedgerTimelineState.current
                                            ? 2
                                            : 1,
                                      ),
                                    ),
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                          so.padding(Directionality.of(context)) ??
                          EdgeInsets.only(
                            bottom: i < entries.length - 1
                                ? LedgerSpacing.s20
                                : 0,
                          ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: LedgerSpacing.s2,
                        children: [
                          Text(
                            upperCaseFor(
                              e.when,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: e.when,
                            style: so.textStyleOver(
                              t.meta.colored(t.textTertiary),
                            ),
                          ),
                          Text(
                            e.title,
                            style: so.textStyleOver(
                              t.rowTitle.colored(
                                e.state == LedgerTimelineState.upcoming
                                    ? t.textSecondary
                                    : t.textPrimary,
                              ),
                            ),
                          ),
                          if (e.note case final n?)
                            Text(
                              n,
                              style: so.textStyleOver(
                                t.bodySmall.colored(t.textSecondary),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // Read whole, as one entry: with the state's word, or a mark's own.
  static Widget _heard(
    LedgerTimelineEntry e,
    LedgerLocalizations words,
    Widget child,
  ) => e.mark != null
      ? Semantics(container: true, child: MergeSemantics(child: child))
      : Semantics(
          container: true,
          label: [
            e.title,
            e.when,
            ?e.note,
            switch (e.state) {
              LedgerTimelineState.done => words.timelineDone,
              LedgerTimelineState.current => words.timelineUnderWay,
              LedgerTimelineState.upcoming => words.timelineToCome,
            },
          ].join(', '),
          excludeSemantics: true,
          child: child,
        );

  static const double _mark = 12;

  /// The width there is for a mark of your own.
  static const double _markRoom = 20;
  static const double _markTop = 3;
}
