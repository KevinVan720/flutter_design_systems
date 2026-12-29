import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Whose message a [NothingChatBubble] is.
///
/// {@category Containers}
typedef NothingChatSide = RawChatSide;

/// Where a [NothingChatBubble] falls among the messages one person sent one
/// after the other.
///
/// {@category Containers}
typedef NothingChatRunPosition = RawChatRunPosition;

/// What became of a message that was sent.
///
/// {@category Containers}
typedef NothingChatStatus = RawChatStatus;

/// One message of a conversation: yours at the reading end and filled, the
/// others' on a card.
///
/// While yours is on its way it is paler; one that was not sent says so in red,
/// and how to send it again.
///
/// ```dart
/// NothingChatBubble(
///   side: NothingChatSide.outgoing,
///   text: 'I will bring the prints on Tuesday.',
///   time: message.time,
///   status: NothingChatStatus.read,
/// )
/// ```
///
/// {@category Containers}
class NothingChatBubble extends StatelessWidget {
  /// A bubble that says [text], from [side].
  const NothingChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = NothingChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Whose message it is.
  final NothingChatSide side;

  /// The message.
  final String text;

  /// Where it falls among those of its sender.
  final NothingChatRunPosition position;

  /// Who sent it, over the first of theirs.
  final String? sender;

  /// When, under the last of theirs.
  final DateTime? time;

  /// What became of a message of yours.
  final NothingChatStatus? status;

  /// Sends it again, when it was not sent.
  final VoidCallback? onRetry;

  /// Whether the time counts 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Its look over [NothingThemeData.chatBubbleStyle]: the face, the words,
  /// the corner and the padding.
  final NothingStyle? style;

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
    final part = NothingPart(
      context,
      [style, NothingTheme.of(context).chatBubbleStyle],
      {if (details.isFailed) WidgetState.error},
    );
    final c = part.colors;
    final type = part.type;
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
          NothingFace(
            fill: mine ? c.main : c.card,
            radius: math.min(20, part.corners.card),
            opacity: mine && status == NothingChatStatus.sending ? 0.6 : 1,
          ),
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: _inset, vertical: 9),
            ),
            child: Text(
              text,
              style: part.text(
                type.reading,
                part.ink(mine ? c.onMain : c.ink, solid: mine),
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
                  NothingIcon(
                    NothingIcons.error,
                    size: 18,
                    color: c.dangerText,
                  ),
                if (about.isNotEmpty)
                  Text(
                    about,
                    style: type.caption.copyWith(
                      color: details.isFailed ? c.dangerText : null,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                if (retry != null)
                  DefaultTextStyle(
                    style: type.caption,
                    child: NothingLink(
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
      ..add(EnumProperty<NothingChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(
        EnumProperty<NothingChatStatus>('status', status, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
