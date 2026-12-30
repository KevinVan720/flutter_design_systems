import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'foot.dart';
import 'ground.dart';
import 'opening.dart';
import 'route_theme.dart';
import 'page.dart' show weIsPhone;

/// Whether options open in a sheet: on a phone, with touch.
bool weInSheet(BuildContext context) =>
    weIsPhone(context) && RawTapTargets.of(context).inputOn() == RawInput.touch;

// The grip at the top of a sheet with more than one height: darker while a
// finger or a pointer holds it.
class _Grip extends StatelessWidget {
  const _Grip({required this.layers});

  final List<WeStyle?> layers;

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) {
      final part = WePart(context, layers, states);
      final c = part.colors;
      final held = states.contains(WidgetState.dragged) || part.isPressed;
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Center(
          heightFactor: 1,
          child: WeSurface(
            face: WeFace(
              fill: held || part.isHovered
                  ? c.inkFaint
                  : c.isDark
                  ? c.line
                  : c.page,
              radius: 2,
              focus: part.isFocused,
            ),
            child: const SizedBox(width: 40, height: 4),
          ),
        ),
      );
    },
  );
}

// A sheet's head: the cross at the start and the title in the middle.
Widget? _head(WePart part, Widget? title, VoidCallback? onClose) {
  if (title == null && onClose == null) return null;
  return ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 64),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: onClose == null
                ? null
                : Builder(
                    builder: (context) => Center(
                      child: WeIconButton(
                        icon: const WeIcon(WeIcons.close),
                        semanticLabel: RawWidgetsLocalizations.of(context)
                            .closeButtonLabel,
                        onPressed: onClose,
                      ),
                    ),
                  ),
          ),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Semantics(
                      header: true,
                      child: DefaultTextStyle(
                        style: part.text(
                          part.type.heading,
                          part.ink(part.colors.ink),
                        ),
                        textAlign: TextAlign.center,
                        child: title,
                      ),
                    ),
                  ),
          ),
          // The title keeps the middle of the sheet.
          const SizedBox(width: 48),
        ],
      ),
    ),
  );
}

Widget _body(
  BuildContext context,
  WePart part, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required List<Widget> actions,
  required bool flush,
  required double foot,
  double least = 0,
  ScrollController? controller,
  bool expand = false,
}) {
  final head = _head(part, title, onClose);
  final room = part.padding(
    EdgeInsets.fromLTRB(
      flush ? 0 : 24,
      head == null && !flush ? 24 : 0,
      flush ? 0 : 24,
      flush && actions.isEmpty ? 0 : foot,
    ),
  );
  return RawScrollingBody(
    minChildHeight: weFieldRoom(context),
    childMayScroll: true,
    controller: controller,
    expand: expand,
    top: head,
    bottom: weFoot(actions, bottom: room.bottom),
    child: Padding(
      padding: room.copyWith(bottom: actions.isEmpty ? room.bottom : 0),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(
            0,
            least - (head == null ? 0 : 64) - (actions.isEmpty ? foot : 136),
          ),
        ),
        child: DefaultTextStyle(
          style: part.type.body,
          child: WeGround.card(child: child),
        ),
      ),
    ),
  );
}

/// A sheet at the bottom of the screen, with a title, a content and buttons. In
/// a wide window it is in the middle.
///
/// Open it with [showWeBottomSheet].
///
/// {@category Overlays}
class WeSheet extends StatelessWidget {
  /// A sheet with [child].
  const WeSheet({
    super.key,
    this.title,
    this.actions = const [],
    this.onClose,
    this.showGrip = false,
    this.flush = false,
    this.scrollController,
    this.style,
    required this.child,
  });

  /// The title.
  final Widget? title;

  /// The buttons at the bottom, with the main one last.
  final List<Widget> actions;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// Whether it has a handle at the top, to drag it higher or to close it.
  final bool showGrip;

  /// Whether [child] has no space at its sides, such as for rows.
  final bool flush;

  /// The controller for scrolling [child]. With that of the route, a drag at
  /// the top of the content moves the sheet.
  final ScrollController? scrollController;

