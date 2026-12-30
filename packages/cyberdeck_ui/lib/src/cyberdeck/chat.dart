/// A message in a chat: [CyberdeckMessageBubble].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A message in a chat. Your own are at the end, the others' at the start.
///
/// Give each its [position] among several messages of one person, from
/// [RawChatMessage.runPositionsOf]. A message that failed has a button that
/// sends it again, if there is an [onRetry]. For actions such as copy and
/// delete, put a [CyberdeckContextMenu] around it.
///
/// ```dart
/// CyberdeckMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class CyberdeckMessageBubble extends StatelessWidget {
  /// A message with [text], sent from [side].
  const CyberdeckMessageBubble({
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

  /// Who sent it: [RawChatSide.outgoing] is the person who uses the app.
  final RawChatSide side;

  /// The text of the message, which a screen reader reads.
  final String text;

  /// What is shown in place of the [text], such as a photo.
  final Widget? child;

  /// Where it is among several messages of one person.
  final RawChatRunPosition position;

  /// The name of the sender, above the first of several messages.
  final String? sender;

  /// When it was sent, below the last of several messages.
  final DateTime? time;

  /// Whether a message of your own was sent, delivered or read, or failed.
  final RawChatStatus? status;

  /// Called to send it again, if it failed.
  final VoidCallback? onRetry;

  /// The style of the box. Doesn't use `sideColor`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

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
      final theme = CyberdeckTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      final fill =
          layered.backgroundColor ?? (d.isOutgoing ? c.fill : c.surface);
      final ink = layered.foregroundColor ?? (d.isOutgoing ? c.onFill : c.text);
      final edge =
          layered.side?.color ??
          layered.sideColor ??
          (d.isFailed
              ? c.danger
              : d.isOutgoing
              ? c.fillEdge
              : c.edge.withValues(alpha: 0.7));
      final (:border, defaultCut: _) = cyberdeckCut(
        theme,
        RawCorner.medium,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      );
      final quiet = type.mono.copyWith(color: c.textMuted);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? CyberdeckSpacing.large : CyberdeckSpacing.tight,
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
                    bottom: CyberdeckSpacing.tight,
                  ),
                  child: cyberdeckCaps(
                    context,
                    Text(
                      sender!,
                      style: type.caption.copyWith(color: c.textMuted),
                    ),
                  ),
                ),
              Align(
                alignment: d.alignment,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: room.maxWidth.isFinite
                        ? room.maxWidth * .8
                        : double.infinity,
                  ),
                  child: CyberdeckSurface(
                    border: border,
                    fill: fill,
                    edge: edge,
                    width:
                        layered.side?.width ??
                        (d.isFailed ? theme.stroke * 2 : theme.stroke),
                    foreground: ink,
                    builder: (context, foreground) => Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: CyberdeckSpacing.medium,
                            vertical: CyberdeckSpacing.small,
                          ),
                      child: DefaultTextStyle.merge(
                        style: type.body.copyWith(color: foreground),
                        child: child ?? Text(text),
                      ),
                    ),
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: CyberdeckSpacing.tight),
                    child: Wrap(
                      spacing: CyberdeckSpacing.tight,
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
                            size: MediaQuery.textScalerOf(context).scale(14),
                            // Read takes the look's line colour, as its
                            // links: no blue the palette has nowhere else.
                            color: d.isFailed
                                ? c.danger
                                : status == RawChatStatus.read
                                ? c.lineText
                                : c.textMuted,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? quiet.copyWith(color: c.danger)
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                CyberdeckButton.text(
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}
