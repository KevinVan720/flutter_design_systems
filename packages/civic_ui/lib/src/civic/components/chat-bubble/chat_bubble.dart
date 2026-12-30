import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../link/link.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A message in a chat, with its sender, time and status.
///
/// Several messages of one person in a row are closer together, with the name
/// above the first and the time below the last; set [position] for this.
///
/// For a menu with "Copy" or "Delete", put it into a [CivicContextMenu].
///
/// ```dart
/// CivicMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class CivicMessageBubble extends StatelessWidget {
  /// A message with [text].
  const CivicMessageBubble({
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

  /// Whether the user or somebody else wrote it; [RawChatSide.outgoing] is the
  /// user.
  final RawChatSide side;

  /// The text, also for a screen reader.
  final String text;

  /// Shown instead of [text], such as a picture; a screen reader still says
  /// [text].
  final Widget? child;

  /// Its place among the messages of one person in a row.
  /// [RawChatMessage.runPositionsOf] finds it for a whole list.
  final RawChatRunPosition position;

  /// The name of the other person, above the first message in a row.
  final String? sender;

  /// The time, below the last message in a row.
  final DateTime? time;

  /// Whether the user's message was sent, delivered or read, or has failed.
  final RawChatStatus? status;

  /// Called to send a failed message again; null shows no link for it.
  final VoidCallback? onRetry;

  /// Its style.
  ///
  /// Uses only `fill`, `foreground`, `side` and `padding`.
  final CivicStyle? style;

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
      final t = context.civicTheme;
      final type = context.civicText;
      final layered = RawStyleOf([style], const {});
      final fill =
          layered.backgroundColor ?? (d.isOutgoing ? t.action : t.surface);
      final ink =
          layered.foregroundColor ??
          (d.isOutgoing ? t.onAction : t.textPrimary);
      final small = type.bodySmall.copyWith(color: t.textSecondary);
      final radius = BorderRadius.circular(t.shapeScheme.corners.medium);
      final edge =
          layered.side ??
          (d.isFailed
              ? BorderSide(color: t.danger, width: 2)
              : BorderSide.none);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? CivicSpacing.s16 : CivicSpacing.s4,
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
                  padding: const EdgeInsets.only(bottom: CivicSpacing.s4),
                  child: Text(
                    sender!,
                    style: type.label.copyWith(color: t.textSecondary),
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
                  child: DecoratedBox(
                    // The edge is drawn over the plate, inside it, so a
                    // failed message keeps its size.
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.fromBorderSide(edge),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: radius,
                      ),
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: CivicSpacing.s16,
                              vertical: CivicSpacing.s12,
                            ),
                        child: DefaultTextStyle.merge(
                          style: type.body.copyWith(color: ink),
                          child: child ?? Text(text),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: CivicSpacing.s4),
                    child: Wrap(
                      spacing: CivicSpacing.s4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: small),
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
                                ? t.danger
                                : status == RawChatStatus.read
                                ? t.action
                                : t.textSecondary,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? small.copyWith(
                                    color: t.danger,
                                    fontWeight: FontWeight.w700,
                                  )
                                : small,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                Padding(
                  padding: const EdgeInsets.only(top: CivicSpacing.s4),
                  child: CivicLink(
                    onPressed: retry,
                    child: Text(
                      RawWidgetsLocalizations.of(context).retryButtonLabel,
                    ),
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
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
