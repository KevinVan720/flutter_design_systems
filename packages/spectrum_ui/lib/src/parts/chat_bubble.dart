import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Whether the user or somebody else wrote a message.
///
/// {@category Containers}
typedef SpectrumChatSide = RawChatSide;

/// The place of a message among those that one person wrote in a row.
///
/// {@category Containers}
typedef SpectrumChatRunPosition = RawChatRunPosition;

/// Whether a message was sent, delivered or read, or has failed.
///
/// {@category Containers}
typedef SpectrumChatStatus = RawChatStatus;

/// A message in a chat, with its sender, time and status.
///
/// Several messages of one person in a row are closer together, with the name
/// above the first and the time below the last; set [position] for this.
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
  /// A message with [text].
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

  /// Whether the user or somebody else wrote it; [SpectrumChatSide.outgoing] is
  /// the user.
  final SpectrumChatSide side;

  /// The text.
  final String text;

  /// Its place among the messages of one person in a row.
  /// [RawChatMessage.runPositionsOf] finds it for a whole list.
  final SpectrumChatRunPosition position;

  /// The name of the other person, above the first message in a row.
  final String? sender;

  /// The time, below the last message in a row.
  final DateTime? time;

  /// Whether the user's message was sent, delivered or read, or has failed.
  final SpectrumChatStatus? status;

  /// Called to send a failed message again; null shows no link for it.
  final VoidCallback? onRetry;

  /// Whether the time uses 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [SpectrumThemeData.chatBubbleStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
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
