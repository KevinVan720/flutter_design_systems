import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'link.dart';

/// Whose message a [WeBubble] is.
///
/// {@category Containers}
typedef WeBubbleSide = RawChatSide;

/// Where a [WeBubble] falls among the messages one person sent one
/// after the other.
///
/// {@category Containers}
typedef WeBubbleRunPosition = RawChatRunPosition;

/// What became of a message that was sent.
///
/// {@category Containers}
typedef WeBubbleStatus = RawChatStatus;

/// One message of a conversation: yours at the reading end on green, the
/// others' on white.
///
/// While yours is on its way it is paler; one that was not sent says so in red,
/// and how to send it again.
///
/// ```dart
/// WeBubble(
///   side: WeBubbleSide.outgoing,
///   text: 'I will bring the prints on Tuesday.',
///   time: message.time,
///   status: WeBubbleStatus.read,
/// )
/// ```
///
/// {@category Containers}
class WeBubble extends StatelessWidget {
  /// A bubble that says [text], from [side].
  const WeBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = WeBubbleRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Whose message it is.
  final WeBubbleSide side;

  /// The message.
  final String text;

  /// Where it falls among those of its sender.
  final WeBubbleRunPosition position;

  /// Who sent it, over the first of theirs.
  final String? sender;

  /// When, under the last of theirs.
  final DateTime? time;

  /// What became of a message of yours.
  final WeBubbleStatus? status;

  /// Sends it again, when it was not sent.
  final VoidCallback? onRetry;

  /// Whether the time counts 24 hours; as the device does when null.
  final bool? alwaysUse24HourFormat;

  /// Its look over [WeThemeData.chatBubbleStyle]: the ground, the
  /// words, the corner and the padding.
  final WeStyle? style;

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
        padding: EdgeInsets.only(bottom: details.closesRun ? 16 : 8),
        child: Align(
          alignment: details.alignment,
          widthFactor: box.hasBoundedWidth ? null : 1,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: box.hasBoundedWidth ? box.maxWidth * 0.82 : 480,
            ),
            child: _message(context, details),
          ),
        ),
      ),
    ),
  );

  Widget _message(BuildContext context, RawChatMessageDetails details) {
    final part = WePart(
      context,
      [style, WeTheme.of(context).chatBubbleStyle],
      {if (details.isFailed) WidgetState.error},
    );
    final c = part.colors;
    final type = part.type;
    final mine = details.isOutgoing;
    final ground =
        part.look.backgroundColor ?? (mine ? c.lightGreen : c.raised);
    final who = sender;
    final about = [?details.timeLabel, ?details.statusLabel].join(' · ');
    final retry = details.retry;
    // Room at the side for the corner that points at who speaks.
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: mine ? 0 : 4,
        end: mine ? 4 : 0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (!mine && details.opensRun && who != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(who, style: type.caption),
            ),
          Opacity(
            opacity: mine && status == WeBubbleStatus.sending ? 0.5 : 1,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                PositionedDirectional(
                  top: 15,
                  start: mine ? null : -4,
                  end: mine ? -4 : null,
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: ground,
                        borderRadius: BorderRadius.circular(1),
                      ),
                      child: const SizedBox.square(dimension: 10),
                    ),
                  ),
                ),
                WeSurface(
                  face: part.face(
                    WeFace(fill: ground, radius: part.corners.tag),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Padding(
                      padding: part.padding(
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      child: Text(
                        text,
                        style: part.text(
                          type.body,
                          part.look.foregroundColor ??
                              (mine ? const Color(0xE6000000) : c.ink),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (details.closesRun && (about.isNotEmpty || retry != null))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  if (details.isFailed)
                    WeIcon(WeIcons.errorFilled, size: 16, color: c.danger),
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
                      child: WeLink(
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
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<WeBubbleSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(EnumProperty<WeBubbleStatus>('status', status, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
