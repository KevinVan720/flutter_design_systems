import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Whose message a [SpectrumChatBubble] is.
///
/// {@category Containers}
typedef SpectrumChatSide = RawChatSide;

/// Where a [SpectrumChatBubble] falls among the messages one person sent one
/// after the other.
///
/// {@category Containers}
typedef SpectrumChatRunPosition = RawChatRunPosition;

/// What became of a message that was sent.
///
/// {@category Containers}
typedef SpectrumChatStatus = RawChatStatus;

/// One message of a conversation: yours on a grey piece at the reading end, the
/// others' on the page itself.
///
/// While yours is on its way it is paler; one that was not sent says so in red,
/// and how to send it again.
///
/// ```dart
/// SpectrumChatBubble(
///   side: SpectrumChatSide.outgoing,
///   text: 'I will bring the prints on Tuesday.',
///   time: message.time,
///   status: SpectrumChatStatus.read,
/// )
/// ```
///
/// {@category Containers}
class SpectrumChatBubble extends StatelessWidget {
  /// A bubble that says [text], from [side].
  const SpectrumChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = SpectrumChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Whose message it is.
  final SpectrumChatSide side;

  /// The message.
  final String text;

  /// Where it falls among those of its sender.
  final SpectrumChatRunPosition position;

  /// Who sent it, over the first of theirs.
  final String? sender;

  /// When, under the last of theirs.
  final DateTime? time;

  /// What became of a message of yours.
  final SpectrumChatStatus? status;

  /// Sends it again, when it was not sent.
  final VoidCallback? onRetry;

  /// Whether the time counts 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Its look over [SpectrumThemeData.chatBubbleStyle]: the face, the words,
  /// the corner and the padding.
  final SpectrumStyle? style;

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
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).chatBubbleStyle],
      {if (details.isFailed) WidgetState.error},
    );
    final c = part.colors;
    final type = part.type;
    final mine = details.isOutgoing;
    final who = sender;
    final about = [?details.timeLabel, ?details.statusLabel].join(' · ');
    final retry = details.retry;
    // Theirs has no piece of its own, unless the style gives it one.
    final hasPiece = mine || part.look.backgroundColor != null;
    final beside = EdgeInsets.symmetric(horizontal: hasPiece ? 16 : 0);
    final fill = (c.isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000))
        .withValues(alpha: 0.04);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (!mine && details.opensRun && who != null)
          Padding(
            padding: beside.copyWith(bottom: 4),
            child: Text(who, style: type.ui.xs),
          ),
        part.surface(
          SpectrumFace(
            fill: mine ? fill : fill.withValues(alpha: 0),
            radius: part.corners.card,
          ),
          rim: hasPiece,
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(
                horizontal: hasPiece ? 16 : 0,
                vertical: hasPiece ? 12 : 2,
              ),
            ),
            child: Text(
              text,
              style: part.text(
                type.body.m,
                part.ink(
                  mine && status == SpectrumChatStatus.sending
                      ? c.detail
                      : c.body,
                ),
              ),
            ),
          ),
        ),
        if (details.closesRun && (about.isNotEmpty || retry != null))
          Padding(
            padding: beside.copyWith(top: 4),
            child: RawWrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                if (details.isFailed)
                  SpectrumIcon(
                    SpectrumIcons.alertTriangle,
                    size: part.px(16),
                    color: c.negative[900],
                  ),
                if (about.isNotEmpty)
                  Text(
                    about,
                    style: type.ui.xs.copyWith(
                      color: details.isFailed ? c.negative[900] : c.detail,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                if (retry != null)
                  DefaultTextStyle(
                    style: type.ui.xs,
                    child: SpectrumLink(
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
      ..add(EnumProperty<SpectrumChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(
        EnumProperty<SpectrumChatStatus>('status', status, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
