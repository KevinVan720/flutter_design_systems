import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'route_theme.dart';

/// The side of the window that a drawer comes from.
///
/// {@category Overlays}
typedef AntDrawerEdge = RawSheetEdge;

/// A panel at the side of the window, with a title, a content and buttons.
///
/// [showAntDrawer] opens one.
///
/// {@category Overlays}
class AntDrawer extends StatelessWidget {
  /// A panel with [child] as its content.
  const AntDrawer({
    super.key,
    this.title,
    this.extra,
    this.footer,
    this.onClose,
    this.edge = AntDrawerEdge.end,
    this.style,
    required this.child,
  });

  /// The title.
  final Widget? title;

  /// A widget at the end of the title, such as a button.
  final Widget? extra;

  /// What is below the content, such as buttons.
  final Widget? footer;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// The side of the window it is at.
  final AntDrawerEdge edge;

  /// Its style, over [AntThemeData.drawerStyle]. `sideColor` is also for the
  /// lines in it, and `padding` is around the content.
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final AntStyle? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).drawerStyle,
    ], const {});
    final c = part.colors;
    final m = part.metrics;
    final phone = part.isMobile;
    final line = BorderSide(color: part.look.sideColor ?? c.split);
    final name = title, more = extra, foot = footer, close = onClose;
    final room = phone ? 16.0 : m.lg;
    final atLeft =
        (edge == AntDrawerEdge.start) == (part.direction == TextDirection.ltr);
    return AntSurface(
      face: part.face(
        AntFace(
          fill: phone ? c.container : c.elevated,
          radius: 0,
          // Its shadow falls on the page beside it.
          shadows: [
            for (final s in AntElevation.floating.shadows(isDark: c.isDark))
              BoxShadow(
                color: s.color,
                blurRadius: s.blurRadius,
                spreadRadius: s.spreadRadius,
                offset: Offset(atLeft ? s.offset.dy : -s.offset.dy, 0),
              ),
          ],
        ),
      ),
      child: SafeArea(
        child: DefaultTextStyle(
          style: part.text(part.type.base, part.ink(c.text)),
          child: RawScrollingBody(
            // Room for a field and its name while the keyboard is up.
            minChildHeight: MediaQuery.textScalerOf(context).scale(40) + 40,
            childMayScroll: true,
            expand: true,
            top: name == null && more == null && close == null
                ? null
                : Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: room,
                      vertical: phone ? 12 : m.base,
                    ),
                    decoration: BoxDecoration(border: Border(bottom: line)),
                    child: Row(
                      children: [
                        if (close != null) ...[
                          _DrawerCross(onPressed: close),
                          SizedBox(width: m.xs),
                        ],
                        Expanded(
                          child: name == null
                              ? const SizedBox.shrink()
                              : Semantics(
                                  header: true,
                                  child: DefaultTextStyle(
                                    style: part.type.large.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: c.text,
                                    ),
                                    child: name,
                                  ),
                                ),
                        ),
                        ?more,
                      ],
                    ),
                  ),
            bottom: foot == null
                ? null
                : Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: m.base,
                      vertical: m.xs,
                    ),
                    decoration: BoxDecoration(border: Border(top: line)),
                    child: foot,
                  ),
            child: Padding(
              padding: part.padding(EdgeInsets.all(room)),
              child: child,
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
      ..add(EnumProperty<AntDrawerEdge>('edge', edge))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _DrawerCross extends StatelessWidget {
  const _DrawerCross({required this.onPressed});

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
              fill: part.pick(
                c.fillSecondary.withValues(alpha: 0),
                c.fillSecondary,
                c.fill,
              ),
              radius: part.corners.xs,
            ),
            child: SizedBox.square(
              dimension: 24,
              child: Center(
                child: AntIcon(
                  AntIcons.closeOutlined,
                  size: 16,
                  color: part.isHovered || part.isPressed
                      ? c.text
                      : c.textTertiary,
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Opens an [AntDrawer] that slides in from [edge] and shows what [builder]
/// builds.
///
/// ```dart
/// showAntDrawer<void>(
///   context: context,
///   title: const Text('Harbour film'),
///   builder: (context) => const ProjectForm(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showAntDrawer<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  Widget? extra,
  Widget? footer,
  String? semanticLabel,
  AntDrawerEdge edge = AntDrawerEdge.end,
  double width = 378,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  AntStyle? style,
}) {
  final theme = AntTheme.of(context);
  final dressed = antRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _DrawerRoute<T>(
      motion: const RawMotion.timed(
        duration: antSlow,
        curve: Curves.ease,
        // As a transition of the original: the same curve over the time back.
        reverseCurve: FlippedCurve(Curves.ease),
        exact: true,
      ),
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.mask,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        RawAboveKeyboard(
          child: AntDrawer(
            title: title,
            extra: extra,
            footer: footer,
            edge: edge,
            onClose: showCloseButton ? sheet.close : null,
            style: style,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

// The dark behind it goes at the same pace.
class _DrawerRoute<T> extends RawSideSheetRoute<T> {
  _DrawerRoute({
    required super.builder,
    required super.edge,
    required super.width,
    required super.barrierDismissible,
    required super.barrierColor,
    required super.semanticLabel,
    required super.motion,
  });

  @override
  Curve get barrierCurve => Curves.linear;
}
