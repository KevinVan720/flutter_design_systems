/// A message in a chat.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'context_menu.dart' show RawContextMenu;
import 'date_field.dart' show RawTimeOfDay;
import 'internal/chat_semantics.dart';
import 'localizations.dart';
import 'pressable.dart' show RawButton;

/// Who sent a [RawChatMessage].
///
/// {@category Data display}
enum RawChatSide {
  /// Someone else; it is at the start.
  incoming,

  /// The user of the app; it is at the end.
  outgoing,
}

/// Where a [RawChatMessage] is among messages that follow each other from the
/// same sender.
///
/// {@category Data display}
enum RawChatRunPosition {
  /// It is the only one.
  single,

  /// It is the first.
  first,

  /// It is between the first and the last.
  middle,

  /// It is the last.
  last,
}

/// What happened to a [RawChatMessage] that the user sent.
///
/// {@category Data display}
enum RawChatStatus {
  /// It is being sent.
  sending,

  /// It was sent.
  sent,

  /// It arrived.
  delivered,

  /// It was read.
  read,

  /// It couldn't be sent. Offer to send it again.
  failed,
}

/// What a [RawChatMessage]'s builder gets to draw it.
///
/// {@category Data display}
@immutable
class RawChatMessageDetails {
  /// Made by the message.
  const RawChatMessageDetails({
    required this.side,
    required this.position,
    required this.status,
    required this.statusLabel,
    required this.timeLabel,
    required this.retry,
  });

  /// Who sent it.
  final RawChatSide side;

  /// Where it is among the messages of the same sender, such as to round only
  /// the outer corners.
  final RawChatRunPosition position;

  /// What happened to it; null for a message from someone else, or when none
  /// was given.
  final RawChatStatus? status;

  /// The [status] as text, such as "Read"; null without a status.
  final String? statusLabel;

  /// The time as text, such as "9:41 AM"; null without a time.
  final String? timeLabel;

  /// Sends a failed message again; null for any other.
  ///
  /// Give it to a [RawButton] unchanged (`onPressed: details.retry`), so that a
  /// screen reader finds the button. For any other button, use the name
  /// [RawWidgetsLocalizations.retryButtonLabel].
  final VoidCallback? retry;

  /// Whether the user of the app sent it.
  bool get isOutgoing => side == RawChatSide.outgoing;

  /// Whether to show the sender's name and picture, as on the first message.
  bool get opensRun =>
      position == RawChatRunPosition.single ||
      position == RawChatRunPosition.first;

  /// Whether to show the time and the status, as on the last message.
  bool get closesRun =>
      position == RawChatRunPosition.single ||
      position == RawChatRunPosition.last;

  /// Whether it couldn't be sent.
  bool get isFailed => status == RawChatStatus.failed;

  /// Where it is across the width: at the end for the user's messages, and
  /// otherwise at the start.
  AlignmentDirectional get alignment => isOutgoing
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;
}

/// Builds a [RawChatMessage].
///
/// {@category Data display}
typedef RawChatMessageBuilder = Widget Function(
  BuildContext context,
  RawChatMessageDetails details,
);

/// A message in a chat. [builder] draws its bubble, time and status, and a
/// screen reader reads it as one sentence.
///
/// [runPositionsOf] finds the [position] of each message among those of the
/// same sender, and [breaksOf] where to put a heading with the time.
///
/// Draw a button with [RawChatMessageDetails.retry] for a failed message. For a
/// menu, such as to copy it, put a [RawContextMenu] round it.
///
/// ```dart
/// RawChatMessage(
///   side: RawChatSide.outgoing,
///   text: 'See you at six',
///   status: RawChatStatus.read,
///   builder: (context, details) => const Text('See you at six'),
/// )
/// ```
///
/// {@category Data display}
class RawChatMessage extends StatelessWidget {
  /// A message with [text], from [side].
  const RawChatMessage({
    super.key,
    required this.side,
    required this.text,
    required this.builder,
    this.position = RawChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
  });

  /// Who sent it.
  final RawChatSide side;

  /// The text for a screen reader, or a description of what the message shows,
  /// such as "Photo".
  final String text;

  /// Builds the message.
  final RawChatMessageBuilder builder;

  /// Where it is among the messages of the same sender ([runPositionsOf]).
  final RawChatRunPosition position;

