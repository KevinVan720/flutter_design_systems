import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Who wrote the message in an [AntChatBubble]: the user or somebody else.
///
/// {@category Data}
typedef AntChatSide = RawChatSide;

/// The place of an [AntChatBubble] among the messages that one person sent in a
/// row.
///
/// {@category Data}
typedef AntChatRunPosition = RawChatRunPosition;

/// Whether a message was sent, delivered or read, or has failed.
///
/// {@category Data}
typedef AntChatStatus = RawChatStatus;

/// A message in a conversation: the user's own at the end, those of others at
/// the start.
///
/// A failed one says so in red, with a link to send it again.
///
/// ```dart
/// AntChatBubble(
///   side: AntChatSide.outgoing,
///   text: 'I will bring the prints on Tuesday.',
///   time: message.time,
///   status: AntChatStatus.read,
/// )
/// ```
///
/// {@category Data}
class AntChatBubble extends StatelessWidget {
  /// A message with [text].
  const AntChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = AntChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Whether the user or somebody else wrote it; [AntChatSide.outgoing] is the
  /// user.
  final AntChatSide side;

  /// The text.
  final String text;

  /// Its place among the messages of one person in a row.
  /// [RawChatMessage.runPositionsOf] finds it for a whole list.
  final AntChatRunPosition position;

  /// The name of the other person, above the first message in a row.
  final String? sender;

  /// The time, below the last message in a row.
  final DateTime? time;

  /// Whether the user's message was sent, delivered or read, or has failed.
  final AntChatStatus? status;

  /// Called to send a failed message again; null shows no link for it.
  final VoidCallback? onRetry;

  /// Whether the time uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [AntThemeData.chatBubbleStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) => RawChatMessage(
    side: side,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    onRetry: onRetry,
    alwaysUse24HourFormat: alwaysUse24HourFormat,
    builder: (context, details) => LayoutBuilder(
      builder: (context, box) => Padding(
        padding: EdgeInsets.only(bottom: details.closesRun ? 16 : 4),
        child: Align(
          alignment: details.alignment,
          widthFactor: box.hasBoundedWidth ? null : 1,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: box.hasBoundedWidth ? box.maxWidth * 0.75 : 480,
            ),
            child: _message(context, details),
          ),
        ),
      ),
    ),
  );

  Widget _message(BuildContext context, RawChatMessageDetails details) {
    final part = AntPart(
      context,
      [style, AntTheme.of(context).chatBubbleStyle],
      {if (details.isFailed) WidgetState.error},
    );
    final c = part.colors;
    final mine = details.isOutgoing;
    final who = sender;
    final about = [?details.timeLabel, ?details.statusLabel].join(' · ');
    final retry = details.retry;
    final small = part.type.small.copyWith(color: c.textTertiary);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (!mine && details.opensRun && who != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(who, style: part.type.base.copyWith(color: c.text)),
          ),
        part.surface(
          AntFace(
            // Ant Design X has one grey for it at every width.
            fill: AntTheme.of(context).desktop.colors.fillSecondary,
            radius: part.corners.base * 2,
            line: details.isFailed ? c.error.border : null,
          ),
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(
                horizontal: part.metrics.base,
                vertical: part.metrics.sm,
              ),
            ),
            child: Text(
              text,
              style: part.text(
                part.type.base,
                part.ink(
                  mine && status == AntChatStatus.sending
                      ? c.textTertiary
                      : c.text,
                ),
              ),
            ),
          ),
        ),
        if (details.closesRun && (about.isNotEmpty || retry != null))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                if (details.isFailed)
                  AntIcon(
                    AntIcons.exclamationCircleFilled,
                    size: small.fontSize,
                    color: c.error.base,
                  ),
                if (about.isNotEmpty)
                  Text(
                    about,
                    style: details.isFailed
                        ? small.copyWith(color: c.error.base)
                        : small,
                  ),
                if (retry != null)
                  DefaultTextStyle(
                    style: small,
                    child: AntLink(
                      onPressed: retry,
                      style: AntStyle(textStyle: WidgetStatePropertyAll(small)),
                      child: Text(
                        RawWidgetsLocalizations.of(context).retryButtonLabel,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
