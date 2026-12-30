import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/fading.dart';
import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'route_theme.dart';

// The grip at a bottom sheet's top: it grows a little while it is held.
class _Grip extends StatelessWidget {
  const _Grip({required this.layers});

  final List<OneStyle?> layers;

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) {
      final part = OnePart(context, layers, states);
      final c = part.colors;
      return SizedBox(
        height: 20,
        child: Center(
          child: OneSprung(
            value: states.contains(WidgetState.dragged) || part.isPressed
                ? 1.15
                : 1,
            motion: OneMotion.grow,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: OneSurface(
              states: states,
              feel: part.feel,
              face: OneFace(
                fill: c.grip,
                radius: 2,
                line: part.isFocused ? 1 : 0,
              ),
              child: const SizedBox(width: 36, height: 4),
            ),
          ),
        ),
      );
    },
  );
}

// A sheet's title, with what stands at its end.
Widget? _head(
  OnePart part,
  Widget? title,
  VoidCallback? onClose,
  Widget? trailing,
) {
  if (title == null && onClose == null && trailing == null) return null;
  return Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 14, 10),
    child: Row(
      children: [
        Expanded(
          child: title == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Semantics(
                    header: true,
                    child: DefaultTextStyle(
                      style: part.text(
                        part.theme.textTheme.title,
                        part.ink(part.colors.ink),
                      ),
                      child: title,
                    ),
                  ),
                ),
        ),
        ?trailing,
        if (onClose != null)
          Builder(
            builder: (context) => OneIconButton.plain(
              icon: const OneIcon(OneIcons.close),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .closeButtonLabel,
              onPressed: onClose,
            ),
          ),
      ],
    ),
  );
}

Widget _body(
  BuildContext context,
  OnePart part, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required Widget? trailing,
  required List<Widget> actions,
  required EdgeInsets padding,
  ScrollController? controller,
  bool expand = false,
}) {
  final foot = oneFoot(actions, gap: 16);
  return RawScrollingBody(
    minChildHeight: oneFieldRoom(context),
    childMayScroll: true,
    controller: controller,
    expand: expand,
    padding: EdgeInsets.only(top: padding.top, bottom: padding.bottom),
    top: _head(part, title, onClose, trailing),
    bottom: foot == null
        ? null
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: foot,
          ),
    child: Padding(
      padding: EdgeInsets.only(left: padding.left, right: padding.right),
      child: DefaultTextStyle(style: part.theme.textTheme.body, child: child),
    ),
  );
}

// How far what a sheet holds stands from its sides: at the title's edge, or
// where rows with a face of their own stand.
double _sides(Widget? title) => title == null ? 10 : 24;

