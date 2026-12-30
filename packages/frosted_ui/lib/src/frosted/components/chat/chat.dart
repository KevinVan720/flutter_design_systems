/// A message in a chat: [FrostedMessageBubble].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/css_shadow.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A message in a chat, on glass at the start for others and on a dark
/// background at the end for the person who uses the app.
///
/// Messages of one sender in a row belong together ([position], from
/// [RawChatMessage.runPositionsOf]): the [sender] is above the first, and the
/// time and the [status] are below the last. A failed message has a red border
/// and says "Not sent", with a button to try again when there is [onRetry].
///
/// A screen reader reads it as one, as "Ana, On my way, 9:41 AM". Use a
/// [FrostedContextMenu] round it for actions such as Copy and Reply.
///
/// ```dart
/// FrostedMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
class FrostedMessageBubble extends StatelessWidget {
  /// A message with [text], from [side].
  const FrostedMessageBubble({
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

  /// The text.
  final String text;

  /// What it shows instead of [text], such as a picture. A screen reader still
  /// reads the text.
  final Widget? child;

  /// Its place among the messages of one sender.
  final RawChatRunPosition position;

  /// The name of the sender, above the first message in a row.
  final String? sender;

  /// When it was sent, shown below the last message in a row.
  final DateTime? time;

  /// The status of a message that the person sent.
  final RawChatStatus? status;

  /// Called by the button "Try again" below a message that failed.
  final VoidCallback? onRetry;

  /// Its style, for its surface and its text.
  ///
  /// Doesn't use `iconColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize` and `depth`.
  final FrostedStyle? style;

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
      final t = FrostedTheme.pageOf(context);
      final c = t.colorScheme;
      final type = t.textTheme;
      final radius = BorderRadius.circular(
        t.corner(RawCorner.large, FrostedCorners.r18),
      );
      final failed = d.isFailed
          ? (c.danger, const EdgeInsets.all(FrostedStrokes.heavy))
          : null;
      final words = frostedText(
        context,
        child ?? Text(text),
        type.bodyLarge.c(d.isOutgoing ? c.onButton : c.textPrimary),
      );
      final content = Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FrostedSpacing.s14,
          vertical: FrostedSpacing.s10,
        ),
        child: d.isOutgoing
            ? FrostedPageForegroundScope.onFill(context, words)
            : words,
      );
      // Theirs on the tile's glass (its light along the top, its hairline
      // edge just outside); the user's own in the act's ink.
      final pane = d.isOutgoing
          ? FrostedGlass(
              material: FrostedMaterial.paint,
              radius: radius,
              gradients: [c.buttonFill],
              edge: failed?.$1,
              edges:
                  failed?.$2 ??
                  const EdgeInsets.all(FrostedChromeMetrics.outline),
              sheen: c.buttonSheen,
              shadows: t.shadows.button,
              child: content,
            )
          : FrostedGlass(
              material: FrostedMaterial.sheer,
              radius: radius,
              color: t.glass.fill,
              edge: failed?.$1,
              edges:
                  failed?.$2 ??
                  const EdgeInsets.all(FrostedChromeMetrics.outline),
              sheen: t.glass.rim,
              shadows: [
                if (failed == null)
                  frostedShadow(
                    color: t.glass.edge,
                    spread: FrostedStrokes.regular,
                  ),
                ...t.shadows.tile,
              ],
              child: content,
            );
      final quiet = type.bodySmall.c(c.textSecondary);
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun ? FrostedSpacing.s16 : FrostedSpacing.s4,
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
                    start: FrostedSpacing.s14,
                    bottom: FrostedSpacing.s4,
                  ),
                  child: Text(sender!, style: quiet.medium),
                ),
              Align(
                alignment: d.alignment,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: room.maxWidth.isFinite
                        ? room.maxWidth * .8
                        : double.infinity,
                  ),
                  child: FrostedStyled(layers: [style], child: pane),
                ),
              ),
              if (d.closesRun || d.isFailed)
                if (d.timeLabel != null || d.statusLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: FrostedSpacing.s4,
                      left: FrostedSpacing.s14,
                      right: FrostedSpacing.s14,
                    ),
                    child: Wrap(
                      spacing: FrostedSpacing.s4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: quiet),
                        if (d.status case final status?)
                          Icon(
                            switch (status) {
                              RawChatStatus.sending => FrostedGlyphs.clock,
                              RawChatStatus.sent => FrostedGlyphs.check,
                              RawChatStatus.delivered ||
                              RawChatStatus.read => LucideIcons.checkCheck,
                              RawChatStatus.failed => FrostedGlyphs.danger,
                            },
                            size: MediaQuery.textScalerOf(context).scale(14),
                            color: d.isFailed
                                ? c.danger
                                : status == RawChatStatus.read
                                ? c.accentText
                                : quiet.color,
                          ),
                        if (d.statusLabel case final said?)
                          Text(
                            said,
                            style: d.isFailed
                                ? quiet.c(c.danger).semibold
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                Padding(
                  padding: const EdgeInsets.only(top: FrostedSpacing.s4),
                  child: FrostedButton.quiet(
                    onPressed: retry,
                    size: FrostedButtonSize.small,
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
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
