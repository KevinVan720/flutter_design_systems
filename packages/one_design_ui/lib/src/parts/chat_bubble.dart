import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Whose message an [OneChatBubble] is.
///
/// {@category Containers}
typedef OneChatSide = RawChatSide;

/// Where an [OneChatBubble] falls among the messages one person sent one
/// after the other.
///
/// {@category Containers}
typedef OneChatRunPosition = RawChatRunPosition;

/// What became of a message that was sent.
///
/// {@category Containers}
typedef OneChatStatus = RawChatStatus;

/// One message of a conversation: yours at the reading end and in the
/// accent.
///
/// While yours is on its way it is paler; one that was not sent says how to
/// send it again.
///
/// ```dart
/// OneChatBubble(
///   side: OneChatSide.outgoing,
///   text: 'I will bring the prints on Tuesday.',
///   time: message.time,
///   status: OneChatStatus.read,
/// )
/// ```
///
/// {@category Containers}
class OneChatBubble extends StatelessWidget {
  /// A bubble that says [text], from [side].
  const OneChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = OneChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Whose message it is.
  final OneChatSide side;

  /// The message.
  final String text;

  /// Where it falls among those of its sender.
  final OneChatRunPosition position;

  /// Who sent it, over the first of theirs.
  final String? sender;

  /// When, under the last of theirs.
  final DateTime? time;

  /// What became of a message of yours.
  final OneChatStatus? status;

  /// Sends it again, when it was not sent.
  final VoidCallback? onRetry;

  /// Whether the time counts 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Its look over [OneThemeData.chatBubbleStyle]: the feel, the
  /// face, the words, the corner and the padding.
  final OneStyle? style;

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
    final part = OnePart(
      context,
      [style, OneTheme.of(context).chatBubbleStyle],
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
          OneFace(
            fill: !mine
                ? (part.ground.isPage ? c.card : part.ground.fillColor(c))
                : status == OneChatStatus.sending
                ? c.fade(part.accent)
                : part.accent,
            radius: 20,
          ),
          washes: false,
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: _inset, vertical: 11),
            ),
            child: Text(
              text,
              style: part.text(
                type.reading,
                part.ink(
                  !mine || status == OneChatStatus.sending
                      ? c.ink
                      : part.onAccent,
                ),
              ),
            ),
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
                  OneIcon(OneIcons.error, size: 14, color: c.danger),
                if (about.isNotEmpty)
                  Text(
                    about,
                    style: oneWeight(type.caption, 400).copyWith(
                      color: details.isFailed ? c.danger : c.inkMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                if (retry != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: DefaultTextStyle(
                      style: type.caption,
                      child: OneLink(
                        onPressed: retry,
                        child: Text(
                          RawWidgetsLocalizations.of(context).retryButtonLabel,
                        ),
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
      ..add(EnumProperty<OneChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(EnumProperty<OneChatStatus>('status', status, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
