/// [StudioStat] and [StudioMessageBubble].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'charts.dart';
import 'glyphs.dart';
import 'panel.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatRunPosition, RawChatStatus, RawStatGroup, RawStatValuePart;

/// A number for a dashboard, with its name, how much it changed, a small line
/// chart and a note.
///
/// [delta] is how much it changed and [deltaUp] in which direction. [deltaGood]
/// decides the colour: set it to false for a rise that is bad, as of errors. A
/// screen reader reads all of it as one.
///
/// Put several in a [RawStatGroup], which gives their numbers one size.
///
/// ```dart
/// StudioStat(label: 'Revenue', value: r'$12,400', delta: '12%', detail: 'vs last month')
/// ```
///
/// {@category Display}
class StudioStat extends StatelessWidget {
  /// The number [value], called [label].
  const StudioStat({
    super.key,
    required this.label,
    required this.value,
    this.valueParts,
    this.delta,
    this.deltaUp = true,
    this.deltaGood,
    this.detail,
    this.footnote,
    this.history,
    this.historySummary,
  });

  /// What the number is.
  final String label;

  /// The number as text, as `\$12,400` or `7h 45m`.
  final String value;

  /// The number in parts, so that a unit can be smaller, as `7`, `h`, ` 45` and
  /// `m`; null shows [value]. A screen reader reads [value].
  final List<RawStatValuePart>? valueParts;

  /// How much it changed, as `12%`. The sign comes from [deltaUp].
  final String? delta;

  /// Whether it went up.
  final bool deltaUp;

  /// Whether the change is good; null means that going up is.
  final bool? deltaGood;

  /// What the change is compared with, as `vs last month`, or another short
  /// text.
  final String? detail;

  /// A note at the bottom, as `Updated 5 min ago`.
  final String? footnote;

  /// Earlier values for a small line chart, the oldest first.
  final List<double>? history;

  /// What the line chart shows, for a screen reader, as `rising for 6 weeks`.
  final String? historySummary;

  @override
  Widget build(BuildContext context) {
    final signed = delta;
    return RawStat(
      label: label,
      value: value,
      valueParts: valueParts,
      change: signed?.replaceFirst(RegExp(r'^[+\-−±]\s*'), ''),
      trend: signed == null
          ? null
          : deltaUp
          ? RawStatTrend.up
          : RawStatTrend.down,
      // deltaGood owns the colour: a rise is good unless it says otherwise.
      increaseIsPositive: (deltaGood ?? deltaUp) == deltaUp,
      comparison: detail,
      footnote: footnote,
      history: history,
      historySummary: historySummary,
      builder: _drawn,
    );
  }

  Widget _drawn(BuildContext context, RawStatDetails d) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final figure = type.readout.copyWith(fontSize: 24, height: 28 / 24);
    final unit = figure.copyWith(
      fontSize: figure.fontSize! * 0.6,
      letterSpacing: 0,
      color: c.legendMuted,
    );
    final tone = switch (d.sentiment) {
      RawStatSentiment.positive => c.legend,
      RawStatSentiment.negative => c.dangerLegend,
      RawStatSentiment.neutral => c.legendMuted,
    };
    final signed = d.signedChange;
    final note = d.comparison;
    final series = d.history;
    final foot = d.footnote;
    return StudioPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          StudioLegend(Text(d.label)),
          const SizedBox(height: 6.0),
          StudioDisplay(
            readout: true,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: RawStatValue(
              fit: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    for (final part in d.valueParts)
                      TextSpan(
                        text: part.text,
                        style: part.isUnit ? unit : null,
                      ),
                  ],
                ),
                style: figure,
              ),
            ),
          ),
          if (signed != null || note != null) ...[
            const SizedBox(height: 6.0),
            Wrap(
              spacing: 6.0 * 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (signed != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TrendMark(up: d.trend == RawStatTrend.up, color: tone),
                      const SizedBox(width: 6.0),
                      Flexible(
                        child: Text(
                          signed,
                          style: type.label
                              .copyWith(fontWeight: FontWeight.w600)
                              .copyWith(color: tone),
                        ),
                      ),
                    ],
                  ),
                if (note != null)
                  Text(
                    note,
                    style: type.secondary.copyWith(color: c.legendMuted),
                  ),
              ],
            ),
          ],
          if (series.length > 1) ...[
            const SizedBox(height: 6.0 * 2),
            LayoutBuilder(
              builder: (context, box) => StudioSparkline(
                values: series,
                semanticLabel: d.label,
                width: box.maxWidth,
              ),
            ),
          ],
          if (foot != null) ...[
            const SizedBox(height: 6.0 * 2),
            Text(foot, style: type.secondary.copyWith(color: c.legendMuted)),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(
        IterableProperty<RawStatValuePart>(
          'valueParts',
          valueParts,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('delta', delta, defaultValue: null))
      ..add(FlagProperty('deltaUp', value: deltaUp, ifFalse: 'deltaUp: false'))
      ..add(
        DiagnosticsProperty<bool>('deltaGood', deltaGood, defaultValue: null),
      )
      ..add(StringProperty('detail', detail, defaultValue: null))
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      );
  }
}

