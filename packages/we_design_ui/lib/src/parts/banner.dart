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

/// A message that stays on the page until it is dealt with: a trial that ends,
/// a sync that failed.
///
/// Its [tone] colours the icon and, in a tenth of it, the ground; one that is
/// [strong] is filled with it. For what has just happened take a toast.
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
  /// A banner that says [message].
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

  /// What it says.
  final Widget message;

  /// Its heading.
  final Widget? title;

  /// What it says about its words: its icon and the icon's colour.
  final WeTone tone;

  /// Whether the tone fills the whole banner, with white words: for what stops
  /// the reader.
  final bool strong;

  /// An icon in place of the tone's.
  final Widget? icon;

  /// Buttons under the words.
  final List<Widget> actions;

  /// Closes it: a button at its end when given.
  final VoidCallback? onDismiss;

  /// Its look over [WeThemeData.bannerStyle]: the ground, the words, the
  /// icon and its size, the corner and the padding.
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
