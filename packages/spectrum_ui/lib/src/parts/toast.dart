import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/shape.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'button.dart';
import 'common.dart';

/// What a toast says: its colour and its sign.
///
/// {@category Feedback}
enum SpectrumToastVariant {
  /// Something that happened; grey, without a sign.
  neutral,

  /// Something to know; blue.
  informative,

  /// Something that worked; green.
  positive,

  /// Something that went wrong; red.
  negative;

  Color _fill(SpectrumColors c) => switch (this) {
    neutral => c.gray[c.isDark ? 500 : 700],
    informative => c.fill(c.informative),
    positive => c.fill(c.positive),
    negative => c.fill(c.negative),
  };

  SpectrumIconData? get _sign => switch (this) {
    neutral => null,
    informative => SpectrumIcons.infoCircle,
    positive => SpectrumIcons.checkmarkCircle,
    negative => SpectrumIcons.alertTriangle,
  };
}

/// The place toasts show in: round an app's pages. [SpectrumApp] brings one.
///
/// {@category Feedback}
class SpectrumToaster extends StatelessWidget {
  /// Shows toasts over [child].
  const SpectrumToaster({super.key, required this.child, this.style});

  /// The app's pages.
  final Widget child;

  /// Each toast's look over [SpectrumThemeData.toastStyle]: the box, the words,
  /// the corner and the padding.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: const RawMotion.timed(
      duration: Duration(milliseconds: 400),
      curve: Curves.ease,
      reverseCurve: FlippedCurve(Curves.ease),
      exact: true,
    ),
    constraints: BoxConstraints(
      maxWidth: 336 * SpectrumTheme.of(context).textTheme.scale.factor,
    ),
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = details.toast;
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).toastStyle],
      {if (details.focused) WidgetState.focused},
    );
    final variant = switch (toast.data) {
      final SpectrumToastVariant own => own,
      _ => SpectrumToastVariant.neutral,
    };
    final ink = part.ink(const Color(0xFFFFFFFF));
    final words = part.text(part.words, ink);
    final glyph = part.look.iconSize ?? part.px(20);
    final line =
        MediaQuery.textScalerOf(context).scale(words.fontSize!) *
        (words.height ?? 1);
    final message = toast.messageWidget ?? Text(toast.message);
    final action =
        toast.actionWidget ??
        (toast.actionLabel == null ? null : Text(toast.actionLabel!));
    final sign = variant._sign;
    final piece = SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: variant._fill(part.colors),
          radius: part.corners.menu,
          elevation: SpectrumElevation.elevated,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: part.px(56)),
        child: Padding(
          padding: part.padding(
            const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Flexible(
                child: SpectrumWords(
                  style: words,
                  icon: part.iconInk(ink),
                  iconSize: glyph,
                  child: RawWrap(
                    spacing: 24,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      sign == null
                          ? message
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 8,
                              children: [
                                SpectrumIcon(sign),
                                // Its first line in the middle of the sign.
                                Flexible(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      top: math.max(0, (glyph - line) / 2),
                                    ),
                                    child: message,
                                  ),
                                ),
                              ],
                            ),
                      if (action != null)
                        SpectrumButton(
                          onPressed: details.runAction,
                          variant: SpectrumButtonVariant.secondary,
                          fillStyle: SpectrumFillStyle.outline,
                          staticColor: SpectrumStaticColor.white,
                          child: action,
                        ),
                    ],
                  ),
                ),
              ),
              SpectrumCloseButton(
                staticColor: SpectrumStaticColor.white,
                onPressed: details.dismiss,
              ),
            ],
          ),
        ),
      ),
    );
    final still = rawReduceMotionOf(context);
    final way = details.animation;
    return Center(
      heightFactor: 1,
      child: FadeTransition(
        opacity: way,
        child: still
            ? piece
            // From its own height and 12 under its place.
            : AnimatedBuilder(
                animation: way,
                child: piece,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, 12 * (1 - way.value)),
                  child: FractionalTranslation(
                    translation: Offset(0, 1 - way.value),
                    child: child,
                  ),
                ),
              ),
      ),
    );
  }
}

/// Shows [message] at the foot of the page, and says it to a screen reader.
///
/// It goes after five seconds, or after [duration]. One with an action stays
/// until it is closed: someone may need longer to reach it. So does one that is
/// to [persist].
///
/// ```dart
/// showSpectrumToast(
///   context,
///   const Text('The film is published'),
///   variant: SpectrumToastVariant.positive,
/// );
/// ```
///
/// {@category Feedback}
RawToastController showSpectrumToast(
  BuildContext context,
  Widget message, {
  SpectrumToastVariant variant = SpectrumToastVariant.neutral,
  Widget? actionLabel,
  String? semanticLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool persist = false,
}) {
  String? words(Widget? w) =>
      w is Text ? (w.data ?? w.textSpan?.toPlainText()) : null;
  return RawToaster.of(context).show(
    RawToast(
      message: semanticLabel ?? words(message) ?? '',
      actionLabel: actionLabel == null ? null : words(actionLabel) ?? '',
      onAction: onAction,
      duration: persist
          ? null
          : duration ??
                (actionLabel == null ? const Duration(seconds: 5) : null),
      data: variant,
      messageWidget: message,
      actionWidget: actionLabel,
    ),
  );
}
