import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/lamps.dart';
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
/// BacklitBanner(
///   tone: BacklitTone.danger,
///   title: const Text('Not saved'),
///   message: const Text('The server did not answer.'),
///   actions: [BacklitButton(onPressed: retry, child: const Text('Try again'))],
/// )
/// ```
///
/// {@category Overlays}
class BacklitBanner extends StatelessWidget {
  /// A banner that says [message].
  const BacklitBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = BacklitTone.neutral,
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
  final BacklitTone tone;

  /// An icon in place of the tone's.
  final Widget? icon;

  /// Buttons under the words.
  final List<Widget> actions;

  /// Closes it: a button at its end when given.
  final VoidCallback? onDismiss;

  /// Its look over [BacklitThemeData.bannerStyle]: the face, the words, the
  /// icon and its size, the corner and the padding.
  final BacklitStyle? style;

  static BacklitIconData _icon(BacklitTone tone) => switch (tone) {
    BacklitTone.neutral => BacklitIcons.info,
    BacklitTone.success => BacklitIcons.success,
    BacklitTone.warning => BacklitIcons.warning,
    BacklitTone.danger => BacklitIcons.error,
  };

  static BacklitLamps? _lamps(BacklitTone tone) => switch (tone) {
    BacklitTone.neutral => null,
    BacklitTone.success => BacklitLamps.success,
    BacklitTone.warning => BacklitLamps.ember,
    BacklitTone.danger => BacklitLamps.danger,
  };

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).bannerStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final ink = part.ink(c.ink);
    final room = part.padding(
      EdgeInsetsDirectional.fromSTEB(18, 14, onDismiss == null ? 20 : 8, 14),
    );
    final tall = EdgeInsets.only(top: room.top, bottom: room.bottom);
    return Semantics(
      container: true,
      liveRegion: tone == BacklitTone.danger,
      child: part.surface(
        BacklitFace(
          fill: c.panel,
          radius: 22,
          touch: 0,
          lamps: _lamps(tone),
          lamp: part.isPlain || tone == BacklitTone.neutral
              ? null
              : const BacklitLamp(power: 0.13, gap: 10),
          edge: part.isPlain && tone == BacklitTone.danger ? c.danger : null,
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
                    size: part.look.iconSize ?? 20,
                  ),
                  child: icon ?? BacklitIcon(_icon(tone)),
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
                        const SizedBox(height: 14),
                        Wrap(spacing: 14, runSpacing: 14, children: actions),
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
                  child: BacklitIconButton.plain(
                    style: const BacklitStyle(
                      minimumSize: WidgetStatePropertyAll(Size(30, 30)),
                      iconSize: WidgetStatePropertyAll(16),
                    ),
                    icon: const BacklitIcon(BacklitIcons.close),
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
      ..add(EnumProperty<BacklitTone>('tone', tone))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
