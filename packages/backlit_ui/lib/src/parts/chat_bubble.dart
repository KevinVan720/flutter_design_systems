import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Whose message a [BacklitChatBubble] is.
///
/// {@category Containers}
typedef BacklitChatSide = RawChatSide;

/// Where a [BacklitChatBubble] falls among the messages one person sent one
/// after the other.
///
/// {@category Containers}
typedef BacklitChatRunPosition = RawChatRunPosition;

/// What became of a message that was sent.
///
/// {@category Containers}
typedef BacklitChatStatus = RawChatStatus;

/// One message of a conversation: yours at the reading end, a step brighter
/// than the others'.
///
/// While yours is on its way the light runs round it; one that was not sent
/// has a red line, and says how to send it again.
///
/// ```dart
/// BacklitChatBubble(
///   side: BacklitChatSide.outgoing,
///   text: 'I will bring the prints on Tuesday.',
///   time: message.time,
///   status: BacklitChatStatus.read,
/// )
/// ```
///
/// {@category Containers}
class BacklitChatBubble extends StatelessWidget {
  /// A bubble that says [text], from [side].
  const BacklitChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = BacklitChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Whose message it is.
  final BacklitChatSide side;

  /// The message.
  final String text;

  /// Where it falls among those of its sender.
  final BacklitChatRunPosition position;

  /// Who sent it, over the first of theirs.
  final String? sender;

  /// When, under the last of theirs.
  final DateTime? time;

  /// What became of a message of yours.
  final BacklitChatStatus? status;

  /// Sends it again, when it was not sent.
  final VoidCallback? onRetry;

  /// Whether the time counts 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Its look over [BacklitThemeData.chatBubbleStyle]: the face, its light, the
  /// words, the corner and the padding.
  final BacklitStyle? style;

  static const double _inset = 18;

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
        padding: EdgeInsets.only(bottom: details.closesRun ? 16 : 5),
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
    final part = BacklitPart(
      context,
      [style, BacklitTheme.of(context).chatBubbleStyle],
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
          BacklitFace(
            fill: mine ? c.raised : c.panel,
            radius: 21,
            touch: 0,
            edge: details.isFailed ? c.danger : null,
          ),
          busy: mine && status == BacklitChatStatus.sending,
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: _inset, vertical: 11),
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
                  BacklitIcon(BacklitIcons.error, size: 14, color: c.danger),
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
                    child: BacklitLink(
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
      ..add(EnumProperty<BacklitChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(
        EnumProperty<BacklitChatStatus>('status', status, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