  /// Its style, over [WeThemeData.sheetStyle]. `foregroundColor` and
  /// `textStyle` are for the title.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).sheetStyle];
    final part = WePart(context, layers, const {});
    final block = !weIsPhone(context);
    final round = Radius.circular(part.corners.sheet);
    final face = part.face(
      WeFace(
        fill: part.colors.card,
        corners: BorderRadius.vertical(
          top: round,
          bottom: block ? round : Radius.zero,
        ),
      ),
    );
    return WeSurface(
      overhang: EdgeInsets.only(bottom: block ? 0 : 24),
      face: face,
      child: RawClipRRect(
        borderRadius: face.corners!,
        child: SafeArea(
          top: false,
          bottom: !block,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showGrip && !block) _Grip(layers: layers),
              Flexible(
                child: _body(
                  context,
                  part,
                  title: title,
                  onClose: onClose,
                  actions: actions,
                  flush: flush,
                  controller: scrollController,
                  foot: block ? 32 : (actions.isEmpty ? 40 : 64),
                  // A sheet of a phone is never lower.
                  least: block ? 0 : 255,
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
      ..add(FlagProperty('flush', value: flush, ifTrue: 'flush'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// Opens a sheet at the bottom of the screen, or in the middle of a wide
/// window. Returns what it is closed with; null when the user closes it another
/// way.
///
/// On a phone it closes with a drag down; with [snapSizes] it stops at these
/// heights, each a share of the screen.
///
/// ```dart
/// showWeBottomSheet<void>(
///   context: context,
///   title: const Text('Switch task'),
///   flush: true,
///   builder: (context) => const Tasks(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showWeBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  bool flush = false,
  List<double>? snapSizes,
  double maxWidth = 480,
  WeStyle? style,
}) => Navigator.of(context, rootNavigator: true).push<T>(
  weSheetRoute<T>(
    context,
    builder: builder,
    title: title,
    actions: actions,
    semanticLabel: semanticLabel,
    barrierDismissible: barrierDismissible,
    showCloseButton: showCloseButton,
    flush: flush,
    snapSizes: snapSizes,
    maxWidth: maxWidth,
    style: style,
  ),
);

/// The route of [showWeBottomSheet].
Route<T> weSheetRoute<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  bool flush = false,
  List<double>? snapSizes,
  double maxWidth = 480,
  WeStyle? style,
}) {
  final theme = WeOverPage.themeOf(context);
  Widget sheet(VoidCallback close, [ScrollController? controller]) => WeSheet(
    title: title,
    actions: actions,
    onClose: showCloseButton ? close : null,
    showGrip: snapSizes != null,
    flush: flush,
    scrollController: controller,
    style: style,
    child: Builder(builder: builder),
  );
  final dressed = weRouteTheme(context);
  if (!weIsPhone(context)) {
    return RawModalDialogRoute<T>(
      motion: weDialogMotion,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        FadeTransition(
          opacity: details.animation,
          child: RawAboveKeyboard(
            child: SafeArea(
              minimum: const EdgeInsets.all(32),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: maxWidth,
                    maxHeight: 736,
                  ),
                  child: Builder(
                    builder: (context) =>
                        sheet(() => Navigator.of(context).maybePop()),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  return RawBottomSheetRoute<T>(
    motion: weSheetMotion,
    snapSizes: snapSizes,
    useSafeArea: true,
    coversNavigationBar: true,
    barrierDismissible: barrierDismissible,
    barrierColor: theme.colors.scrim,
    semanticLabel: semanticLabel,
    builder: (context, details) =>
        dressed(sheet(details.close, details.scrollController)),
  );
}

/// A sheet at the side of the window, for details beside a page.
///
/// Open it with [showWeSideSheet].
///
/// {@category Overlays}
class WeSideSheet extends StatelessWidget {
  /// A sheet with [child].
  const WeSideSheet({
    super.key,
    this.title,
    this.actions = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.flush = false,
    this.style,
    required this.child,
  });

  /// The title.
  final Widget? title;

  /// The buttons at the bottom, with the main one last.
  final List<Widget> actions;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// The side of the window.
  final RawSheetEdge edge;

  /// Whether [child] has no space at its sides, such as for rows.
  final bool flush;

  /// Its style, over [WeThemeData.sheetStyle]. `foregroundColor` and
  /// `textStyle` are for the title.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).sheetStyle,
    ], const {});
    final atLeft =
        (edge == RawSheetEdge.start) == (part.direction == TextDirection.ltr);
    return WeSurface(
      overhang: EdgeInsets.only(left: atLeft ? 24 : 0, right: atLeft ? 0 : 24),
      face: part.face(
        WeFace(
          fill: part.colors.card,
          corners: BorderRadius.horizontal(
            left: atLeft ? Radius.zero : Radius.circular(part.corners.sheet),
            right: atLeft ? Radius.circular(part.corners.sheet) : Radius.zero,
          ),
        ),
      ),
      child: SafeArea(
        child: _body(
          context,
          part,
          title: title,
          onClose: onClose,
          actions: actions,
          flush: flush,
          foot: 32,
          expand: true,
          child: child,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// Opens a sheet at the side of the window and returns what it is closed with;
/// null when the user closes it another way.
///
/// Use it for details beside a page. It is [width] wide, but always leaves 56
/// of the window free. A drag to the side closes it.
///
/// ```dart
/// showWeSideSheet<void>(
///   context: context,
///   title: const Text('Members'),
///   builder: (context) => const Members(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showWeSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 320,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  bool flush = false,
  WeStyle? style,
}) {
  final theme = WeOverPage.themeOf(context);
  final dressed = weRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: weSheetMotion,
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        RawAboveKeyboard(
          child: WeSideSheet(
            title: title,
            actions: actions,
            edge: edge,
            flush: flush,
            onClose: showCloseButton ? sheet.close : null,
            style: style,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}
