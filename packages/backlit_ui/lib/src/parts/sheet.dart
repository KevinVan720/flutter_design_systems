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
import 'float.dart';
import 'select.dart' show backlitPanelLamp, backlitPlainEdge;

// The grip at a bottom sheet's top: its lamp is on while a finger or a pointer
// holds it.
class _Grip extends StatelessWidget {
  const _Grip({required this.layers});

  final List<BacklitStyle?> layers;

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) {
      final part = BacklitPart(context, layers, states);
      final c = part.colors;
      final held = states.contains(WidgetState.dragged) || part.isPressed;
      return SizedBox(
        height: 30,
        child: Center(
          child: BacklitSurface(
            states: states,
            effects: part.effects,
            face: BacklitFace(
              fill: held
                  ? c.value
                  : part.isHovered
                  ? c.inkFaint
                  : c.raisedOver,
              radius: 3,
              gap: 4,
              touch: 0,
              line: part.isFocused ? 1 : 0,
              lamp: held && !part.isPlain ? backlitChosenLamp : null,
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
class BacklitSheetPlace extends StatelessWidget {
  /// [child] with its place found.
  const BacklitSheetPlace({super.key, required this.child});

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

// A sheet's panel, with a wide, soft light behind it on the dimmed page.
BacklitFace _face(BacklitPart part) => BacklitFace(
  fill: part.colors.panel,
  radius: 30,
  touch: 0,
  lamp: part.isPlain ? null : backlitPanelLamp(part, gap: 24),
  edge: part.isPlain ? backlitPlainEdge(part) : null,
);

// A sheet's title and its button to close.
Widget? _head(BacklitPart part, Widget? title, VoidCallback? onClose) {
  if (title == null && onClose == null) return null;
  final c = part.colors;
  return Padding(
    // The cross is taller than the title's line.
    padding: EdgeInsets.only(
      bottom: onClose == null ? backlitTitleGap : backlitTitleGap - 7,
    ),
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
              builder: (context) => BacklitIconButton.plain(
                icon: const BacklitIcon(BacklitIcons.close),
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
  BacklitPart part, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required List<Widget> actions,
  required EdgeInsets padding,
  ScrollController? controller,
  bool expand = false,
}) => RawScrollingBody(
  minChildHeight: backlitFieldRoom(context),
  childMayScroll: true,
  controller: controller,
  expand: expand,
  padding: padding,
  top: _head(part, title, onClose),
  bottom: backlitFoot(actions, gap: 22),
  child: DefaultTextStyle(style: part.theme.textTheme.body, child: child),
);

/// A sheet at the window's foot: a grip, a title, what the app puts on it and
/// the buttons under that. [showBacklitBottomSheet] shows one.
///
/// Over a phone's navigation bar it is a panel of its own, with the bar's
/// margins and all its corners round. So it is in the middle of a wide window,
/// where it has no grip.
///
/// Its grip has a lamp behind it while it is held.
///
/// {@category Overlays}
class BacklitSheet extends StatelessWidget {
  /// A sheet that holds [child].
  const BacklitSheet({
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

  /// Its look over [BacklitThemeData.sheetStyle]: the light, the panel, the
  /// title's words, the corner and the padding.
  final BacklitStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).sheetStyle];
    final part = BacklitPart(context, layers, const {});
    final padding = part.padding(const EdgeInsets.fromLTRB(26, 0, 26, 26));
    final onBar = BacklitSheetPlace.isOnBar(context);
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final sheet = BacklitFloat(
      part: part,
      animation: null,
      dimmed: part.colors.scrim,
      overhang: EdgeInsets.only(
        bottom: dialog
            ? 0
            : onBar
            ? BacklitSheetPlace.overlap
            : 34,
      ),
      face: _face(part),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(
          bottom: math.max(
            0,
            padding.bottom - (onBar ? BacklitSheetPlace.overlap : 0),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (dialog) const SizedBox(height: 22) else _Grip(layers: layers),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows what [builder] builds on a [BacklitSheet] that rises from the
/// window's foot. A drag moves it between [snapSizes], and down to close it. In
/// a window [dialogFrom] wide it stands in the middle, as a dialog; null keeps
/// it at the foot there too.
///
/// Its future ends with what `Navigator.pop` is given, or null.
///
/// ```dart
/// showBacklitBottomSheet<void>(
///   context: context,
///   title: const Text('Switch task'),
///   builder: (context) => const Tasks(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showBacklitBottomSheet<T>({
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
  BacklitStyle? style,
}) {
  final theme = BacklitTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar.
      useSafeArea: true,
      dialogFrom: dialogFrom,
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => BacklitTheme(
        data: theme,
        child: BacklitSheetPlace(
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: BacklitSheet(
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
/// page or an app's places on a phone. [showBacklitSideSheet] shows one.
///
/// {@category Overlays}
class BacklitSideSheet extends StatelessWidget {
  /// A sheet at [edge] that holds [child].
  const BacklitSideSheet({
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

  /// Its look over [BacklitThemeData.sheetStyle]: the light, the panel, the
  /// title's words, the corner and the padding.
  final BacklitStyle? style;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).sheetStyle,
    ], const {});
    final atLeft =
        (edge == RawSheetEdge.start) == (part.direction == TextDirection.ltr);
    return BacklitFloat(
      part: part,
      animation: null,
      dimmed: part.colors.scrim,
      overhang: EdgeInsets.only(left: atLeft ? 34 : 0, right: atLeft ? 0 : 34),
      face: _face(part),
      child: SafeArea(
        child: _body(
          context,
          part,
          title: title,
          onClose: onClose,
          actions: actions,
          padding: part.padding(const EdgeInsets.fromLTRB(26, 22, 26, 26)),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows what [builder] builds on a [BacklitSideSheet] that comes in at
/// [edge], [width] wide or the window less 56. A drag back out closes it.
///
/// ```dart
/// showBacklitSideSheet<void>(
///   context: context,
///   title: const Text('Members'),
///   builder: (context) => const Members(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showBacklitSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  BacklitStyle? style,
}) {
  final theme = BacklitTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => BacklitTheme(
        data: theme,
        child: RawAboveKeyboard(
          child: BacklitSideSheet(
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
