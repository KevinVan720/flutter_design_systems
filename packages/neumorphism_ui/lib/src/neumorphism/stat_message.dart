/// A number with its change, [NeumorphicStatTile], and a chat message,
/// [NeumorphicMessageBubble].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'helpers/part_layout.dart';

import 'chart.dart';
import 'controls.dart';
import 'frames.dart';
import 'helpers/icon_slot.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatRunPosition, RawChatStatus, RawStatGroup, RawStatValuePart;

/// A number that matters, with its label, how much it changed, a small line
/// chart and a note. For plain numbers beside each other, use
/// [NeumorphicStats].
///
/// Put a [RawStatGroup] round several of these beside each other, so that their
/// numbers have the same size.
///
/// ```dart
/// NeumorphicStatTile(label: 'Revenue', value: r'$12,400', delta: '12%', detail: 'vs last month')
/// ```
///
/// {@category Display}
class NeumorphicStatTile extends StatelessWidget {
  /// The number [value], called [label].
  const NeumorphicStatTile({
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

  /// The number as a text, such as "7h 45m".
  final String value;

  /// The number in pieces, so that its units are smaller, such as the "h" and
  /// the "m" of "7h 45m"; null shows [value]. A screen reader always reads
  /// [value].
  final List<RawStatValuePart>? valueParts;

  /// How much it changed, such as "12%", without a sign. [deltaUp] says in
  /// which direction.
  final String? delta;

  /// Whether it went up.
  final bool deltaUp;

  /// Whether the change is good, which decides its colour. Null is the same as
  /// [deltaUp]; set it to false for a rise that is bad, such as of costs.
  final bool? deltaGood;

  /// What the change is compared with, such as "vs last month", or another
  /// short text about the number.
  final String? detail;

  /// A text below everything, such as "Updated 5 min ago".
  final String? footnote;

  /// The values over time, the oldest first, for a small line chart.
  final List<double>? history;

  /// What a screen reader reads for the line chart, such as "rising for 6
  /// weeks".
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
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final type = t.textTheme;
    final figure = type.figure.copyWith(
      fontSize: 36,
      height: 40 / 36,
      color: c.text,
    );
    final unit = figure.copyWith(
      fontSize: figure.fontSize! * 0.6,
      letterSpacing: 0,
      color: c.textSecondary,
    );
    final tone = switch (d.sentiment) {
      RawStatSentiment.positive => c.pigmentText,
      RawStatSentiment.negative => c.danger,
      RawStatSentiment.neutral => c.textSecondary,
    };
    final signed = d.signedChange;
    final note = d.comparison;
    final series = d.history;
    final foot = d.footnote;
    return NeumorphicWell(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(d.label, style: type.micro),
          const SizedBox(height: 4.0),
          RawStatValue(
            fit: true,
            child: Text.rich(
              TextSpan(
                children: [
                  for (final part in d.valueParts)
                    TextSpan(text: part.text, style: part.isUnit ? unit : null),
                ],
              ),
              style: figure,
            ),
          ),
          if (signed != null || note != null) ...[
            const SizedBox(height: 4.0),
            Wrap(
              spacing: 4.0 * 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (signed != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TrendMark(up: d.trend == RawStatTrend.up, color: tone),
                      const SizedBox(width: 4.0),
                      Flexible(
                        child: Text(
                          signed,
                          style: type.caption
                              .copyWith(fontWeight: FontWeight.w700)
                              .copyWith(color: tone),
                        ),
                      ),
                    ],
                  ),
                if (note != null) Text(note, style: type.caption),
              ],
            ),
          ],
          if (series.length > 1) ...[
            const SizedBox(height: 4.0 * 2),
            LayoutBuilder(
              builder: (context, box) => NeumorphicSparkline(
                semanticLabel: d.label,
                values: series,
                width: box.maxWidth,
                height: 32,
              ),
            ),
          ],
          if (foot != null) ...[
            const SizedBox(height: 4.0 * 2),
            Text(foot, style: type.caption),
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

/// The triangle that shows whether the number went up or down.
class _TrendMark extends StatelessWidget {
  const _TrendMark({required this.up, required this.color});

  final bool up;

  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(8);
    return neumorphicOwnSize(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TrendPainter(up: up, color: color),
      ),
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
/// where it is in a run of messages from one sender: the name is above the
/// first, and the time and the status are below the last.
///
/// For a list of messages, get [position] from [RawChatMessage.runPositionsOf],
/// and the places for dates from [RawChatMessage.breaksOf].
///
/// ```dart
/// NeumorphicMessageBubble(text: 'On my way', sender: 'Ana', time: sentAt)
/// ```
///
/// {@category Display}
class NeumorphicMessageBubble extends StatelessWidget {
  /// A message with [text].
  const NeumorphicMessageBubble({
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

  /// Whether the user sent it. It is then at the end, with a tint of the accent
  /// colour.
  final bool outgoing;

  /// Its place in a run of messages from one sender.
  final RawChatRunPosition position;

  /// Who sent it, shown above the first message of a run from someone else.
  final String? sender;

  /// When it was sent, shown below the last message of a run.
  final DateTime? time;

  /// Whether a sent message is on its way, delivered, read or failed, shown
  /// below the last message of a run. Not used for a message from someone else.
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
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final type = t.textTheme;
    final round = Radius.circular(t.shapes.well);
    final tight = Radius.circular(math.min(t.shapes.least, t.shapes.well));
    // The sender's side tightens where the run goes on.
    final top = d.opensRun ? round : tight;
    final bottom = d.closesRun ? round : tight;
    final radius = BorderRadiusDirectional.only(
      topStart: d.isOutgoing ? round : top,
      bottomStart: d.isOutgoing ? round : bottom,
      topEnd: d.isOutgoing ? top : round,
      bottomEnd: d.isOutgoing ? bottom : round,
    );
    final quiet = d.isFailed ? c.danger : c.textSecondary;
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
    final ink = d.isOutgoing ? c.text : c.text;
    return Padding(
      padding: EdgeInsets.only(bottom: d.closesRun ? 16.0 : 6.0),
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
                  padding: const EdgeInsetsDirectional.only(
                    start: 14.0,
                    bottom: 4.0,
                  ),
                  child: Text(name, style: type.micro),
                ),
              NeumorphicSurface(
                cast: d.isOutgoing
                    ? NeumorphicSurfaceLevel.groove
                    : NeumorphicSurfaceLevel.part,
                live: d.isOutgoing,
                // The cast painter draws the shape without a text direction:
                // the run's tight corners are resolved here.
                shape: RoundedRectangleBorder(
                  borderRadius: radius.resolve(Directionality.of(context)),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Text(text, style: type.body.copyWith(color: ink)),
              ),
              if (d.closesRun && (meta.isNotEmpty || glyph != null))
                Padding(
                  // On the bubble's edge, under its start (its end for one
                  // sent): set in, it lined up with neither the bubble nor the
                  // sender's name.
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Wrap(
                    spacing: 4.0,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (meta.isNotEmpty)
                        Text(
                          meta.join(' · '),
                          style: type.micro.copyWith(color: quiet),
                        ),
                      if (glyph != null)
                        neumorphicGlyph(
                          context,
                          glyph,
                          size: 14,
                          color: d.status == RawChatStatus.read
                              ? c.pigmentText
                              : quiet,
                        ),
                    ],
                  ),
                ),
              if (retry != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: NeumorphicButton(
                    onPressed: retry,
                    child: Text(
                      RawWidgetsLocalizations.of(context).retryButtonLabel,
                    ),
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
