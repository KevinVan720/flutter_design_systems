/// A message in a chat.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A message in a chat: at the start for one that came in, and at the end in
/// [BrutalColors.lead] for the user's own.
///
/// [position] says where it is among several from the same person, which stand
/// close together; [RawChatMessage.runPositionsOf] works it out. The [sender]
/// is shown above the first, and the time and the [status] below the last.
///
/// A message that failed says "Not sent", with a button when [onRetry] is set.
/// For a menu on a message, put a [BrutalContextMenu] around it.
///
/// ```dart
/// BrutalMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class BrutalMessageBubble extends StatelessWidget {
  /// A message with this [text], from this [side].
  const BrutalMessageBubble({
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

  /// Who sent it. [RawChatSide.outgoing] is the user.
  final RawChatSide side;

  /// The text. A screen reader reads it also when there is a [child].
  final String text;

  /// The content instead of [text], such as a photo.
  final Widget? child;

  /// Where it is among several from the same person.
  final RawChatRunPosition position;

  /// The name above the first of several that came in.
  final String? sender;

  /// When it was sent, shown below the last of several.
  final DateTime? time;

  /// What became of a message of the user, such as sent or read.
  final RawChatStatus? status;

  /// Sends a failed message again; null shows no button.
  final VoidCallback? onRetry;

  /// Its style.
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `sideColor` and `padding`. The
  /// theme has none for it.
  final BrutalStyle? style;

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
      final theme = BrutalTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      final fill =
          layered.backgroundColor ?? (d.isOutgoing ? c.lead : c.surface);
      final ink = layered.foregroundColor ?? c.onColor(fill);
      final quiet = type.caption.copyWith(color: c.textMuted);
      final end = d.isOutgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start;
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? BrutalSpacing.regular : BrutalSpacing.tight,
        ),
        child: LayoutBuilder(
          builder: (context, room) => Column(
            crossAxisAlignment: end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!d.isOutgoing && d.opensRun && sender != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: BrutalSpacing.tight),
                  child: Text(
                    sender!,
                    style: type.caption.copyWith(color: c.foreground),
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
                  child: BrutalSurface(
                    decoration: BrutalSurfaceDecoration(
                      fill: fill,
                      border:
                          layered.side?.color ??
                          layered.sideColor ??
                          (d.isFailed ? c.danger : theme.ruleColor),
                      foreground: ink,
                    ),
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: BrutalSpacing.medium,
                            vertical: BrutalSpacing.small,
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
                    padding: const EdgeInsets.only(top: BrutalSpacing.tight),
                    child: Wrap(
                      spacing: BrutalSpacing.tight,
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
                            color: d.isFailed ? c.danger : c.foreground,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? type.caption.copyWith(color: c.danger)
                                : status == RawChatStatus.read
                                ? type.caption.copyWith(color: c.foreground)
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                BrutalButton.text(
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
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}
