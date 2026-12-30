/// The chat bubble.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'parts/corners.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A chat message: off-white at the start for one received, in the accent
/// colour at the end for the user's own.
///
/// Messages by one sender stand close together when you give each its
/// [position], from [RawChatMessage.runPositionsOf]. The [sender] is shown
/// above the first, the time and [status] below the last. A failed message is
/// red, with a "Try again" button when [onRetry] is given.
///
/// For Copy, Reply and Delete put it in a [GlossContextMenu].
///
/// ```dart
/// GlossMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class GlossMessageBubble extends StatelessWidget {
  /// A message [text] from [side].
  const GlossMessageBubble({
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

  /// Who sent it; [RawChatSide.outgoing] is the user.
  final RawChatSide side;

  /// The text, shown and read by a screen reader.
  final String text;

  /// Content in place of the text, such as a photo; a screen reader still reads
  /// [text].
  final Widget? child;

  /// Its place among the messages by the same sender.
  final RawChatRunPosition position;

  /// The sender's name, shown above the first of their messages.
  final String? sender;

  /// When it was sent, shown below the last of a sender's messages.
  final DateTime? time;

  /// Whether the user's own message was sent, read or failed.
  final RawChatStatus? status;

  /// Sends a failed message again; null leaves out the button.
  final VoidCallback? onRetry;

  /// The bubble's style.
  ///
  /// Uses only `foreground`, `side` and `padding`.
  final GlossStyle? style;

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
      final theme = GlossTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      final corner = glossCorner(theme, RawCorner.large);
      // A message that could not be sent is set in the ruby gel, the
      // look's error in its own material; no rim round it.
      final bead =
          (d.isFailed
                  ? GlossSurfaceDecoration.ruby(c, radius: corner)
                  : d.isOutgoing
                  ? GlossSurfaceDecoration.gel(c, radius: corner)
                  : GlossSurfaceDecoration.pearl(c, radius: corner))
              .copyWith(side: layered.side);
      final ink = layered.foregroundColor ?? bead.foreground;
      final quiet = type.caption.copyWith(color: c.textSecondary);
      final inset =
          layered.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(
            horizontal: GlossSpacing.regular,
            vertical: GlossSpacing.small + 2,
          );
      // The name over a run and the time under it stand on the bubble
      // text's edge: one edge for the words round a run.
      final words = inset.resolve(Directionality.of(context));
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? GlossSpacing.large : GlossSpacing.small,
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
                  padding: EdgeInsets.only(
                    left: words.left,
                    right: words.right,
                    bottom: GlossSpacing.tight,
                  ),
                  child: Text(sender!, style: quiet),
                ),
              Align(
                alignment: d.alignment,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: room.maxWidth.isFinite
                        ? room.maxWidth * .8
                        : double.infinity,
                  ),
                  child: GlossSurface(
                    decoration: bead,
                    child: Padding(
                      padding: inset,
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
                    padding: EdgeInsets.only(
                      top: GlossSpacing.tight,
                      left: words.left,
                      right: words.right,
                    ),
                    child: Wrap(
                      spacing: GlossSpacing.tight,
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
                                ? c.danger
                                : status == RawChatStatus.read
                                ? c.jadeText
                                : quiet.color,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? quiet.copyWith(
                                    color: c.danger,
                                    fontWeight: FontWeight.w600,
                                  )
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                GlossButton.text(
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
