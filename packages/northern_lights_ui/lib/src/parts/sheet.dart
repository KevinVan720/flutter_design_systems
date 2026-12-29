import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'route_theme.dart';

// The grip at a bottom sheet's top: lit while a finger or a pointer holds it.
class _Grip extends StatelessWidget {
  const _Grip({required this.layers});

  final List<AuroraStyle?> layers;

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) {
      final part = AuroraPart(context, layers, states);
      final c = part.colors;
      final held = states.contains(WidgetState.dragged) || part.isPressed;
      return SizedBox(
        height: 26,
        child: Center(
          child: AuroraSurface(
            states: states,
            effects: part.effects,
            face: AuroraFace(
              fill: held
                  ? c.inkMuted
                  : part.isHovered
                  ? c.inkFaint
                  : c.chosenOver,
              hairline: 0,
              radius: 3,
              reach: 0,
              line: part.isFocused ? 1 : 0,
              flare: held && !part.isPlain
                  ? const AuroraFlare(width: 1, height: 5, white: 0.4)
                  : null,
            ),
            child: const SizedBox(width: 40, height: 5),
          ),
        ),
      );
    },
  );
}

/// Tells a sheet whether it stands on a phone's navigation bar, over which
/// ui_core keeps it, or at the window's foot. Not exported.
class AuroraSheetPlace extends StatelessWidget {
  /// [child] with its place found.
  const AuroraSheetPlace({super.key, required this.child});

  /// The sheet.
  final Widget child;

  /// How far a sheet drawn on a bar reaches into the room the bar keeps over
  /// itself.
  static const double overlap = 12;

  /// Whether the sheet round [context] stands on a bar.
  static bool isOnBar(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SheetPlace>()?.onBar ?? false;

  @override
  Widget build(BuildContext context) {
    // A dialog stands on nothing.
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final view = View.of(context);
    final keyboard = view.viewInsets.bottom / view.devicePixelRatio;
    final height = MediaQuery.sizeOf(context).height;
    return LayoutBuilder(
      builder: (context, room) => _SheetPlace(
        onBar: !dialog && height - room.maxHeight > keyboard + 1,
        child: child,
      ),
    );
  }
}

class _SheetPlace extends InheritedWidget {
  const _SheetPlace({required this.onBar, required super.child});

  final bool onBar;

