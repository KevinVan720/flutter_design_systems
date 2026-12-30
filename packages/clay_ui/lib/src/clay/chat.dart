/// A message in a chat.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'shared/corners.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A message in a chat, at most four fifths of the width wide. A message that
/// couldn't be sent has a button to try again, if you give [onRetry].
///
/// [position] says where it is in a run of messages from one sender: the name
/// is above the first, and the time and the status are below the last. For a
/// list of messages, get it from [RawChatMessage.runPositionsOf]. For a menu
/// with Copy and Reply, put the message into a [ClayContextMenu].
///
/// ```dart
/// ClayMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class ClayMessageBubble extends StatelessWidget {
  /// A message from [side] with [text].
  const ClayMessageBubble({
    super.key,
    required this.side,
    required this.text,
    this.child,
    this.position = RawChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.style,
  });

  /// Who sent it: [RawChatSide.outgoing] is the user.
  final RawChatSide side;

  /// The message.
  final String text;

  /// A widget in place of the text, such as a photo. A screen reader still
  /// reads [text].
  final Widget? child;

  /// Its place in a run of messages from one sender.
  final RawChatRunPosition position;

  /// Who sent it, shown above the first message of a run from someone else.
  final String? sender;

  /// When it was sent, shown below the last message of a run.
  final DateTime? time;

  /// Whether a sent message is on its way, delivered, read or failed. It shows
  /// below the last message of a run.
  final RawChatStatus? status;

  /// Called by the button to send a failed message again; null shows no button.
  final VoidCallback? onRetry;

  /// The style. Uses only `backgroundColor`, `foregroundColor`, `side`,
  /// `shape`, `borderRadius`, `corners` and `padding`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawChatMessage(
    side: side,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    onRetry: onRetry,
    builder: (context, d) {
      final theme = ClayTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      // A message that failed to send takes the danger tint in its clay;
      // the retry line under it says why. No line round it.
      final own = layered.backgroundColor ?? (d.isOutgoing ? c.accent : c.clay);
      final fill = d.isFailed && layered.backgroundColor == null
          ? Color.lerp(own, c.danger, d.isOutgoing ? 0.35 : 0.18)!
          : own;
      final ink = layered.foregroundColor ?? c.onColor(fill);
      final slab = ClaySurfaceDecoration.raised(
        c,
        color: fill,
        radius: clayCornerRadius(theme, layered, RawCorner.large),
      ).copyWith(side: layered.side);
      final quiet = type.secondary;
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? ClaySpacing.large : ClaySpacing.small,
        ),
        child: LayoutBuilder(
          builder: (context, room) => Column(
            crossAxisAlignment: d.isOutgoing
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!d.isOutgoing && d.opensRun && sender != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: ClaySpacing.small,
                    bottom: ClaySpacing.small,
                  ),
                  child: Text(sender!, style: type.label),
                ),
              Align(
                alignment: d.alignment,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: room.maxWidth.isFinite
                        ? room.maxWidth * .8
                        : double.infinity,
                  ),
                  child: ClaySurface(
                    decoration: slab,
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: ClaySpacing.regular,
                            vertical: ClaySpacing.medium,
                          ),
                      child: DefaultTextStyle.merge(
                        style: type.body.copyWith(color: ink),
                        child: child ?? Text(text),
                      ),
                    ),
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: ClaySpacing.small,
                      left: ClaySpacing.small,
                      right: ClaySpacing.small,
                    ),
                    child: Wrap(
                      spacing: ClaySpacing.tight,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: quiet),
                        if (d.status case final status?)
                          Icon(
                            switch (status) {
                              RawChatStatus.sending => LucideIcons.clock,
                              RawChatStatus.sent => LucideIcons.check,
                              RawChatStatus.delivered ||
                              RawChatStatus.read => LucideIcons.checkCheck,
                              RawChatStatus.failed => LucideIcons.circleAlert,
                            },
                            size: MediaQuery.textScalerOf(context).scale(16),
                            color: d.isFailed
                                ? c.dangerText
                                : status == RawChatStatus.read
                                ? c.accentText
                                : quiet.color,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? quiet.copyWith(
                                    color: c.dangerText,
                                    fontWeight: FontWeight.w700,
                                  )
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                ClayButton.text(
                  onPressed: retry,
                  child: Text(
                    RawWidgetsLocalizations.of(context).retryButtonLabel,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(EnumProperty<RawChatRunPosition>('position', position))
      ..add(StringProperty('sender', sender, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('time', time, defaultValue: null))
      ..add(EnumProperty<RawChatStatus>('status', status, defaultValue: null))
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}
