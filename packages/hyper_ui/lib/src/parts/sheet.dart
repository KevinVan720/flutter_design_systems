import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/outline.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'toast.dart';

// The grip at a bottom sheet's top: it grows a little while it is held. It
// takes a touch further down than it is drawn.
class _Grip extends StatelessWidget {
  const _Grip({required this.layers});

  final List<HyperStyle?> layers;

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) {
      final part = HyperPart(context, layers, states);
      final c = part.colors;
      return Padding(
        padding: const EdgeInsets.only(top: 5.5, bottom: 31.5),
        child: Center(
          heightFactor: 1,
          child: HyperSprung(
            value: states.contains(WidgetState.dragged) || part.isPressed
                ? 1.15
                : 1,
            motion: HyperMotion.grow,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: HyperSurface(
              states: states,
              feel: part.feel,
              face: HyperFace(
                fill: c.grip,
                radius: 2,
                line: part.isFocused ? 1 : 0,
              ),
              child: const SizedBox(width: 56, height: 3),
            ),
          ),
        ),
      );
    },
  );
}

// A sheet's title between its button to close and what stands at its end.
Widget? _head(
  HyperPart part,
  Widget? title,
  VoidCallback? onClose,
  Widget? trailing,
) {
  if (title == null && onClose == null && trailing == null) return null;
  Widget side(Widget? child, AlignmentGeometry at) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    child: child == null
        ? null
        : Align(alignment: at, widthFactor: 1, heightFactor: 1, child: child),
  );
  return Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Row(
      children: [
        side(
          onClose == null
              ? null
              : Builder(
                  builder: (context) => HyperIconButton.plain(
                    icon: const HyperIcon(HyperIcons.close, size: 23),
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .closeButtonLabel,
                    onPressed: onClose,
                  ),
                ),
          AlignmentDirectional.centerStart,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: title == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: part.text(
                      part.theme.textTheme.headline,
                      part.ink(part.colors.ink),
                    ),
                    textAlign: TextAlign.center,
                    child: title,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        side(trailing, AlignmentDirectional.centerEnd),
      ],
    ),
  );
}

Widget _body(
  BuildContext context,
  HyperPart part, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required Widget? trailing,
  required List<Widget> actions,
  required EdgeInsets padding,
  ScrollController? controller,
  bool expand = false,
}) => RawScrollingBody(
  minChildHeight: hyperFieldRoom(context),
  childMayScroll: true,
  controller: controller,
  expand: expand,
  padding: padding,
  top: _head(part, title, onClose, trailing),
  bottom: hyperFoot(actions, gap: 16),
  child: DefaultTextStyle(style: part.theme.textTheme.body, child: child),
);

/// A sheet at the window's foot: a grip, a title between two round buttons,
/// what the app puts on it and the buttons under that. [showHyperBottomSheet]
/// shows one.
///
/// {@category Overlays}
class HyperSheet extends StatelessWidget {
  /// A sheet that holds [child].
  const HyperSheet({
    super.key,
    this.title,
    this.actions = const [],
    this.onClose,
    this.trailing,
    this.scrollController,
    this.style,
    required this.child,
  });

  /// Its heading.
  final Widget? title;

  /// The buttons at its foot, the main one last.
  final List<Widget> actions;

  /// Closes it: a button at the title's start when given.
  final VoidCallback? onClose;

  /// What stands at the title's end: a tick that saves, a menu.
  final Widget? trailing;

  /// Scrolls [child], so that a drag moves the sheet once the content is at
  /// its top.
  final ScrollController? scrollController;