/// A sheet at the window's foot, a card clear of its edges: a grip, a title,
/// what the app puts on it and its buttons, which are words. In the middle of a
/// wide window it has no grip. [showOneBottomSheet] shows one.
///
/// What it holds lines up with the title. Without a title, or with rows and
/// cards that have a face of their own, it stands 10 from the sides; a
/// [OneStyle.padding] in [style] says so.
///
/// {@category Overlays}
class OneSheet extends StatelessWidget {
  /// A sheet that holds [child].
  const OneSheet({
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

  /// Closes it: a button at the title's end when given.
  final VoidCallback? onClose;

  /// What stands at the title's end: a tick that saves, a menu.
  final Widget? trailing;

  /// Scrolls [child], so that a drag moves the sheet once the content is at
  /// its top.
  final ScrollController? scrollController;

  /// Its look over [OneThemeData.sheetStyle]: the feel, the
  /// face, the title's words, the corner and the padding.
  final OneStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).sheetStyle];
    final part = OnePart(context, layers, const {});
    final sides = _sides(title);
    final padding = part.padding(EdgeInsets.fromLTRB(sides, 0, sides, 15));
    return OneGround(
      kind: OneGroundKind.sheet,
      child: OneSurface(
        states: part.states,
        feel: part.feel,
        face: part.face(OneFace(fill: part.colors.sheet)),
        child: SafeArea(
          top: false,
          bottom: false,
          minimum: EdgeInsets.only(bottom: padding.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (RawBottomSheetRoute.isDialogOf(context))
                const SizedBox(height: 16)
              else
                _Grip(layers: layers),
              Flexible(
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Shows what [builder] builds on a [OneSheet] that rises from the
/// window's foot. A drag moves it between [snapSizes], and down to close it.
///
/// On a large screen a pop-up of One UI's stands free of the foot: in a window
/// [dialogFrom] wide it is in the middle, as a dialog; null keeps it at the foot
/// there too. There it has no grip, so it has a button to close beside the title,
/// unless [showCloseButton] says otherwise.
///
/// Its future ends with what `Navigator.pop` is given, or null.
///
/// ```dart
/// showOneBottomSheet<void>(
///   context: context,
///   title: const Text('Switch task'),
///   builder: (context) => const Tasks(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showOneBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  Widget? trailing,
  bool barrierDismissible = true,
  bool? showCloseButton,
  List<double>? snapSizes,
  double maxWidth = 560,
  double? dialogFrom = 600,
  OneStyle? style,
}) {
  final theme = OneTheme.of(context);
  final dressed = oneRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    OneBottomRoute<T>(
      snapSizes: snapSizes,
      useSafeArea: true,
      dialogFrom: dialogFrom,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => dressed(
        Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SafeArea(
              top: false,
              // A low window has no room to spare; round a dialog the route
              // leaves it.
              minimum: details.isDialog
                  ? EdgeInsets.zero
                  : EdgeInsets.fromLTRB(
                      10,
                      0,
                      10,
                      MediaQuery.sizeOf(context).height < 480 ? 10 : 22,
                    ),
              child: OneSheet(
                title: title,
                actions: actions,
                onClose: showCloseButton ?? details.isDialog
                    ? details.close
                    : null,
                trailing: trailing,
                scrollController: details.scrollController,
                style: style,
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A sheet as tall as the window at one of its sides: at the end for details
/// beside a page, at the start for an app's places on a phone. [showOneSideSheet]
/// shows one.
///
/// What it holds lines up with the title. Without a title, as for an app's
/// places, it stands 10 from the sides, and [OneStyle.padding] sets it.
///
/// {@category Overlays}
class OneSideSheet extends StatelessWidget {
  /// A sheet at [edge] that holds [child].
  const OneSideSheet({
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

  /// Its look over [OneThemeData.sheetStyle]: the face, the title's words,
  /// the corner and the padding.
  final OneStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).sheetStyle,
    ], const {});
    final sides = _sides(title);
    final atLeft =
        (edge == RawSheetEdge.start) == (part.direction == TextDirection.ltr);
    // It stands clear of the window's edges.
    return Padding(
      padding: EdgeInsets.fromLTRB(atLeft ? 10 : 0, 10, atLeft ? 0 : 10, 10),
      child: OneGround(
        kind: OneGroundKind.sheet,
        child: OneSurface(
          states: part.states,
          feel: part.feel,
          face: part.face(OneFace(fill: part.colors.side, lift: OneLift.high)),
          child: SafeArea(
            child: _body(
              context,
              part,
              title: title,
              onClose: onClose,
              trailing: null,
              actions: actions,
              padding: part.padding(EdgeInsets.fromLTRB(sides, 12, sides, 12)),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Shows what [builder] builds on a [OneSideSheet] that comes in at
/// [edge], [width] wide or the window less 56. A drag back out closes it. The
/// page behind it isn't darkened, unless [barrierColor] does it.
///
/// ```dart
/// showOneSideSheet<void>(
///   context: context,
///   title: const Text('Members'),
///   builder: (context) => const Members(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showOneSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 321,
  Color? barrierColor,
  bool barrierDismissible = true,
  bool showCloseButton = false,
  OneStyle? style,
}) {
  final theme = OneTheme.of(context);
  final dressed = oneRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SideRoute<T>(
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor ?? theme.colors.page.withValues(alpha: 0),
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        RawAboveKeyboard(
          child: OneSideSheet(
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

class _SideRoute<T> extends RawSideSheetRoute<T> with OneRouteFade<T> {
  _SideRoute({
    required super.builder,
    super.edge,
    super.width,
    super.barrierDismissible,
    super.barrierColor,
    super.semanticLabel,
  });

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => OneOverBar(
    child: super.buildPage(context, animation, secondaryAnimation),
  );
}
