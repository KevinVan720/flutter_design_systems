import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWrap;

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'common.dart';
import 'tone.dart';

/// How a [SpectrumInlineAlert] shows its colour.
///
/// {@category Feedback}
enum SpectrumAlertFill {
  /// With a border in the colour.
  border,

  /// On a pale background of the colour.
  subtle,

  /// Filled with the colour.
  bold,
}

/// A message in the page that stays there, such as a warning above a form.
///
/// For something that has just happened, show a toast.
///
/// ```dart
/// SpectrumInlineAlert(
///   tone: SpectrumTone.notice,
///   title: const Text('Your trial ends on Friday'),
///   message: const Text('Choose a plan to keep the reports.'),
///   actions: [
///     SpectrumButton(onPressed: openPlans, child: const Text('See the plans')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class SpectrumInlineAlert extends StatelessWidget {
  /// An alert with [message].
  const SpectrumInlineAlert({
    super.key,
    required this.message,
    this.title,
    this.tone = SpectrumTone.neutral,
    this.fillStyle = SpectrumAlertFill.border,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// The message.
  final Widget message;

  /// A title above the message.
  final Widget? title;

  /// The kind of message, which sets the colour and the icon. A screen reader
  /// reads a negative one at once.
  final SpectrumTone tone;

  /// How it shows its colour.
  final SpectrumAlertFill fillStyle;

  /// An icon instead of the one of its [tone].
  final Widget? icon;

  /// Buttons under the message.
  final List<Widget> actions;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onDismiss;

  /// Its style, over [SpectrumThemeData.inlineAlertStyle]. `foregroundColor`
  /// and `textStyle` change only the title.
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).inlineAlertStyle,
    ], const {});
    final c = part.colors;
    final bold = fillStyle == SpectrumAlertFill.bold;
    final neutral = tone == SpectrumTone.neutral;
    final sign =
        icon ??
        switch (tone) {
          SpectrumTone.neutral => null,
          SpectrumTone.informative => const SpectrumIcon(
            SpectrumIcons.infoCircle,
          ),
          SpectrumTone.positive => const SpectrumIcon(
            SpectrumIcons.checkmarkCircle,
          ),
          SpectrumTone.notice => const SpectrumIcon(SpectrumIcons.alertDiamond),
          SpectrumTone.negative => const SpectrumIcon(
            SpectrumIcons.alertTriangle,
          ),
        };
    final signInk = part.iconInk(
      bold
          ? tone.onFill
          : neutral
          ? c.body
          : tone.mark(c),
    );
    final ink = part.ink(bold ? tone.onFill : c.heading);
    final body = part.type.body.s.copyWith(color: bold ? tone.onFill : c.body);
    final room = part.padding(const EdgeInsets.all(26));
    // The cross stands on the first line, a little out of the words' room.
    final cross = part.height;
    return Semantics(
      container: true,
      liveRegion: tone == SpectrumTone.negative,
      child: part.surface(
        SpectrumFace(
          fill: switch (fillStyle) {
            SpectrumAlertFill.border => c.gray[25],
            SpectrumAlertFill.subtle => tone.subtle(c),
            SpectrumAlertFill.bold => tone.fill(c),
          },
          line: fillStyle == SpectrumAlertFill.border ? tone.edge(c) : null,
          lineWidth: 2,
          radius: part.corners.card,
        ),
        child: Stack(
          children: [
            Padding(
              padding: room,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The sign stands on the first line; what follows goes under
                  // it.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Expanded(
                        child: DefaultTextStyle(
                          style: title == null
                              ? body
                              : part.text(part.type.title.s, ink),
                          child: title ?? message,
                        ),
                      ),
                      if (sign != null)
                        SizedBox(
                          height: title == null
                              ? null
                              : MediaQuery.textScalerOf(context)
                                        .scale(part.type.title.s.fontSize!) *
                                    part.type.title.s.height!,
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            fit: OverflowBoxFit.deferToChild,
                            maxHeight: double.infinity,
                            child: IconTheme.merge(
                              data: IconThemeData(
                                color: signInk,
                                size: part.look.iconSize ?? part.px(20),
                              ),
                              child: sign,
                            ),
                          ),
                        ),
                      if (onDismiss != null) SizedBox(width: cross - 8),
                    ],
                  ),
                  if (title != null) ...[
                    SizedBox(height: part.px(14)),
                    DefaultTextStyle(style: body, child: message),
                  ],
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    RawWrap(spacing: 12, runSpacing: 12, children: actions),
                  ],
                ],
              ),
            ),
            if (onDismiss != null)
              PositionedDirectional(
                end:
                    (part.direction == TextDirection.ltr
                        ? room.right
                        : room.left) -
                    8,
                top: room.top - 7,
                child: SpectrumCloseButton(
                  onPressed: onDismiss,
                  staticColor: !bold
                      ? null
                      : tone.onFill.computeLuminance() > .5
                      ? SpectrumStaticColor.white
                      : SpectrumStaticColor.black,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumTone>('tone', tone, defaultValue: null))
      ..add(IntProperty('actions', actions.length))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismiss', onDismiss))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