  @override
  bool updateShouldNotify(_SheetPlace old) => onBar != old.onBar;
}

// A sheet's title and its button to close.
Widget? _head(AuroraPart part, Widget? title, VoidCallback? onClose) {
  if (title == null && onClose == null) return null;
  final c = part.colors;
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: title == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: part.text(
                      part.theme.textTheme.title,
                      part.ink(c.ink),
                    ),
                    child: title,
                  ),
                ),
        ),
        if (onClose != null) ...[
          const SizedBox(width: 8),
          // The cross ends where what is under it ends.
          Transform.translate(
            offset: Offset(
              part.direction == TextDirection.ltr
                  ? part.height / 2 - 9
                  : 9 - part.height / 2,
              0,
            ),
            child: Builder(
              builder: (context) => AuroraIconButton.plain(
                icon: const AuroraIcon(AuroraIcons.close),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .closeButtonLabel,
                onPressed: onClose,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

Widget _body(
  BuildContext context,
  AuroraPart part, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required List<Widget> actions,
  required EdgeInsets padding,
  ScrollController? controller,
  bool expand = false,
}) => RawScrollingBody(
  minChildHeight: auroraFieldRoom(context),
  childMayScroll: true,
  controller: controller,
  expand: expand,
  padding: padding,
  top: _head(part, title, onClose),
  bottom: auroraFoot(actions, gap: 18),
  child: DefaultTextStyle(style: part.theme.textTheme.body, child: child),
);

/// A sheet at the window's foot: a grip, a title, what the app puts on it and
/// the buttons under that. [showAuroraBottomSheet] shows one.
///
/// Over a phone's navigation bar it is a panel of its own, with the bar's
/// margins and all its corners round. So it is in the middle of a wide window,
/// where it has no grip.
///
/// Its grip is lit while it is held.
///
/// {@category Overlays}
class AuroraSheet extends StatelessWidget {
  /// A sheet that holds [child].
  const AuroraSheet({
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

  /// Its look over [AuroraThemeData.sheetStyle]: the light of its grip, the
  /// face, the title's words, the corner and the padding.
  final AuroraStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).sheetStyle];
    final part = AuroraPart(context, layers, const {});
    final padding = part.padding(const EdgeInsets.fromLTRB(20, 0, 20, 20));
    final onBar = AuroraSheetPlace.isOnBar(context);
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final sheet = AuroraSurface(
      overhang: EdgeInsets.only(
        bottom: dialog
            ? 0
            : onBar
            ? AuroraSheetPlace.overlap
            : 24,
      ),
      states: part.states,
      effects: part.effects,
      face: part.face(
        AuroraFace(
          fill: part.colors.float,
          hairline: 0.09,
          radius: 24,
          reach: 0,
          lift: 34,
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(
          bottom: math.max(
            0,
            padding.bottom - (onBar ? AuroraSheetPlace.overlap : 0),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (dialog) const SizedBox(height: 16) else _Grip(layers: layers),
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
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: onBar ? 14 : 0),
      child: sheet,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows what [builder] builds on an [AuroraSheet] that rises from the
/// window's foot. A drag moves it between [snapSizes], and down to close it. In
/// a window [dialogFrom] wide it stands in the middle, as a dialog; null keeps
/// it at the foot there too.
///
/// Its future ends with what `Navigator.pop` is given, or null.
///
/// ```dart
/// showAuroraBottomSheet<void>(
///   context: context,
///   title: const Text('Switch task'),
///   builder: (context) => const Tasks(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showAuroraBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  List<double>? snapSizes,
  double maxWidth = 640,
  double? dialogFrom = 600,
  AuroraStyle? style,
}) {
  final theme = AuroraTheme.of(context);
  final dressed = auroraRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar.
      useSafeArea: true,
      dialogFrom: dialogFrom,
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => dressed(
        AuroraSheetPlace(
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: AuroraSheet(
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
    ),
  );
}

/// A sheet as tall as the window at one of its sides, for details beside a
/// page or an app's places on a phone. [showAuroraSideSheet] shows one.
///
/// {@category Overlays}
class AuroraSideSheet extends StatelessWidget {
  /// A sheet at [edge] that holds [child].
  const AuroraSideSheet({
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

  /// Its look over [AuroraThemeData.sheetStyle]: the face, the title's words,
  /// the corner and the padding.
  final AuroraStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).sheetStyle,
    ], const {});
    final atLeft =
        (edge == RawSheetEdge.start) == (part.direction == TextDirection.ltr);
    return AuroraSurface(
      overhang: EdgeInsets.only(left: atLeft ? 24 : 0, right: atLeft ? 0 : 24),
      states: part.states,
      effects: part.effects,
      face: part.face(
        AuroraFace(
          fill: part.colors.float,
          hairline: 0.09,
          radius: 24,
          reach: 0,
          lift: 34,
        ),
      ),
      child: SafeArea(
        child: _body(
          context,
          part,
          title: title,
          onClose: onClose,
          actions: actions,
          padding: part.padding(const EdgeInsets.fromLTRB(20, 16, 20, 20)),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows what [builder] builds on an [AuroraSideSheet] that comes in at
/// [edge], [width] wide or the window less 56. A drag back out closes it.
///
/// ```dart
/// showAuroraSideSheet<void>(
///   context: context,
///   title: const Text('Members'),
///   builder: (context) => const Members(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showAuroraSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  AuroraStyle? style,
}) {
  final theme = AuroraTheme.of(context);
  final dressed = auroraRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        RawAboveKeyboard(
          child: AuroraSideSheet(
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
