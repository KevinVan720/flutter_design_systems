// Carbon's notification colours and status icons, shared by the inline
// notification (CarbonBanner) and the toast.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../layer.dart';

import '../feedback.dart' show CarbonTone;
import '../icons.dart';
import '../theme.dart';

/// The colours of a banner or a toast.
typedef CarbonNotificationColors = ({
  Color fill,
  Color text,
  Color rule,
  Color icon,
  Color close,
  Color focus,
});

/// The colours for [tone]: dark in light mode and light in dark mode, or a
/// light tint with [lowContrast].
CarbonNotificationColors carbonNotificationColors(
  CarbonColors c,
  CarbonTone tone, {
  required bool lowContrast,
}) {
  final hue = lowContrast
      ? switch (tone) {
          CarbonTone.danger => c.supportError,
          CarbonTone.success => c.supportSuccess,
          CarbonTone.warning => c.supportWarning,
          CarbonTone.info || CarbonTone.neutral => c.supportInfo,
        }
      : switch (tone) {
          CarbonTone.danger => c.supportErrorInverse,
          CarbonTone.success => c.supportSuccessInverse,
          CarbonTone.warning => c.supportWarningInverse,
          CarbonTone.info || CarbonTone.neutral => c.supportInfoInverse,
        };
  return (
    fill: lowContrast
        ? switch (tone) {
            CarbonTone.danger => c.notificationBackgroundError,
            CarbonTone.success => c.notificationBackgroundSuccess,
            CarbonTone.warning => c.notificationBackgroundWarning,
            CarbonTone.info ||
            CarbonTone.neutral => c.notificationBackgroundInfo,
          }
        : c.backgroundInverse,
    text: lowContrast ? c.textPrimary : c.textInverse,
    rule: hue,
    icon: hue,
    close: lowContrast ? c.iconPrimary : c.iconInverse,
    focus: lowContrast ? c.focus : c.focusInverse,
  );
}

/// The icon for [tone].
IconData carbonNotificationIcon(CarbonTone tone) => switch (tone) {
  CarbonTone.danger => CarbonIcons.errorFilled,
  CarbonTone.success => CarbonIcons.checkmarkFilled,
  CarbonTone.warning => CarbonIcons.warningFilled,
  CarbonTone.info => CarbonIcons.informationFilled,
  CarbonTone.neutral => CarbonIcons.informationSquareFilled,
};

/// The icon for [tone] in [color]. The sign inside a warning is black.
Widget carbonNotificationGlyph(
  CarbonTone tone,
  Color color, {
  double size = 20,
}) => CarbonIcon(
  carbonNotificationIcon(tone),
  size: size,
  color: color,
  innerColor: tone == CarbonTone.warning ? const Color(0xFF000000) : null,
);

/// The thin border of a banner with a light tint. The start has none, as there
/// is a thicker line.
class CarbonNotificationFramePainter extends CustomPainter {
  /// A border in a pale [color].
  const CarbonNotificationFramePainter(this.color, this.textDirection);

  /// The colour, which it draws paler.
  final Color color;

  /// The reading direction, for which side is the start.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color.withValues(alpha: color.a * 0.4);
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, size.width, 1), p)
      ..drawRect(Rect.fromLTWH(0, size.height - 1, size.width, 1), p);
    final x = textDirection == TextDirection.rtl ? 0.0 : size.width - 1;
    canvas.drawRect(Rect.fromLTWH(x, 1, 1, size.height - 2), p);
  }

  @override
  bool shouldRepaint(CarbonNotificationFramePainter old) =>
      old.color != color || old.textDirection != textDirection;
}

/// The close button of a banner or a toast.
class CarbonNotificationClose extends StatelessWidget {
  /// A close button.
  const CarbonNotificationClose({
    super.key,
    required this.color,
    required this.focus,
    required this.onPressed,
  });

  /// The colour of the icon.
  final Color color;

  /// The colour of the focus border.
  final Color focus;

  /// Called when pressed.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
    excludeSemantics: true,
    builder: (context, states, _) => RawTapTargetPadding(
      child: CarbonFocusBorder(
        shown: states.contains(WidgetState.focused),
        color: focus,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: CarbonIcon(CarbonIcons.close, size: 16, color: color),
          ),
        ),
      ),
    ),
  );
}
