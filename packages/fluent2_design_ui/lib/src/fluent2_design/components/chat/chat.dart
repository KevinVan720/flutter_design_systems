/// A message in a chat: [Fluent2MessageBubble].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A message in a chat, with its sender, its time and whether it was read.
///
/// For a list of messages, set [position] with [RawChatMessage.runPositionsOf],
/// so that several from one sender stay together.
///
/// ```dart
/// Fluent2MessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class Fluent2MessageBubble extends StatelessWidget {
  /// A message with [text], from the user or from somebody else.
  const Fluent2MessageBubble({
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

  /// Who sent it: [RawChatSide.outgoing] for the user of the app.
  final RawChatSide side;

  /// The text.
  final String text;

  /// Shown instead of [text], such as a photo; [text] still names it for a
  /// screen reader.
  final Widget? child;

  /// Whether it is the first or the last of several from the same sender.
  final RawChatRunPosition position;

  /// The name of the sender, shown above the first of their messages. Not shown
  /// for the user's own.
  final String? sender;

  /// When it was sent, shown under the last message of a sender.
  final DateTime? time;

  /// Whether it is being sent, was sent, was read or failed.
  final RawChatStatus? status;

  /// Called by a "Try again" button under a message that failed; null shows
  /// none.
  final VoidCallback? onRetry;

  /// Its style.
  ///
  /// Uses only `fill`, `foreground`, `side` and `padding`.
  final Fluent2Style? style;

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
      final t = context.fluent2Theme;
      final look = Fluent2StyleOf([style], const {});
      final fill =
          look.backgroundColor ?? (d.isOutgoing ? t.accentSubtle : t.surface);
      final ink = look.foregroundColor ?? t.textPrimary;
      final edge =
          look.side ??
          BorderSide(
            color: d.isFailed
                ? t.tone(Fluent2Tone.danger).border
                : t.isDark
                ? t.colors.neutralStroke2
                : t.colors.transparentStroke,
          );
      final quiet = t.caption1.c(t.textSecondary);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? t.spacing.l : t.spacing.xxs,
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
                  padding: EdgeInsets.only(bottom: t.spacing.xs),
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
                  child: DecoratedBox(
                    decoration: RawBoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(t.radiusMedium),
                      border: Border.fromBorderSide(edge),
                      boxShadow: t.isDark ? null : t.shadows.shadow2,
                    ),
                    child: Padding(
                      padding:
                          look.padding(Directionality.of(context)) ??
                          EdgeInsets.symmetric(
                            horizontal: t.spacing.m,
                            vertical: t.spacing.s,
                          ),
                      child: DefaultTextStyle.merge(
                        style: t.body1.c(ink),
                        child: child ?? Text(text),
                      ),
                    ),
                  ),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: EdgeInsets.only(top: t.spacing.xs),
                    child: Wrap(
                      spacing: t.spacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: quiet),
                        if (d.status case final status?)
                          Icon(
                            switch (status) {
                              RawChatStatus.sending => Fluent2Icons.clock,
                              RawChatStatus.sent => Fluent2Icons.checkmark,
                              RawChatStatus.delivered =>
                                Fluent2Icons.checkmarkCircle,
                              RawChatStatus.read => Fluent2Icons.eye,
                              RawChatStatus.failed => Fluent2Icons.errorCircle,
                            },
                            size: MediaQuery.textScalerOf(context).scale(12),
                            color: d.isFailed
                                ? t.danger
                                : status == RawChatStatus.read
                                ? t.accentText
                                : t.textSecondary,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed ? quiet.c(t.danger) : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                Padding(
                  padding: EdgeInsets.only(top: t.spacing.xs),
                  child: Fluent2Button(
                    appearance: Fluent2ButtonAppearance.transparent,
                    size: Fluent2ButtonSize.small,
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
