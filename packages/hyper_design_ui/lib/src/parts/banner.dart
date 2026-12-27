import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../face/ground.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A message that stays on the page until it is dealt with: a trial that ends,
/// a sync that failed.
///
/// Its [tone] colours the icon, and what is wrong has a red line round it. For
/// what has just happened take a toast.
///
/// ```dart
/// HyperBanner(
///   tone: HyperTone.danger,
///   title: const Text('Not saved'),
///   message: const Text('The server did not answer.'),
///   actions: [HyperButton(onPressed: retry, child: const Text('Try again'))],
/// )
/// ```
///
/// {@category Overlays}
class HyperBanner extends StatelessWidget {
  /// A banner that says [message].
  const HyperBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = HyperTone.neutral,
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
  final HyperTone tone;

  /// An icon in place of the tone's.
  final Widget? icon;

  /// Buttons under the words.
  final List<Widget> actions;

  /// Closes it: a button at its end when given.
  final VoidCallback? onDismiss;

  /// Its look over [HyperThemeData.bannerStyle]: the face, the words, the
  /// icon and its size, the corner and the padding.
  final HyperStyle? style;

  static HyperIconData _icon(HyperTone tone) => switch (tone) {
    HyperTone.neutral || HyperTone.accent => HyperIcons.info,
    HyperTone.success => HyperIcons.success,
    HyperTone.warning => HyperIcons.warning,
    HyperTone.danger => HyperIcons.error,
  };

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).bannerStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final ink = part.ink(c.ink);
    final room = part.padding(
      EdgeInsetsDirectional.fromSTEB(16, 14, onDismiss == null ? 16 : 6, 14),
    );
    final tall = EdgeInsets.only(top: room.top, bottom: room.bottom);
    return Semantics(
      container: true,
      liveRegion: tone == HyperTone.danger,
      child: part.surface(
        HyperFace(
          fill: tone == HyperTone.neutral
              ? part.ground.cardColor(c)
              : Color.alphaBlend(
                  tone.of(c).withValues(alpha: c.isDark ? 0.18 : 0.1),
                  part.ground.cardColor(c),
                ),
          radius: 20,
        ),
        washes: false,
        child: HyperGround(
          kind: part.ground == HyperGroundKind.sheet
              ? HyperGroundKind.sheet
              : HyperGroundKind.card,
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
                    child: icon ?? HyperIcon(_icon(tone)),
                  ),
                ),
                const SizedBox(width: 12),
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
                              : type.secondary.copyWith(color: c.inkMuted),
                          child: message,
                        ),
                        if (actions.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Wrap(spacing: 10, runSpacing: 10, children: actions),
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
                      top: math.max(
                        0,
                        room.top +
                            11 -
                            RawTapTargets.of(context).sizeOn().height / 2,
                      ),
                    ),
                    child: HyperIconButton.plain(
                      style: const HyperStyle(
                        minimumSize: WidgetStatePropertyAll(Size(30, 30)),
                        iconSize: WidgetStatePropertyAll(18),
                      ),
                      icon: const HyperIcon(HyperIcons.close),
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
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<HyperTone>('tone', tone))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
