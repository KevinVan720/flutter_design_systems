import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/marks.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'route_theme.dart';

/// A panel at a phone's foot, as wide as the window, with two round corners.
/// [showAntPopup] shows one.
///
/// {@category Overlays}
class AntPopup extends StatelessWidget {
  /// A panel that holds [child].
  const AntPopup({super.key, this.onClose, this.style, required this.child});

  /// Closes it: a cross at its corner when given.
  final VoidCallback? onClose;

  /// Its look over [AntThemeData.popupStyle]: the panel, the corners and the
  /// padding.
  final AntStyle? style;

  /// What it holds.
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
      child: ClipRRect(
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

/// The cross at a panel's corner. Not exported.
class AntPopupCross extends StatelessWidget {
  /// Calls [onPressed].
  const AntPopupCross({super.key, required this.onPressed});

  /// Closes the panel.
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

/// Shows what [builder] builds on an [AntPopup] that rises from the window's
/// foot. A drag down closes it.
///
/// It is as high as what it holds, up to the clock, and rises over the keyboard;
/// put what may be longer in a scroll view.
///
/// Its future ends with what `Navigator.pop` is given, or null.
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
