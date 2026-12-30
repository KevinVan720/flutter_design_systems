/// A number with its change, and a message in a chat.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'charts.dart';
import 'lists.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatRunPosition, RawChatStatus, RawStatGroup, RawStatValuePart;

/// A number with a label, as on a dashboard. It can also show its change and a
/// small chart.
///
/// Put several in a [RawStatGroup], so that their numbers have the same size.
///
/// ```dart
/// LacquerStat(label: 'Revenue', value: r'$12,400', delta: '12%', detail: 'vs last month')
/// ```
///
/// {@category Display}
class LacquerStat extends StatelessWidget {
  /// The number [value] with [label].
  const LacquerStat({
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

  /// The number as text, with its unit.
  final String value;

  /// The number in parts, so that a unit can be smaller, as `7`, `h`, ` 45` and
  /// `m`; null shows [value]. A screen reader reads [value].
  final List<RawStatValuePart>? valueParts;

  /// How much it changed, as text without a sign.
  final String? delta;

  /// Whether it went up.
  final bool deltaUp;

  /// Whether the change is good, which sets its colour; null takes [deltaUp].
  final bool? deltaGood;

  /// What the change is compared with, such as "vs last month".
  final String? detail;

  /// A note below it.
  final String? footnote;

  /// Earlier values for a small line chart, the oldest first.
  final List<double>? history;

  /// What a screen reader reads about the [history].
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
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final figure = type.display.copyWith(
      color: c.text,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final unit = figure.copyWith(
      fontSize: figure.fontSize! * 0.6,
      letterSpacing: 0,
      color: c.textMuted,
    );
    final tone = switch (d.sentiment) {
      RawStatSentiment.positive => c.success,
      RawStatSentiment.negative => c.danger,
      RawStatSentiment.neutral => c.textMuted,
    };
    final signed = d.signedChange;
    final note = d.comparison;
    final series = d.history;
    final foot = d.footnote;
    return LacquerCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(d.label, style: type.label.copyWith(color: c.textMuted)),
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
                          style: type.secondary
                              .copyWith(
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              )
                              .copyWith(color: tone),
                        ),
                      ),
                    ],
                  ),
                if (note != null) Text(note, style: type.secondary),
              ],
            ),
          ],
          if (series.length > 1) ...[
            const SizedBox(height: 4.0 * 2),
            LacquerSparkline(
              values: series,
              semanticLabel: d.label,
              height: 32,
            ),
          ],
          if (foot != null) ...[
            const SizedBox(height: 4.0 * 2),
            Text(foot, style: type.secondary),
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

/// A message in a chat: yours at the end, another person's at the start.
///
/// Several in a row from one person look like one block when [position] is set;
/// [RawChatMessage.runPositionsOf] works it out for a list.
///
/// ```dart
/// LacquerMessageBubble(text: 'On my way', sender: 'Ana', time: sentAt)
/// ```
///
/// {@category Display}
class LacquerMessageBubble extends StatelessWidget {
  /// A message that says [text].
  const LacquerMessageBubble({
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

  /// Whether it is yours.
  final bool outgoing;

  /// Its place among several in a row from one person.
  final RawChatRunPosition position;

  /// Who sent it, shown above the first of several in a row; not for your own.
  final String? sender;

  /// When it was sent, shown below the last of several in a row.
  final DateTime? time;

  /// What became of your own message, such as sent or read, shown below the
  /// last of several in a row.
  final RawChatStatus? status;

  /// Called by a button that sends a failed message again; null shows no
  /// button.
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
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final round = Radius.circular(
      theme.shapeScheme.corners.radius(RawCorner.medium),
    );
    final tight = Radius.circular(math.min(2, round.x));
    // The sender's side tightens where the run goes on.
    final top = d.opensRun ? round : tight;
    final bottom = d.closesRun ? round : tight;
    final radius = BorderRadiusDirectional.only(
      topStart: d.isOutgoing ? round : top,
      bottomStart: d.isOutgoing ? round : bottom,
      topEnd: d.isOutgoing ? top : round,
      bottomEnd: d.isOutgoing ? bottom : round,
    );
    final quiet = d.isFailed ? c.danger : c.textMuted;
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
    final ink = d.isOutgoing ? c.onLacquer : c.text;
    return Padding(
      padding: EdgeInsets.only(bottom: d.closesRun ? 14.0 : 3.0),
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
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Text(
                    name,
                    style: type.label.copyWith(color: c.textMuted),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: d.isOutgoing ? c.lacquer : c.raised,
                  border: Border.all(
                    color: d.isOutgoing ? c.metal : c.line,
                    width: theme.stroke,
                  ),
                  borderRadius: radius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Text(text, style: type.body.copyWith(color: ink)),
                ),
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
                          style: type.secondary.copyWith(color: quiet),
                        ),
                      if (glyph != null)
                        lacquerGlyph(
                          context,
                          glyph,
                          size: 14,
                          color: d.status == RawChatStatus.read
                              ? c.metal
                              : quiet,
                        ),
                    ],
                  ),
                ),
              if (retry != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: LacquerButton(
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
