import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Who sent the message of a [HyperChatBubble].
///
/// {@category Containers}
typedef HyperChatSide = RawChatSide;

/// Where a [HyperChatBubble] is among several messages of one person.
///
/// {@category Containers}
typedef HyperChatRunPosition = RawChatRunPosition;

/// Whether a message was sent, delivered or read, or failed.
///
/// {@category Containers}
typedef HyperChatStatus = RawChatStatus;

/// A message in a chat. Your own are at the end, the others' at the start.
///
/// ```dart
/// HyperChatBubble(
///   side: HyperChatSide.outgoing,
///   text: 'I will bring the prints on Tuesday.',
///   time: message.time,
///   status: HyperChatStatus.read,
/// )
/// ```
///
/// {@category Containers}
class HyperChatBubble extends StatelessWidget {
  /// A message with [text], sent from [side].
  const HyperChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = HyperChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Who sent it.
  final HyperChatSide side;

  /// The text of the message.
  final String text;

  /// Where it is among several messages of one person.
  final HyperChatRunPosition position;

  /// The name of the sender, above the first of several messages.
  final String? sender;

  /// When it was sent, below the last of several messages.
  final DateTime? time;

  /// Whether a message of your own was sent, delivered or read, or failed.
  final HyperChatStatus? status;

  /// Called to send it again, if it failed.
  final VoidCallback? onRetry;

  /// Whether the time is written with 24 hours; null follows the device.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [HyperThemeData.chatBubbleStyle]: the background, the
  /// text, the corners and the space inside.
  final HyperStyle? style;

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
              // On a phone it may be nearly as wide as the page.
              maxWidth: box.hasBoundedWidth
                  ? math.max(
                      box.maxWidth * 0.8,
                      math.min(box.maxWidth * 0.93, 328),
                    )
                  : 480,
            ),
            child: _message(context, details),
          ),
        ),
      ),
    ),
  );

  Widget _message(BuildContext context, RawChatMessageDetails details) {
    final part = HyperPart(
      context,
      [style, HyperTheme.of(context).chatBubbleStyle],
      {if (details.isFailed) WidgetState.error},
    );
    final c = part.colors;
    final type = part.theme.textTheme;
    final mine = details.isOutgoing;
    final who = sender;
    final about = [?details.timeLabel, ?details.statusLabel].join(' · ');
    final retry = details.retry;
    const beside = EdgeInsets.symmetric(horizontal: _inset);
    final theirs = part.ground == HyperGroundKind.page
        ? c.card
        : part.ground.fillColor(c);
    // Yours is a card with a breath of the accent, less while it is on its way
    // and where the words need more contrast.
    final tint =
        (!c.isDark
            ? 0.19
            : part.isStrong
            ? 0.16
            : 0.34) *
        (status == HyperChatStatus.sending ? 0.5 : 1);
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
          HyperFace(
            fill: mine
                ? Color.alphaBlend(part.accent.withValues(alpha: tint), theirs)
                : theirs,
            radius: 16,
          ),
          washes: false,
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
                  HyperIcon(HyperIcons.error, size: 14, color: c.danger),
                if (about.isNotEmpty)
                  Text(
                    about,
                    // As small as the name over the message, and quieter.
                    style: type.secondary.copyWith(
                      fontSize: type.caption.fontSize,
                      height: type.caption.height,
                      color: details.isFailed ? c.danger : null,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                if (retry != null)
                  Padding(
                    // The line of focus round it touches no word.
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: DefaultTextStyle(
                      style: type.caption,
                      child: HyperLink(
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
      ..add(EnumProperty<HyperChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(EnumProperty<HyperChatStatus>('status', status, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
