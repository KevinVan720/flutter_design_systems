import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Who sent the message of an [AuroraChatBubble].
///
/// {@category Containers}
typedef AuroraChatSide = RawChatSide;

/// Where an [AuroraChatBubble] is among several messages of one person.
///
/// {@category Containers}
typedef AuroraChatRunPosition = RawChatRunPosition;

/// Whether a message was sent, delivered or read, or failed.
///
/// {@category Containers}
typedef AuroraChatStatus = RawChatStatus;

/// A message in a chat. Your own are at the end, the others' at the start.
///
/// ```dart
/// AuroraChatBubble(
///   side: AuroraChatSide.outgoing,
///   text: 'I will bring the prints on Tuesday.',
///   time: message.time,
///   status: AuroraChatStatus.read,
/// )
/// ```
///
/// {@category Containers}
class AuroraChatBubble extends StatelessWidget {
  /// A message with [text], sent from [side].
  const AuroraChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = AuroraChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Who sent it.
  final AuroraChatSide side;

  /// The text of the message.
  final String text;

  /// Where it is among several messages of one person.
  final AuroraChatRunPosition position;

  /// The name of the sender, above the first of several messages.
  final String? sender;

  /// When it was sent, below the last of several messages.
  final DateTime? time;

  /// Whether a message of your own was sent, delivered or read, or failed.
  final AuroraChatStatus? status;

  /// Called to send it again, if it failed.
  final VoidCallback? onRetry;

  /// Whether the time is written with 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [AuroraThemeData.chatBubbleStyle]: the background, the
  /// light, the text, the corners and the space inside.
  final AuroraStyle? style;

  static const double _inset = 15;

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
        padding: EdgeInsets.only(bottom: details.closesRun ? 14 : 4),
        child: Align(
          alignment: details.alignment,
          widthFactor: box.hasBoundedWidth ? null : 1,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: box.hasBoundedWidth ? box.maxWidth * 0.8 : 480,
            ),
            child: _message(context, details),
          ),
        ),
      ),
    ),
  );

  Widget _message(BuildContext context, RawChatMessageDetails details) {
    final part = AuroraPart(
      context,
      [style, AuroraTheme.of(context).chatBubbleStyle],
      {if (details.isFailed) WidgetState.error},
    );
    final c = part.colors;
    final type = part.theme.textTheme;
    final mine = details.isOutgoing;
    final who = sender;
    final about = [?details.timeLabel, ?details.statusLabel].join(' · ');
    final retry = details.retry;
    const beside = EdgeInsets.symmetric(horizontal: _inset);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (!mine && details.opensRun && who != null)
          Padding(
            padding: beside.copyWith(bottom: 4),
            child: Text(who, style: type.caption),
          ),
        part.surface(
          AuroraFace(
            fill: mine ? c.raised : c.piece,
            hairline: mine ? 0.12 : 0.05,
            radius: 17,
            reach: 0,
            edge: details.isFailed ? c.danger : null,
          ),
          busy: mine && status == AuroraChatStatus.sending,
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: _inset, vertical: 9),
            ),
            child: Text(text, style: part.text(type.reading, part.ink(c.ink))),
          ),
        ),
        if (details.closesRun && (about.isNotEmpty || retry != null))
          Padding(
            padding: beside.copyWith(top: 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                if (details.isFailed)
                  AuroraIcon(AuroraIcons.error, size: 14, color: c.danger),
                if (about.isNotEmpty)
                  Text(
                    about,
                    style: type.caption.copyWith(
                      color: details.isFailed ? c.danger : null,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                if (retry != null)
                  DefaultTextStyle(
                    style: type.caption,
                    child: AuroraLink(
                      onPressed: retry,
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
      ..add(EnumProperty<AuroraChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(
        EnumProperty<AuroraChatStatus>('status', status, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
