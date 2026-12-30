import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../format.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/slots.dart';
import '../localizations.dart';
import '../theme.dart';
import 'pressable.dart';
import 'tag.dart';

/// Sizes of a history.
abstract final class _ActivityMetrics {
  static const double timeColumn = 92;
  static const double gap = 10;
  static const double pad = 7;
  static const double dot = 6;
  static const double mark = 18;
}

/// The history of something: what happened and when, with one [MinimalActivity]
/// in each row.
///
/// ```dart
/// MinimalTimeline(entries: [MinimalActivity(at: DateTime(2026, 8, 28, 7, 12), text: 'Marked done')])
/// ```
class MinimalTimeline extends StatelessWidget {
  /// A history of [entries].
  const MinimalTimeline({
    super.key,
    required this.entries,
    this.emptyLabel,
    this.style,
  });

  /// The entries, in the order they are shown; usually the newest first.
  final List<MinimalActivity> entries;

  /// Shown when there are no entries; [MinimalLocalizations.noActivity] when
  /// null.
  final Widget? emptyLabel;

  /// Its style, over [MinimalComponentThemes.timeline]. A `backgroundColor` or
  /// a `shape` puts a frame around all entries; `foregroundColor` and
  /// `textStyle` are for [emptyLabel].
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize`, `iconSize`,
  /// `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.timeline], const {});
    if (entries.isEmpty) {
      return so.group(
        context,
        t,
        Padding(
          padding: const EdgeInsets.symmetric(vertical: _ActivityMetrics.pad),
          child: minimalText(
            emptyLabel ?? Text(MinimalLocalizations.of(context).noActivity),
            style: so.text(
              t.bodySmall,
              so.foregroundColor ?? t.mutedForeground,
            ),
          ),
        ),
        own: null,
      );
    }
    return so.group(
      context,
      t,
      _DotSlot(
        kept: entries.any((entry) => entry.tone != null),
        marked: entries.any((entry) => entry.mark != null),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...entries.take(entries.length - 1),
            _LastEntry(child: entries.last),
          ],
        ),
      ),
      own: null,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalActivity>('entries', entries))
      ..add(
        DiagnosticsProperty<Widget>(
          'emptyLabel',
          emptyLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Marks the last entry, which has no line below it.
class _LastEntry extends InheritedWidget {
  const _LastEntry({required super.child});

  static bool marks(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LastEntry>() != null;

  @override
  bool updateShouldNotify(_LastEntry oldWidget) => false;
}

/// Whether the entries keep room for a dot or a mark, so that their texts line
/// up.
class _DotSlot extends InheritedWidget {
  const _DotSlot({
    required this.kept,
    required this.marked,
    required super.child,
  });

  final bool kept;
  final bool marked;

  static bool keptIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DotSlot>()?.kept ?? false;

  static bool markedIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DotSlot>()?.marked ?? false;

  @override
  bool updateShouldNotify(_DotSlot oldWidget) =>
      kept != oldWidget.kept || marked != oldWidget.marked;
}

/// An entry of a [MinimalTimeline]: when something happened, what, and
/// optionally who did it.
///
/// Give a number, a date or an id in it as [figure], which is shown in Geist
/// Mono after [text].
///
/// ```dart
/// MinimalActivity(at: DateTime(2026, 8, 27, 7, 40), text: 'Marked done', detail: 'note added')
/// ```
class MinimalActivity extends StatelessWidget {
  /// An entry that says [text], from [at].
  const MinimalActivity({
    super.key,
    required this.at,
    required this.text,
    this.figure,
    this.actor,
    this.detail,
    this.tone,
    this.mark,
    this.stamp,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// When it happened.
  final DateTime at;

  /// What happened.
  final String text;

  /// A number, a date or an id after [text], in Geist Mono: the `25 Sep` of
  /// `set it due 25 Sep`.
  final String? figure;

  /// Who did it, shown first: `Ana marked done`.
  final String? actor;

  /// A note at the end, such as `note added`.
  final String? detail;

  /// The colour of a dot before the text; null for none.
  final MinimalTone? tone;

  /// Something of your own before the text, such as a [MinimalStatusIcon.work].
  final Widget? mark;

  /// The time as text; [MinimalFormat.stamp] of [at] when null.
  final String? stamp;

  /// Called when pressed; null for an entry that can't be pressed.
  final VoidCallback? onPressed;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.activity]. `side` is the line
  /// below it, `foregroundColor` and `textStyle` are for [text].
  ///
  /// Doesn't use `iconSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.activity], const {});
    final OutlinedBorder? face = so.shaped
        ? so.outline(t, RawCorner.small)
        : null;
    final lift = so.lift(t, null);
    final scaler = MediaQuery.textScalerOf(context);
    final when = stamp ?? MinimalFormat.stamp(context, at);
    final actor = this.actor;
    final detail = this.detail;
    final figure = this.figure;
    final tone = this.tone;
    final slot = tone != null || _DotSlot.keptIn(context);
    final event = so.textStyle == null && so.foregroundColor == null
        ? t.bodySmall
        : so.text(
            t.bodySmall,
            so.foregroundColor ?? t.bodySmall.color ?? t.foreground,
          );
    // Data, written left to right whatever the line's direction
    // (`28 Aug 09:06` keeps its order in Arabic), at its column's start.
    final stampText = Text(
      when,
      style: t.mono.c(t.mutedForeground),
      textDirection: TextDirection.ltr,
      textAlign: Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.left,
      maxLines: 1,
      overflow: TextOverflow.clip,
      softWrap: false,
    );
    final words = Text.rich(
      TextSpan(
        children: [
          // The dot rides the first line, centred on it; in a log
          // with dots, an entry without one keeps its slot empty.
          if (slot)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: MinimalSpacing.s8,
                ),
                child: tone == null
                    ? const SizedBox.square(dimension: _ActivityMetrics.dot)
                    : Container(
                        width: _ActivityMetrics.dot,
                        height: _ActivityMetrics.dot,
                        decoration: BoxDecoration(
                          color: t.tone(tone).indicator,
                          shape: BoxShape.circle,
                        ),
                      ),
              ),
            ),
          if (actor != null) TextSpan(text: '$actor ', style: event.medium),
          TextSpan(text: text, style: event),
          if (figure != null) ...[
            TextSpan(text: ' ', style: event),
            TextSpan(
              text: figure,
              style: t.mono.copyWith(
                fontSize: event.fontSize,
                height: event.height,
                color: event.color,
              ),
            ),
          ],
          // The dot holds to the word before it, so a wrapped
          // detail never starts its line with the dot.
          if (detail != null)
            TextSpan(
              text: ' · $detail',
              style: t.bodySmall.c(t.mutedForeground),
            ),
        ],
      ),
    );
    final marked = mark != null || _DotSlot.markedIn(context);
    // The mark on the middle of the first line. It is heard, the words are
    // said in the entry's own sentence.
    final eventText = !marked
        ? words
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: MinimalSpacing.s8,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: scaler.scale(_ActivityMetrics.mark),
                  minHeight: scaler.scale(event.fontSize!) * event.height!,
                ),
                child: Center(widthFactor: 1, heightFactor: 1, child: mark),
              ),
              Expanded(child: ExcludeSemantics(child: words)),
            ],
          );
    // From 160% text the stamp stands over its event rather than
    // squeeze it into what the grown time column leaves.
    final stacked = scaler.scale(10) / 10 >= MinimalChromeMetrics.rowStackScale;
    final last = _LastEntry.marks(context);
    final ruled = last
        ? null
        : BoxDecoration(border: Border(bottom: so.rule(t.rule)));
    final faced = so.backgroundColor != null || face != null || lift != null;
    // An entry that opens stands at least the tap floor (40 at a finger),
    // its lines centred in it.
    final box = so.boxConstraints(
      onPressed == null
          ? null
          : BoxConstraints(minHeight: minimalTapTargetHeight(context)),
    );
    final row = Container(
      constraints: box == const BoxConstraints() ? null : box,
      alignment: onPressed == null ? null : AlignmentDirectional.centerStart,
      padding:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(vertical: _ActivityMetrics.pad),
      decoration: faced
          ? minimalFrame(
              face ?? const RoundedRectangleBorder(),
              fill: so.backgroundColor,
              shadows: lift,
            )
          : ruled,
      foregroundDecoration: faced ? ruled : null,
      // The 12 px stamp and the 13 px event share the first line's
      // baseline, whatever the type scale.
      child: stacked
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(child: stampText),
                eventText,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                SizedBox(
                  width: scaler.scale(_ActivityMetrics.timeColumn),
                  child: ExcludeSemantics(child: stampText),
                ),
                const SizedBox.square(dimension: _ActivityMetrics.gap),
                Expanded(child: eventText),
              ],
            ),
    );
    final what = figure == null ? text : '$text $figure';
    final announced = [when, ?actor, what, ?detail].join(', ');
    final heard = marked ? row : ExcludeSemantics(child: row);
    if (onPressed == null) {
      return Semantics(container: true, label: announced, child: heard);
    }
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      shape: face ?? t.shapes.mark,
      style: so.press,
      // Reaching past the words, the ring stays inside the reach, clear of
      // a card's edge.
      outset: MinimalFieldMetrics.rowReach,
      focusInside: true,
      semanticLabel: announced,
      child: heard,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('at', at))
      ..add(StringProperty('text', text))
      ..add(StringProperty('figure', figure, defaultValue: null))
      ..add(StringProperty('actor', actor, defaultValue: null))
      ..add(StringProperty('detail', detail, defaultValue: null))
      ..add(EnumProperty<MinimalTone>('tone', tone, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('mark', mark, defaultValue: null))
      ..add(StringProperty('stamp', stamp, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
