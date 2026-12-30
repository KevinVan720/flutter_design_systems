/// A message in a chat.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChatMessage, RawChatRunPosition, RawChatSide, RawChatStatus;

/// A message in a chat: yours at the end, another person's at the start.
///
/// Several in a row from one person look like one block when [position] is set;
/// [RawChatMessage.runPositionsOf] works it out for a list. For Copy, Reply and
/// Delete, put it in a [CarbonContextMenu].
///
/// ```dart
/// CarbonMessageBubble(side: RawChatSide.outgoing, text: 'See you at six', time: sentAt, status: RawChatStatus.read)
/// ```
///
/// {@category Lists and data}
class CarbonMessageBubble extends StatelessWidget {
  /// A message that says [text].
  const CarbonMessageBubble({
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

  /// Whose message it is; [RawChatSide.outgoing] for your own.
  final RawChatSide side;

  /// The message.
  final String text;

  /// Shown in place of [text], such as a picture. A screen reader still reads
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

  /// Its style. The theme has none for it.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `side` and `padding`.
  final CarbonStyle? style;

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
      final theme = CarbonTheme.of(context);
      final c = theme.colors;
      final type = theme.textTheme;
      final layered = RawStyleOf([style], const {});
      final fill =
          layered.backgroundColor ??
          (d.isOutgoing ? c.layerAccent01 : c.layer01);
      final ink = layered.foregroundColor ?? c.textPrimary;
      final quiet = type.helperText01.copyWith(color: c.textSecondary);
      final glyph = MediaQuery.textScalerOf(context).scale(16);
      final edge =
          layered.side ??
          (d.isOutgoing
              ? BorderSide.none
              : BorderSide(color: c.borderSubtle01));
      return Padding(
        padding: EdgeInsets.only(
          bottom: d.closesRun
              ? CarbonSpacing.spacing05
              : CarbonSpacing.spacing02,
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
                  padding: const EdgeInsets.only(
                    bottom: CarbonSpacing.spacing02,
                  ),
                  child: Text(sender!, style: type.label01),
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
                    // An error edge is drawn over the plane, inside it, so a
                    // failed message keeps its size.
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: d.isFailed
                          ? Border.all(color: c.supportError, width: 2)
                          : Border.fromBorderSide(edge),
                    ),
                    child: ColoredBox(
                      color: fill,
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: CarbonSpacing.spacing05,
                              vertical: CarbonSpacing.spacing04,
                            ),
                        child: DefaultTextStyle.merge(
                          style: type.body01.copyWith(color: ink),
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
                    padding: const EdgeInsets.only(
                      top: CarbonSpacing.spacing02,
                    ),
                    child: Wrap(
                      spacing: CarbonSpacing.spacing02,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (d.timeLabel case final at?) Text(at, style: quiet),
                        if (d.status case final status?)
                          Icon(
                            switch (status) {
                              RawChatStatus.sending => CarbonIcons.time,
                              RawChatStatus.sent => CarbonIcons.checkmark,
                              RawChatStatus.delivered =>
                                CarbonIcons.checkmarkOutline,
                              RawChatStatus.read => CarbonIcons.checkmarkFilled,
                              RawChatStatus.failed => CarbonIcons.warningFilled,
                            },
                            size: glyph,
                            color: d.isFailed
                                ? c.supportError
                                : status == RawChatStatus.read
                                ? c.iconPrimary
                                : c.iconSecondary,
                          ),
                        if (d.statusLabel case final words?)
                          Text(
                            words,
                            style: d.isFailed
                                ? quiet.copyWith(color: c.textError)
                                : quiet,
                          ),
                      ],
                    ),
                  ),
              if (d.retry case final retry?)
                CarbonButton.text(
                  small: true,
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
