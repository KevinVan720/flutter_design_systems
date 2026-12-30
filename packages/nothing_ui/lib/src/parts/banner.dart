import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'ground.dart';

/// A message that stays on the page until it is dealt with, such as a sync that failed. For something that has just
/// happened, use a toast.
///
/// ```dart
/// NothingBanner(
///   tone: NothingTone.danger,
///   title: const Text('Not saved'),
///   message: const Text('The server did not answer.'),
///   actions: [NothingButton(onPressed: retry, child: const Text('Try again'))],
/// )
/// ```
///
/// {@category Overlays}
class NothingBanner extends StatelessWidget {
  /// A banner with [message].
  const NothingBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = NothingTone.neutral,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// The message.
  final Widget message;

  /// The title above it.
  final Widget? title;

  /// What kind of message it is. It decides the icon and its colour; an error has a red outline too.
  final NothingTone tone;

  /// An icon in place of that of the [tone].
  final Widget? icon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Called by the close button; null shows none.
  final VoidCallback? onDismiss;

  /// Its style, over [NothingThemeData.bannerStyle]: the background, the text, the icon and its size, the corners and
  /// the space inside.
  final NothingStyle? style;

  static NothingIconData _icon(NothingTone tone) => switch (tone) {
    NothingTone.neutral => NothingIcons.info,
    NothingTone.success => NothingIcons.success,
    NothingTone.warning => NothingIcons.warning,
    NothingTone.danger => NothingIcons.error,
  };

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).bannerStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final ink = part.ink(c.ink);
    final room = part.padding(
      EdgeInsetsDirectional.fromSTEB(16, 14, onDismiss == null ? 16 : 8, 14),
    );
    final tall = EdgeInsets.only(top: room.top, bottom: room.bottom);
    return Semantics(
      container: true,
      liveRegion: tone == NothingTone.danger,
      child: part.surface(
        NothingFace(
          fill: NothingGround.isCard(context) ? c.disc : c.card,
          radius: part.corners.group,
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
                    size: part.look.iconSize ?? 22,
                  ),
                  child: icon ?? NothingIcon(_icon(tone)),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Padding(
                  padding: tall,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title case final words?)
                        DefaultTextStyle(
                          style: part.text(type.reading, ink),
                          child: words,
                        ),
                      DefaultTextStyle(
                        style: title == null
                            ? part.text(type.reading, ink)
                            : type.reading.copyWith(color: c.inkMuted),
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
                    top: math.max(0, room.top + 11 - 22),
                  ),
                  child: NothingIconButton.plain(
                    style: const NothingStyle(
                      minimumSize: WidgetStatePropertyAll(Size(32, 32)),
                      iconSize: WidgetStatePropertyAll(20),
                    ),
                    icon: const NothingIcon(NothingIcons.close),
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
      ..add(EnumProperty<NothingTone>('tone', tone))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
