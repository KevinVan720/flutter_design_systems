/// [ApplianceMessageBubble], a message in a chat.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'material.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A message in a chat, at most four fifths of the width wide: the user's own
/// at the end, on the accent colour, and the others at the start. [position]
/// says where it stands in a run of messages from one sender: the name stands
/// above the first and the time below the last.
///
/// For a list, [RawChatMessage.runPositionsOf] finds the positions. A screen
/// reader reads each message as one sentence. For actions such as Copy, put it
/// in an [ApplianceContextMenu].
///
/// ```dart
/// ApplianceMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class ApplianceMessageBubble extends StatelessWidget {
  /// A message with [text].
  const ApplianceMessageBubble({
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

  /// A widget in place of the text, as a photo. A screen reader still reads
  /// [text].
  final Widget? child;

  /// Its place in a run of messages from one sender.
  final RawChatRunPosition position;

  /// Who sent it, shown above the first message of a run from someone else.
  final String? sender;

  /// When it was sent, shown below the last message of a run.
  final DateTime? time;

  /// Whether a sent message is on its way, was delivered or read, or failed.
  final RawChatStatus? status;

  /// Called by the button to send a failed message again; null shows no button.
  final VoidCallback? onRetry;

  /// Its style.
  final ApplianceStyle? style;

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
      final theme = ApplianceTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      final plate = ApplianceSurfaceDecoration.plate(
        c,
        radius: theme.radiusKey,
      );
      final face = layered.on(
        (d.isOutgoing
            ? plate.copyWith(
                top: c.signalTop,
                bottom: c.signalBottom,
                foreground: c.onSignal,
              )
            : plate),
        colors: c,
      );
      final end = d.isOutgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start;
      final lamp = MediaQuery.textScalerOf(context).scale(6);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun
              ? ApplianceSpacing.regular
              : ApplianceSpacing.tight,
        ),
        child: LayoutBuilder(
          builder: (context, room) => Column(
            crossAxisAlignment: end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!d.isOutgoing && d.opensRun && sender != null)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: ApplianceSpacing.tight,
                  ),
                  child: Text(
                    upperCaseFor(sender!, Localizations.maybeLocaleOf(context)),
                    semanticsLabel: sender,
                    style: type.legend,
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
                  child: ApplianceSurface(
                    decoration: face,
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: ApplianceSpacing.medium,
                            vertical: ApplianceSpacing.small,
                          ),
                      child: DefaultTextStyle.merge(
                        style: type.body.copyWith(color: face.foreground),
                        child: child ?? Text(text),
                      ),
                    ),
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: ApplianceSpacing.tight),
                    child: Wrap(
                      spacing: ApplianceSpacing.tight + 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?)
                          Text(at, style: type.secondary),
                        // The status lamp: the ready lamp once read, the
                        // danger lamp when it failed, out before.
                        if (d.status case final status?)
                          ApplianceLamp(
                            lit: status == RawChatStatus.read || d.isFailed,
                            size: lamp,
                            color: d.isFailed ? c.danger : c.ready,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: type.secondary.copyWith(
                              color: d.isFailed
                                  ? c.danger
                                  : status == RawChatStatus.read
                                  ? c.text
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                ApplianceButton.text(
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}
