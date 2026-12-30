import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A message that stays on the page, such as a payment that failed.
///
/// For something that has just happened, use [showWeToast].
///
/// ```dart
/// WeBanner(
///   tone: WeTone.danger,
///   title: const Text('Not saved'),
///   message: const Text('The server did not answer.'),
///   actions: [WeButton(onPressed: retry, child: const Text('Try again'))],
/// )
/// ```
///
/// {@category Overlays}
class WeBanner extends StatelessWidget {
  /// A banner with [message].
  const WeBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = WeTone.neutral,
    this.strong = false,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// The message.
  final Widget message;

  /// The title.
  final Widget? title;

  /// The kind, which sets the icon and the colours.
  final WeTone tone;

  /// Whether the background has the full colour, for something urgent.
  final bool strong;

  /// The icon, instead of that of the [tone].
  final Widget? icon;

  /// The buttons below the text.
  final List<Widget> actions;

  /// Called when its close button is pressed; null shows no button.
  final VoidCallback? onDismiss;

  /// Its style, over [WeThemeData.bannerStyle].
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  static WeIconData _icon(WeTone tone) => switch (tone) {
    WeTone.info => WeIcons.info,
    WeTone.success => WeIcons.done2,
    WeTone.neutral || WeTone.warning || WeTone.danger => WeIcons.error,
  };

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).bannerStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final room = part.padding(
      EdgeInsetsDirectional.fromSTEB(16, 12, onDismiss == null ? 16 : 6, 12),
    );
    final tall = EdgeInsets.only(top: room.top, bottom: room.bottom);
    const white = Color(0xFFFFFFFF);
    final sign = tone == WeTone.neutral
        ? (strong ? c.inkFaint : c.inkMuted)
        : tone.of(c);
    final ink = part.ink(strong ? white : c.ink);
    final words = part.ink(strong ? white : c.inkMuted);
    return Semantics(
      container: true,
      liveRegion: tone == WeTone.danger,
      child: part.surface(
        WeFace(
          fill: strong
              ? sign
              : tone == WeTone.neutral
              ? c.block
              : Color.alphaBlend(sign.withValues(alpha: 0.1), c.card),
          radius: part.corners.control,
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
                    color: part.iconInk(strong ? white : sign),
                    size: part.look.iconSize ?? 24,
                  ),
                  child: icon ?? WeIcon(_icon(tone)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  // The first line stands beside the icon's middle.
                  padding: tall + const EdgeInsets.only(top: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title case final title?)
                        DefaultTextStyle(
                          style: part.text(type.smallLabel, ink),
                          child: title,
                        ),
                      DefaultTextStyle(
                        style: part.text(type.secondary, words),
                        child: message,
                      ),
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, runSpacing: 8, children: actions),
                      ],
                    ],
                  ),
                ),
              ),
              if (onDismiss != null)
                Padding(
                  // The cross stands on the first line.
                  padding: EdgeInsets.only(top: room.top - 10),
                  child: WeIconButton(
                    style: WeStyle(
                      minimumSize: const WidgetStatePropertyAll(Size(40, 44)),
                      iconSize: const WidgetStatePropertyAll(24),
                      iconColor: WidgetStatePropertyAll(words),
                    ),
                    icon: const WeIcon(WeIcons.close),
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .closeButtonLabel,
                    onPressed: onDismiss,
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
      ..add(EnumProperty<WeTone>('tone', tone))
      ..add(FlagProperty('strong', value: strong, ifTrue: 'strong'))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
