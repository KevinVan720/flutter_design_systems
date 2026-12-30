import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A message that stays on the page until it is dealt with, such as a sync that
/// failed. For something that has just happened, use a toast.
///
/// ```dart
/// AuroraBanner(
///   tone: AuroraTone.danger,
///   title: const Text('Not saved'),
///   message: const Text('The server did not answer.'),
///   actions: [AuroraButton(onPressed: retry, child: const Text('Try again'))],
/// )
/// ```
///
/// {@category Overlays}
class AuroraBanner extends StatelessWidget {
  /// A banner with [message].
  const AuroraBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = AuroraTone.neutral,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// The message.
  final Widget message;

  /// The title above it.
  final Widget? title;

  /// What kind of message it is. It decides the icon and its colour; an error
  /// has a red outline too.
  final AuroraTone tone;

  /// An icon in place of that of the [tone].
  final Widget? icon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Called by the close button; null shows none.
  final VoidCallback? onDismiss;

  /// Its style, over [AuroraThemeData.bannerStyle]: the background, the text,
  /// the icon and its size, the corners and the space inside.
  final AuroraStyle? style;

  static AuroraIconData _icon(AuroraTone tone) => switch (tone) {
    AuroraTone.neutral => AuroraIcons.info,
    AuroraTone.success => AuroraIcons.success,
    AuroraTone.warning => AuroraIcons.warning,
    AuroraTone.danger => AuroraIcons.error,
  };

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).bannerStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final ink = part.ink(c.ink);
    final room = part.padding(
      EdgeInsetsDirectional.fromSTEB(15, 12, onDismiss == null ? 16 : 6, 12),
    );
    final tall = EdgeInsets.only(top: room.top, bottom: room.bottom);
    return Semantics(
      container: true,
      liveRegion: tone == AuroraTone.danger,
      child: part.surface(
        AuroraFace(
          fill: c.raised,
          hairline: 0.09,
          radius: 17,
          reach: 0,
          edge: tone == AuroraTone.danger ? c.danger : null,
        ),
        child: Padding(
          padding: EdgeInsets.only(left: room.left, right: room.right),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: tall,
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: part.iconInk(tone.of(c)),
                    size: part.look.iconSize ?? 19,
                  ),
                  child: icon ?? AuroraIcon(_icon(tone)),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Padding(
                  padding: tall,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title case final words?)
                        DefaultTextStyle(
                          style: part.text(type.bodyStrong, ink),
                          child: words,
                        ),
                      DefaultTextStyle(
                        style: title == null
                            ? part.text(type.body, ink)
                            : type.body.copyWith(color: c.inkMuted),
                        child: message,
                      ),
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: 11),
                        Wrap(spacing: 8, runSpacing: 8, children: actions),
                      ],
                    ],
                  ),
                ),
              ),
              if (onDismiss != null) ...[
                const SizedBox(width: 4),
                Padding(
                  // The cross stands on the first line.
                  padding: EdgeInsets.only(
                    top: math.max(0, room.top + 10 - (part.isTouch ? 22 : 15)),
                  ),
                  child: AuroraIconButton.plain(
                    style: const AuroraStyle(
                      minimumSize: WidgetStatePropertyAll(Size(30, 30)),
                      iconSize: WidgetStatePropertyAll(16),
                    ),
                    icon: const AuroraIcon(AuroraIcons.close),
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .closeButtonLabel,
                    onPressed: onDismiss,
                  ),
                ),
              ],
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
      ..add(EnumProperty<AuroraTone>('tone', tone))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