/// A small triangle that points up or down, in the colour of the change.
class _TrendMark extends StatelessWidget {
  const _TrendMark({required this.up, required this.color});

  final bool up;

  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(8);
    return CustomPaint(
      size: Size(size, size),
      painter: _TrendPainter(up: up, color: color),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({required this.up, required this.color});

  final bool up;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = math.min(size.height, w * 0.87);
    final top = (size.height - h) / 2;
    final path = up
        ? (Path()
            ..moveTo(w / 2, top)
            ..lineTo(w, top + h)
            ..lineTo(0, top + h))
        : (Path()
            ..moveTo(0, top)
            ..lineTo(w, top)
            ..lineTo(w / 2, top + h));
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.up != up || old.color != color;
}

/// A message in a chat, at most four fifths of the width wide. [position] says
/// where it stands in a run of messages from one sender: the name stands above
/// the first and the time below the last.
///
/// For a list, [RawChatMessage.runPositionsOf] finds the positions, and
/// [RawChatMessage.breaksOf] where a time belongs between the messages. A
/// screen reader reads each message as one sentence.
///
/// ```dart
/// StudioMessageBubble(text: 'On my way', sender: 'Ana', time: sentAt)
/// ```
///
/// {@category Display}
class StudioMessageBubble extends StatelessWidget {
  /// A message with [text].
  const StudioMessageBubble({
    super.key,
    required this.text,
    this.outgoing = false,
    this.position = RawChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
  });

  /// The message.
  final String text;

  /// Whether the user sent it. It then stands at the end, on a surface in the
  /// accent colour.
  final bool outgoing;

  /// Its place in a run of messages from one sender.
  final RawChatRunPosition position;

  /// Who sent it, shown above the first message of a run from someone else.
  final String? sender;

  /// When it was sent, shown below the last message of a run.
  final DateTime? time;

  /// Whether a sent message is on its way, was delivered or read, or failed,
  /// shown below the last message of a run.
  final RawChatStatus? status;

  /// Called by the button to send a failed message again; null shows no button.
  final VoidCallback? onRetry;

  /// Whether the time is shown on a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) => RawChatMessage(
    side: outgoing ? RawChatSide.outgoing : RawChatSide.incoming,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    onRetry: onRetry,
    alwaysUse24HourFormat: alwaysUse24HourFormat,
    builder: _drawn,
  );

  Widget _drawn(BuildContext context, RawChatMessageDetails d) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final quiet = d.isFailed ? c.dangerLegend : c.legendMuted;
    final glyph = switch (d.status) {
      RawChatStatus.sending => RawGlyph.clock,
      RawChatStatus.sent ||
      RawChatStatus.delivered ||
      RawChatStatus.read => RawGlyph.check,
      RawChatStatus.failed => RawGlyph.error,
      null => null,
    };
    final meta = [?d.timeLabel, ?d.statusLabel];
    final name = sender;
    final retry = d.retry;
    final ink = d.isOutgoing ? c.readoutLit : c.onDisplay;
    return Padding(
      padding: EdgeInsets.only(bottom: d.closesRun ? 14.0 : 6.0),
      child: FractionallySizedBox(
        widthFactor: 0.8,
        alignment: d.alignment,
        child: Align(
          alignment: d.alignment,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: d.isOutgoing
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (!d.isOutgoing && d.opensRun && name != null)
                Padding(
                  // On the bubble's edge, as the time under the run: one
                  // edge for the words round a run.
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: Text(
                    name,
                    style: type.caption.copyWith(color: c.legendMuted),
                  ),
                ),
              StudioDisplay(
                readout: d.isOutgoing,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Text(text, style: type.body.copyWith(color: ink)),
              ),
              if (d.closesRun && (meta.isNotEmpty || glyph != null))
                Padding(
                  // On the bubble's edge, under its start (its end for one
                  // sent): set in, it lined up with neither the bubble nor the
                  // sender's name.
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Wrap(
                    spacing: 6.0,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (meta.isNotEmpty)
                        Text(
                          meta.join(' · '),
                          style: type.caption
                              .copyWith(color: c.legendMuted)
                              .copyWith(color: quiet),
                        ),
                      if (glyph != null)
                        StudioGlyph(
                          glyph,
                          size: 14,
                          color: d.status == RawChatStatus.read
                              ? c.legend
                              : quiet,
                        ),
                    ],
                  ),
                ),
              if (retry != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: StudioButton(
                    Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
                    onPressed: retry,
                  ),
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
      ..add(StringProperty('text', text))
      ..add(FlagProperty('outgoing', value: outgoing, ifTrue: 'outgoing'))
      ..add(
        EnumProperty<RawChatRunPosition>(
          'position',
          position,
          defaultValue: RawChatRunPosition.single,
        ),
      )
      ..add(StringProperty('sender', sender, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('time', time, defaultValue: null))
      ..add(EnumProperty<RawChatStatus>('status', status, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<bool>(
          'alwaysUse24HourFormat',
          alwaysUse24HourFormat,
          defaultValue: null,
        ),
      );
  }
}
