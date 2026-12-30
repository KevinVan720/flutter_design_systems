import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'route_theme.dart';

/// A sheet at the bottom of a phone, as wide as the screen.
///
/// [showAntPopup] opens one.
///
/// {@category Overlays}
class AntPopup extends StatelessWidget {
  /// A sheet with [child].
  const AntPopup({super.key, this.onClose, this.style, required this.child});

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// Its style, over [AntThemeData.popupStyle].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius`, `shadows` and
  /// `padding`.
  final AntStyle? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).popupStyle,
    ], const {});
    final face = AntFace(
      fill: part.isMobile ? part.colors.container : part.colors.elevated,
      corners: BorderRadius.vertical(top: Radius.circular(part.corners.lg)),
    );
    final close = onClose;
    return part.surface(
      face,
      child: RawClipRRect(
        borderRadius: part.cornersOf(face),
        child: Stack(
          children: [
            Padding(
              padding: part.padding(EdgeInsets.zero),
              child: SafeArea(top: false, child: child),
            ),
            if (close != null)
              PositionedDirectional(
                top: 8,
                end: 8,
                child: AntPopupCross(onPressed: close),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<AntStyle>('style', style, defaultValue: null),
    );
  }
}

/// The close button of a sheet.
class AntPopupCross extends StatelessWidget {
  /// A button that calls [onPressed].
  const AntPopupCross({super.key, required this.onPressed});

  /// Called when pressed.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AntReach(
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) {
        final part = AntPart(context, const [], states);
        final c = part.colors;
        return AntPressable(
          minSize: Size.zero,
          child: part.surface(
            AntFace(
              fill: c.fill.withValues(alpha: 0),
              radius: part.corners.sm,
              focusGap: -2,
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: AntIcon(
                AntMarks.close,
                size: 18,
                color: part.isPressed || part.isHovered
                    ? c.text
                    : c.textTertiary,
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Opens an [AntPopup] with what [builder] builds. Returns the value given to
/// `Navigator.pop`, or null.
///
/// A drag down closes it.
///
/// It is as high as its content, up to the status bar: put a long content in a
/// scroll view.
///
/// ```dart
/// showAntPopup<void>(
///   context: context,
///   semanticLabel: 'Switch task',
///   builder: (context) => const Tasks(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showAntPopup<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? semanticLabel,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  AntStyle? style,
}) {
  final theme = AntTheme.of(context);
  final dressed = antRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      motion: antPopupMotion,
      barrierBuilder: antPhoneMask(theme.colors.mask, motion: antPopupMotion),
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.mask,
      semanticLabel: semanticLabel,
      coversNavigationBar: true,
      useSafeArea: true,
      builder: (context, details) => dressed(
        AntPopup(
          onClose: showCloseButton ? details.close : null,
          style: style,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}
