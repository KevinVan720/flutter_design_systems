import 'dart:math' as math;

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
import 'opening.dart';

/// The edge of the window a drawer comes from.
///
/// {@category Overlays}
typedef AntDrawerEdge = RawSheetEdge;

/// A panel along an edge of the window, for more about something on the page:
/// its title and a cross over a line, what it holds, and buttons under it.
///
/// [showAntDrawer] shows one.
///
/// {@category Overlays}
class AntDrawer extends StatelessWidget {
  /// A panel that holds [child].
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

  /// Its title.
  final Widget? title;

  /// What stands at the end of the title's line: buttons.
  final Widget? extra;

  /// What stands under it all, over a line: buttons.
  final Widget? footer;

  /// Closes it: a cross before the title when given.
  final VoidCallback? onClose;

  /// The edge it is at.
  final AntDrawerEdge edge;

  /// Its look over [AntThemeData.drawerStyle]: the panel, its words and the
  /// room round what it holds.
  final AntStyle? style;

  /// What it holds.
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

/// Shows what [builder] builds on an [AntDrawer] that slides in from [edge].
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    _DrawerRoute<T>(
      motion: const RawMotion.timed(duration: antSlow),
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.mask,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => antThemed(
        theme,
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

// Comes and goes on the curve of the original; let go half way it settles as a
// spring.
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

  // The dark behind it goes at the same pace.
  @override
  Curve get barrierCurve => Curves.linear;

  @override
  Simulation createSimulation({required bool forward}) {
    final spring = super.createSimulation(forward: forward);
    final from = controller!.value;
    return (from == 0 || from == 1) && !rawReduceMotionOf(navigator!.context)
        ? _Eased(from: from, to: forward ? 1 : 0)
        : spring;
  }
}

class _Eased extends Simulation {
  _Eased({required this.from, required this.to});

  final double from, to;

  static final double _time = antSlow.inMilliseconds / 1000;

  @override
  double x(double time) => time >= _time
      ? to
      : from + (to - from) * Curves.ease.transform(math.max(0, time / _time));

  @override
  double dx(double time) => (x(time + 0.001) - x(time)) / 0.001;

  @override
  bool isDone(double time) => time >= _time;
}