  /// Its look over [HyperThemeData.sheetStyle]: the levers, the
  /// face, the title's words, the corner and the padding.
  final HyperStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).sheetStyle];
    final part = HyperPart(context, layers, const {});
    final padding = part.padding(const EdgeInsets.fromLTRB(12, 0, 12, 20));
    final radius = part.look.borderRadius?.resolve(part.direction).topLeft.x;
    return HyperGround(
      kind: HyperGroundKind.sheet,
      child: HyperSurface(
        // Its foot stays under the screen's when it is pulled up.
        overhang: const EdgeInsets.only(bottom: 80),
        corners: HyperCorners.top,
        states: part.states,
        feel: part.feel,
        face: part
            .face(HyperFace(fill: part.colors.sheet, radius: 36))
            .copyWith(radius: radius ?? 36 * part.feel.corners!),
        child: SafeArea(
          top: false,
          minimum: EdgeInsets.only(bottom: padding.bottom),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Center(child: _Grip(layers: layers)),
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: title == null && onClose == null && trailing == null
                      ? 22
                      : 12,
                ),
                child: _body(
                  context,
                  part,
                  title: title,
                  onClose: onClose,
                  trailing: trailing,
                  actions: actions,
                  controller: scrollController,
                  padding: padding.copyWith(bottom: 0),
                  child: child,
                ),
              ),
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
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows what [builder] builds on a [HyperSheet] that rises from the
/// window's foot. A drag moves it between [snapSizes], and down to close it.
///
/// Its future ends with what `Navigator.pop` is given, or null.
///
/// ```dart
/// showHyperBottomSheet<void>(
///   context: context,
///   title: const Text('Switch task'),
///   builder: (context) => const Tasks(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showHyperBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  Widget? trailing,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  List<double>? snapSizes,
  double maxWidth = 560,
  HyperStyle? style,
}) {
  final theme = HyperTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    HyperSheetRoute<T>(
      snapSizes: snapSizes,
      motion: HyperMotion.sheet,
      closeMotion: HyperMotion.sheetOut,
      useSafeArea: true,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => HyperTheme(
        data: theme,
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: HyperSheet(
              title: title,
              actions: actions,
              onClose: showCloseButton ? details.close : null,
              trailing: trailing,
              scrollController: details.scrollController,
              style: style,
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The route of a sheet that covers the app's bar and stands at the window's
/// foot. [RawBottomSheetRoute] stands a sheet on the bar its toaster knows of;
/// a toaster of the sheet's own knows of none, and shows over the sheet what is
/// said from it. Not exported.
class HyperSheetRoute<T> extends RawBottomSheetRoute<T> {
  /// The route of the sheet [builder] builds.
  HyperSheetRoute({
    required super.builder,
    super.snapSizes,
    super.motion,
    super.closeMotion,
    super.useSafeArea,
    super.barrierDismissible,
    super.barrierColor,
    super.semanticLabel,
  });

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => HyperToaster(
    child: Builder(
      builder: (context) =>
          super.buildPage(context, animation, secondaryAnimation),
    ),
  );
}

/// A sheet as tall as the window at one of its sides, for details beside a
/// page or an app's places on a phone. [showHyperSideSheet] shows one.
///
/// {@category Overlays}
class HyperSideSheet extends StatelessWidget {
  /// A sheet at [edge] that holds [child].
  const HyperSideSheet({
    super.key,
    this.title,
    this.actions = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.style,
    required this.child,
  });

  /// Its heading.
  final Widget? title;

  /// The buttons at its foot, the main one last.
  final List<Widget> actions;

  /// Closes it: a button beside the title when given.
  final VoidCallback? onClose;

  /// The side it stands at.
  final RawSheetEdge edge;

  /// Its look over [HyperThemeData.sheetStyle]: the face, the title's words,
  /// the corner and the padding.
  final HyperStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).sheetStyle,
    ], const {});
    final atLeft =
        (edge == RawSheetEdge.start) == (part.direction == TextDirection.ltr);
    // It stands clear of the window's edges, as the list at a wide window's
    // side does.
    return Padding(
      padding: EdgeInsets.fromLTRB(atLeft ? 12 : 0, 12, atLeft ? 0 : 12, 12),
      child: HyperGround(
        kind: HyperGroundKind.sheet,
        child: HyperSurface(
          states: part.states,
          feel: part.feel,
          face: part.face(
            HyperFace(
              fill: part.colors.sheet,
              radius: 28,
              lift: HyperLift.high,
            ),
          ),
          child: SafeArea(
            child: _body(
              context,
              part,
              title: title,
              onClose: onClose,
              trailing: null,
              actions: actions,
              padding: part.padding(const EdgeInsets.fromLTRB(12, 12, 12, 16)),
              expand: true,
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
      ..add(EnumProperty<RawSheetEdge>('edge', edge))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows what [builder] builds on a [HyperSideSheet] that comes in at
/// [edge], [width] wide or the window less 56. A drag back out closes it.
///
/// ```dart
/// showHyperSideSheet<void>(
///   context: context,
///   title: const Text('Members'),
///   builder: (context) => const Members(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showHyperSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  HyperStyle? style,
}) {
  final theme = HyperTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => HyperTheme(
        data: theme,
        child: RawAboveKeyboard(
          child: HyperSideSheet(
            title: title,
            actions: actions,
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
