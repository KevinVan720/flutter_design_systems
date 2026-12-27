import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A message that stays on the page until it is dealt with: a trial that ends,
/// a sync that failed.
///
/// Its [tone] colours the icon and, faintly, the card. For what has just
/// happened take a toast.
///
/// ```dart
/// OneBanner(
///   tone: OneTone.danger,
///   title: const Text('Not saved'),
///   message: const Text('The server did not answer.'),
///   actions: [OneButton(onPressed: retry, child: const Text('Try again'))],
/// )
/// ```
///
/// {@category Overlays}
class OneBanner extends StatelessWidget {
  /// A banner that says [message].
  const OneBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = OneTone.neutral,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// What it says.
  final Widget message;

  /// Its heading.
  final Widget? title;

  /// What it says about its words: its icon, and the icon's and the card's
  /// colour.
  final OneTone tone;

  /// An icon in place of the tone's.
  final Widget? icon;

  /// Buttons under the words.
  final List<Widget> actions;

  /// Closes it: a button at its end when given.
  final VoidCallback? onDismiss;

  /// Its look over [OneThemeData.bannerStyle]: the face, the words, the
  /// icon and its size, the corner and the padding.
  final OneStyle? style;

  static OneIconData _icon(OneTone tone) => switch (tone) {
    OneTone.neutral || OneTone.accent => OneIcons.info,
    OneTone.success => OneIcons.success,
    OneTone.warning => OneIcons.warning,
    OneTone.danger => OneIcons.error,
  };

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).bannerStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final ink = part.ink(c.ink);
    final name = title;
    final dismiss = onDismiss;
    // A card of a name, words and buttons has more room than a line of words.
    final tall = name != null || actions.isNotEmpty;
    final room = part.padding(
      EdgeInsets.fromLTRB(18, tall ? 18 : 14, 18, tall ? 20 : 14),
    );
    final first = name == null ? type.reading : type.title;
    final line = MediaQuery.textScalerOf(context)
        .scale(first.fontSize! * first.height!);
    final glyph = part.look.iconSize ?? 22;
    final words = DefaultTextStyle(
      style: name == null
          ? part.text(type.reading, ink)
          : type.reading.copyWith(color: ink),
      child: message,
    );
    final card = Padding(
      padding: room,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 13,
            children: [
              // It stands on the first line.
              SizedBox(
                height: math.max(line, glyph),
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: part.iconInk(tone.of(c)),
                      size: glyph,
                    ),
                    child: icon ?? OneIcon(_icon(tone)),
                  ),
                ),
              ),
              Expanded(
                child: name == null
                    ? words
                    : DefaultTextStyle(
                        style: part.text(type.title, ink),
                        child: name,
                      ),
              ),
              // The room of the cross, which stands over it.
              if (dismiss != null) const SizedBox(width: _cross),
            ],
          ),
          if (name != null) ...[const SizedBox(height: 7), words],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 13),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8.5,
              runSpacing: 10,
              children: actions,
            ),
          ],
        ],
      ),
    );
    final reach = RawTapTargets.of(context).sizeOn();
    return Semantics(
      container: true,
      liveRegion: tone == OneTone.danger,
      child: part.surface(
        tone == OneTone.neutral
            ? oneCardFace(part)
            : OneFace(
                fill: tone
                    .of(c)
                    .withValues(
                      alpha: c.isDark
                          ? 0.18
                          : tone == OneTone.accent
                          ? 0.08
                          : 0.1,
                    ),
                smooth: OneFace.running,
              ),
        washes: false,
        child: dismiss == null
            ? card
            : Stack(
                children: [
                  card,
                  PositionedDirectional(
                    top: math.max(0, room.top + (line - reach.height) / 2),
                    end: math.max(
                      0,
                      (part.direction == TextDirection.ltr
                              ? room.right
                              : room.left) -
                          (reach.width - _cross) / 2,
                    ),
                    child: OneIconButton.plain(
                      style: OneStyle(
                        minimumSize: const WidgetStatePropertyAll(
                          Size.square(_cross),
                        ),
                        iconSize: const WidgetStatePropertyAll(14.5),
                        backgroundColor: WidgetStatePropertyAll(
                          c.ink.withValues(alpha: c.isDark ? 0.14 : 0.05),
                        ),
                      ),
                      icon: const OneIcon(OneIcons.close),
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                      onPressed: dismiss,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // How wide the round ground of the cross is.
  static const double _cross = 20;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<OneTone>('tone', tone))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
