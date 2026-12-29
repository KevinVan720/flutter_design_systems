import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'foot.dart';
import 'opening.dart';
import 'route_theme.dart';

// The grip at a bottom sheet's top: darker while a finger or a pointer holds
// it.
class _Grip extends StatelessWidget {
  const _Grip({required this.layers});

  final List<NothingStyle?> layers;

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) {
      final part = NothingPart(context, layers, states);
      final c = part.colors;
      final held = states.contains(WidgetState.dragged) || part.isPressed;
      return SizedBox(
        height: 24,
        child: Center(
          child: NothingSurface(
            face: NothingFace(
              fill: held || part.isHovered ? c.inkMuted : c.inkFaint,
              radius: 2,
              focus: part.isFocused ? 1 : 0,
            ),
            child: const SizedBox(width: 36, height: 4),
          ),
        ),
      );
    },
  );
}

// Whether a sheet stands clear of a wide window's foot, with all its corners
// round, rather than on a phone's.
bool _floats(BuildContext context) => MediaQuery.sizeOf(context).width >= 900;

// A sheet's title in the middle and its button to close at the end.
Widget? _head(NothingPart part, Widget? title, VoidCallback? onClose) {
  if (title == null && onClose == null) return null;
  final side = part.height;
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        // The title keeps the middle of the sheet.
        SizedBox(width: onClose == null ? 0 : side + 8),
        Expanded(
          child: title == null
              ? const SizedBox.shrink()
              : Semantics(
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
        if (onClose != null) ...[
          const SizedBox(width: 8),
          Builder(
            builder: (context) => NothingIconButton.plain(
              icon: const NothingIcon(NothingIcons.close),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .closeButtonLabel,
              onPressed: onClose,
            ),
          ),
        ],
      ],
    ),
  );
}

Widget _body(
  BuildContext context,
  NothingPart part, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required List<Widget> actions,
  required EdgeInsets padding,
  ScrollController? controller,
  bool expand = false,
}) => RawScrollingBody(
  minChildHeight: nothingFieldRoom(context),
  childMayScroll: true,
  controller: controller,
  expand: expand,
  padding: padding,
  top: _head(part, title, onClose),
  bottom: nothingFoot(actions, gap: 18),
  child: DefaultTextStyle(style: part.type.body, child: child),
);

/// A sheet at the window's foot: a grip, a title, what the app puts on it and
/// the buttons under that. [showNothingBottomSheet] shows one.
///
/// On a wide window it floats a little over the foot.
///
/// {@category Overlays}
class NothingSheet extends StatelessWidget {
  /// A sheet that holds [child].
  const NothingSheet({
    super.key,
    this.title,
    this.actions = const [],
    this.onClose,
    this.scrollController,
    this.style,
    required this.child,
  });

  /// Its heading.
  final Widget? title;

  /// The buttons at its foot, the main one last.
  final List<Widget> actions;

  /// Closes it: a button beside the title when given.
  final VoidCallback? onClose;

  /// Scrolls [child], so that a drag moves the sheet once the content is at
  /// its top.
  final ScrollController? scrollController;

  /// Its look over [NothingThemeData.sheetStyle]: the face,
  /// the title's words, the corner and the padding.
  final NothingStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).sheetStyle];
    final part = NothingPart(context, layers, const {});
    final floats = _floats(context);
    final padding = part.padding(
      EdgeInsets.fromLTRB(12, floats ? 16 : 0, 12, floats ? 16 : 28),
    );
    final round = Radius.circular(part.corners.sheet);
    final sheet = NothingSurface(
      overhang: EdgeInsets.only(bottom: floats ? 0 : 24),
      face: part.face(
        NothingFace(
          fill: part.colors.page,
          corners: BorderRadius.vertical(
            top: round,
            bottom: floats ? round : Radius.zero,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: padding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!floats) _Grip(layers: layers),
            Flexible(
              child: _body(
                context,
                part,
                title: title,
                onClose: onClose,
                actions: actions,
                controller: scrollController,
                padding: padding.copyWith(bottom: 0),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
    return floats
        ? Padding(padding: const EdgeInsets.only(bottom: 32), child: sheet)
        : sheet;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows what [builder] builds on a [NothingSheet] that rises from the
/// window's foot. A drag moves it between [snapSizes], and down to close it.
///
/// Its future ends with what `Navigator.pop` is given, or null.
///
/// ```dart
/// showNothingBottomSheet<void>(
///   context: context,
///   title: const Text('Switch task'),
///   builder: (context) => const Tasks(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showNothingBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  List<double>? snapSizes,
  double maxWidth = 560,
  NothingStyle? style,
}) {
  final theme = NothingOverPage.themeOf(context);
  final dressed = nothingRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Over the navigation bar, as on every phone.
      coversNavigationBar: true,
      motion: nothingSheetMotion,
      closeMotion: nothingSheetMotion,
      snapSizes: snapSizes,
      useSafeArea: true,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => dressed(
        Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: NothingSheet(
              title: title,
              actions: actions,
              onClose: showCloseButton ? details.close : null,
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

/// A sheet as tall as the window at one of its sides, for details beside a
/// page or an app's places on a phone. [showNothingSideSheet] shows one.
///
/// {@category Overlays}
class NothingSideSheet extends StatelessWidget {
  /// A sheet at [edge] that holds [child].
  const NothingSideSheet({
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

  /// Its look over [NothingThemeData.sheetStyle]: the face, the title's words,
  /// the corner and the padding.
  final NothingStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).sheetStyle,
    ], const {});
    final atLeft =
        (edge == RawSheetEdge.start) == (part.direction == TextDirection.ltr);
    return NothingSurface(
      overhang: EdgeInsets.only(left: atLeft ? 24 : 0, right: atLeft ? 0 : 24),
      face: part.face(
        NothingFace(
          fill: part.colors.page,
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
          padding: part.padding(const EdgeInsets.fromLTRB(12, 16, 12, 16)),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows what [builder] builds on a [NothingSideSheet] that comes in at
/// [edge], [width] wide or the window less 56. A drag back out closes it.
///
/// ```dart
/// showNothingSideSheet<void>(
///   context: context,
///   title: const Text('Members'),
///   builder: (context) => const Members(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showNothingSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  NothingStyle? style,
}) {
  final theme = NothingOverPage.themeOf(context);
  final dressed = nothingRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: nothingSheetMotion,
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        RawAboveKeyboard(
          child: NothingSideSheet(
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