  /// The name of the sender for a screen reader, such as "Ana"; null for none.
  /// Not used for the user's own messages, which start with "You".
  final String? sender;

  /// When it was sent; null for no time.
  final DateTime? time;

  /// What happened to a message of the user; null for no status. Not used for a
  /// message from someone else.
  final RawChatStatus? status;

  /// Sends a failed message again; null doesn't offer it.
  final VoidCallback? onRetry;

  /// Whether the [time] is written as 21:41 and not 9:41 PM; null follows the
  /// device.
  final bool? alwaysUse24HourFormat;

  /// What a screen reader reads in place of the sentence with the sender, the
  /// [text], the time and the status; null reads that one.
  final String? semanticLabel;

  /// Where each of [messages], in the order they were sent, is among those of
  /// the same sender.
  ///
  /// Messages belong together when each is at most [within] after the one
  /// before, with no heading between them ([breaksOf]).
  static List<RawChatRunPosition> runPositionsOf<T>(
    List<T> messages, {
    required Object? Function(T message) senderOf,
    required DateTime Function(T message) timeOf,
    Duration within = const Duration(minutes: 5),
    Duration breakAfter = const Duration(hours: 1),
  }) {
    final breaks = breaksOf(messages, timeOf: timeOf, after: breakAfter);
    bool joins(int i) =>
        i > 0 &&
        i < messages.length &&
        !breaks[i] &&
        senderOf(messages[i]) == senderOf(messages[i - 1]) &&
        timeOf(messages[i]).difference(timeOf(messages[i - 1])) <= within;
    return [
      for (var i = 0; i < messages.length; i++)
        switch ((joins(i), joins(i + 1))) {
          (false, false) => RawChatRunPosition.single,
          (false, true) => RawChatRunPosition.first,
          (true, true) => RawChatRunPosition.middle,
          (true, false) => RawChatRunPosition.last,
        },
    ];
  }

  /// Whether to put a heading with the time before each of [messages], in the
  /// order they were sent: before the first, the first of a day, and any that
  /// comes [after] or more after the one before.
  static List<bool> breaksOf<T>(
    List<T> messages, {
    required DateTime Function(T message) timeOf,
    Duration after = const Duration(hours: 1),
  }) => [
    for (var i = 0; i < messages.length; i++)
      i == 0 ||
          !_sameDay(timeOf(messages[i]), timeOf(messages[i - 1])) ||
          timeOf(messages[i]).difference(timeOf(messages[i - 1])) >= after,
  ];

  static bool _sameDay(DateTime a, DateTime b) {
    final x = a.toLocal();
    final y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final outgoing = side == RawChatSide.outgoing;
    final state = outgoing ? status : null;
    final statusLabel = switch (state) {
      RawChatStatus.sending => l.chatMessageSendingLabel,
      RawChatStatus.sent => l.chatMessageSentLabel,
      RawChatStatus.delivered => l.chatMessageDeliveredLabel,
      RawChatStatus.read => l.chatMessageReadLabel,
      RawChatStatus.failed => l.chatMessageFailedLabel,
      null => null,
    };
    final at = time;
    final timeLabel = at == null
        ? null
        : l.formatTimeOfDay(
            RawTimeOfDay.fromDateTime(at.toLocal()),
            alwaysUse24HourFormat:
                alwaysUse24HourFormat ??
                MediaQuery.maybeAlwaysUse24HourFormatOf(context) ??
                false,
          );
    final retry = state == RawChatStatus.failed ? onRetry : null;
    final details = RawChatMessageDetails(
      side: side,
      position: position,
      status: state,
      statusLabel: statusLabel,
      timeLabel: timeLabel,
      retry: retry,
    );
    final who = outgoing ? l.chatMessageFromYouLabel : sender;
    return ChatMessageSemantics(
      label:
          semanticLabel ??
          [?who, text, ?timeLabel, ?statusLabel].join(l.listSeparator),
      retryLabel: l.retryButtonLabel,
      retry: retry,
      child: ChatRetryScope(
        retry: retry,
        // A builder of its own, so the scope is round what it looks up.
        child: Builder(builder: (context) => builder(context, details)),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(ObjectFlagProperty<RawChatMessageBuilder>.has('builder', builder))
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
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour clock',
          ifFalse: '12-hour clock',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
