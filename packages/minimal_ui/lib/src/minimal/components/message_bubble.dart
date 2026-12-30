/// A message in a chat.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../shapes.dart';
import '../theme.dart';
import 'button.dart';

export 'package:ui_core/ui_core.dart' show RawChatRunPosition, RawChatStatus;

/// A message in a chat: yours at the end, another person's at the start.
///
/// Several in a row from one person look like one block when [position] is set;
/// [RawChatMessage.runPositionsOf] works it out for a list.
///
/// ```dart
/// MinimalMessageBubble(text: 'On my way', sender: 'Ana', time: sentAt)
/// ```
///
/// {@category Display}
class MinimalMessageBubble extends StatelessWidget {
  /// A message that says [text].
  const MinimalMessageBubble({
    super.key,
    required this.text,
    this.outgoing = false,
    this.position = RawChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
  });

  /// The message.
  final String text;

  /// Whether it is yours.
  final bool outgoing;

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

  /// Whether it shows 24 hours instead of AM and PM; null follows the platform.
  final bool? alwaysUse24HourFormat;

  @override
  Widget build(BuildContext context) => RawChatMessage(
    side: outgoing ? RawChatSide.outgoing : RawChatSide.incoming,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    onRetry: onRetry,
    alwaysUse24HourFormat: alwaysUse24HourFormat,
    builder: _bubble,
  );

  Widget _bubble(BuildContext context, RawChatMessageDetails d) {
    final t = context.minimalTheme;
    final corner = MinimalShapes.radiusOf(t.shapes.medium);
    final round = Radius.circular(corner);
    final tight = Radius.circular(math.min(4, corner));
    // The sender's side tightens where the run goes on.
    final top = d.opensRun ? round : tight;
    final bottom = d.closesRun ? round : tight;
    final radius = BorderRadiusDirectional.only(
      topStart: d.isOutgoing ? round : top,
      bottomStart: d.isOutgoing ? round : bottom,
      topEnd: d.isOutgoing ? top : round,
      bottomEnd: d.isOutgoing ? bottom : round,
    );
    final ink = d.isOutgoing ? t.primaryForeground : t.foreground;
    final quiet = d.isFailed ? t.destructiveText : t.mutedForeground;
    final glyph = switch (d.status) {
      RawChatStatus.sending => LucideIcons.clock,
      RawChatStatus.sent => LucideIcons.check,
      RawChatStatus.delivered || RawChatStatus.read => LucideIcons.checkCheck,
      RawChatStatus.failed => LucideIcons.circleAlert,
      null => null,
    };
    final meta = [?d.timeLabel, if (d.isFailed) ?d.statusLabel];
    final name = sender;
    final retry = d.retry;
    return Padding(
      padding: EdgeInsets.only(
        bottom: d.closesRun ? MinimalSpacing.s12 : MinimalSpacing.s2,
      ),
      child: FractionallySizedBox(
        widthFactor: 0.8,
        alignment: d.alignment,
        child: Align(
          alignment: d.alignment,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: d.isOutgoing
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (!d.isOutgoing && d.opensRun && name != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: MinimalSpacing.s12,
                    bottom: MinimalSpacing.s4,
                  ),
                  child: Text(name, style: t.caption.medium),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: d.isOutgoing ? t.primary : t.muted,
                  borderRadius: radius,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MinimalSpacing.s12,
                    vertical: MinimalSpacing.s8,
                  ),
                  child: Text(text, style: t.body.c(ink)),
                ),
              ),
              if (d.closesRun && (meta.isNotEmpty || glyph != null))
                Padding(
                  // On the bubble's edge, under its start (its end for one
                  // sent): set in, it lined up with neither the bubble nor the
                  // sender's name.
                  padding: const EdgeInsets.only(top: MinimalSpacing.s4),
                  child: Wrap(
                    spacing: MinimalSpacing.s4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (meta.isNotEmpty)
                        Text(meta.join(' · '), style: t.caption.c(quiet)),
                      if (glyph != null)
                        MinimalIcon(
                          glyph,
                          size: MinimalIconSize.i14,
                          color: d.status == RawChatStatus.read
                              ? t.primaryText
                              : quiet,
                        ),
                    ],
                  ),
                ),
              if (retry != null)
                Padding(
                  padding: const EdgeInsets.only(top: MinimalSpacing.s4),
                  child: MinimalButton(
                    variant: MinimalButtonVariant.secondary,
                    size: MinimalButtonSize.small,
                    icon: const Icon(LucideIcons.rotateCw),
                    onPressed: retry,
                    child: Text(
                      RawWidgetsLocalizations.of(context).retryButtonLabel,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(FlagProperty('outgoing', value: outgoing, ifTrue: 'outgoing'))
      ..add(
        EnumProperty<RawChatRunPosition>(
          'position',
          position,
          defaultValue: RawChatRunPosition.single,
        ),
      )
      ..add(StringProperty('sender', sender, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('time', time, defaultValue: null))
      ..add(EnumProperty<RawChatStatus>('status', status, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<bool>(
          'alwaysUse24HourFormat',
          alwaysUse24HourFormat,
          defaultValue: null,
        ),
      );
  }
}
