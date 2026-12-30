/// The chat bubble.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'balloons.dart' show ComicBalloon, ComicTail;
import 'component_themes.dart';
import 'controls.dart' show ComicButton;
import 'frames.dart' show ComicSpeaker, comicToneColors;
import 'knobs.dart' show ComicSpace;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A message in a chat: yours at the end, another person's at the start.
///
/// Several in a row from one person look like one block when [position] is set;
/// [RawChatMessage.runPositionsOf] works it out for a list.
///
/// ```dart
/// ComicMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class ComicMessageBubble extends StatelessWidget {
  /// A message with [text].
  const ComicMessageBubble({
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

  /// The message.
  final String text;

  /// Content in place of the text, such as a photo; a screen reader still reads
  /// [text].
  final Widget? child;

  /// Its place among several in a row from one person.
  final RawChatRunPosition position;

  /// Who sent it, shown above the first of several in a row; not for your own.
  final String? sender;

  /// When it was sent, shown under the last of several in a row.
  final DateTime? time;

  /// What became of your own message, such as sent or read, shown under the
  /// last of several in a row.
  final RawChatStatus? status;

  /// Called by a button that sends a failed message again; null leaves the
  /// button out.
  final VoidCallback? onRetry;

  /// The balloon's style, over this bubble's own (see [ComicBalloon.style]).
  ///
  /// Doesn't use `borderRadius`, `corners`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final ComicStyle? style;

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
      final t = ComicTheme.of(context);
      final c = t.colors;
      final type = t.type;
      final (fill, ink) = d.isOutgoing
          ? comicToneColors(ComicSpeaker.currentUser, c)
          : (c.paper, c.onPaper);
      final own = ComicStyle(
        backgroundColor: WidgetStatePropertyAll(fill),
        foregroundColor: WidgetStatePropertyAll(ink),
        sideColor: d.isFailed ? WidgetStatePropertyAll(c.tones.danger) : null,
      );
      final quiet = type.small.copyWith(color: c.textSecondary);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? ComicSpace.room : ComicSpace.close,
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
                  padding: const EdgeInsets.only(bottom: ComicSpace.tight),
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
                  child: ComicBalloon(
                    child == null ? Text(text) : null,
                    style: style?.merge(own) ?? own,
                    // One tail to a run, from its last balloon, down to
                    // the speaker's side.
                    tail: !d.closesRun
                        ? ComicTail.none
                        : d.isOutgoing
                        ? ComicTail.bottomEnd
                        : ComicTail.bottomStart,
                    reserveTailSpace: d.closesRun,
                    child: child,
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: ComicSpace.tight),
                    child: Wrap(
                      spacing: ComicSpace.tight,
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
                                ? c.tones.danger
                                : status == RawChatStatus.read
                                ? c.text
                                : c.textSecondary,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? quiet.copyWith(
                                    color: c.tones.danger,
                                    fontWeight: FontWeight.w800,
                                  )
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                ComicButton.text(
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}
