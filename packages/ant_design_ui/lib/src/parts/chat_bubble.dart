import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Whose message a [AntChatBubble] is.
///
/// {@category Data}
typedef AntChatSide = RawChatSide;

/// Where a [AntChatBubble] falls among the messages one person sent one
/// after the other.
///
/// {@category Data}
typedef AntChatRunPosition = RawChatRunPosition;

/// What became of a message that was sent.
///
/// {@category Data}
typedef AntChatStatus = RawChatStatus;

/// One message of a conversation on a grey piece: yours at the reading end, the
/// others' at the start.
///
/// While yours is on its way it is paler; one that was not sent says so in red,
/// and how to send it again.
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
  /// A bubble that says [text], from [side].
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

  /// Whose message it is.
  final AntChatSide side;

  /// The message.
  final String text;

  /// Where it falls among those of its sender.
  final AntChatRunPosition position;

  /// Who sent it, over the first of theirs.
  final String? sender;

  /// When, under the last of theirs.
  final DateTime? time;

  /// What became of a message of yours.
  final AntChatStatus? status;

  /// Sends it again, when it was not sent.
  final VoidCallback? onRetry;

  /// Whether the time counts 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Its look over [AntThemeData.chatBubbleStyle]: the face, the words,
  /// the corner and the padding.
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
