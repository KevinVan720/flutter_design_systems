import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'foot.dart';
import 'ground.dart';
import 'opening.dart';
import 'route_theme.dart';

/// A window over the page with a title, a content and buttons at the bottom,
/// usually one or two [WeButton]s.
///
/// Open it with [showWeDialog].
///
/// {@category Overlays}
class WeDialog extends StatelessWidget {
  /// A dialog with [title].
  const WeDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// The title, usually a question.
  final Widget title;

  /// The text below the title, or a form.
  final Widget? content;

  /// The buttons, with the main one last.
  final List<Widget> actions;

  /// Its style, over [WeThemeData.dialogStyle]. `foregroundColor` and
  /// `textStyle` are for the title, and `maximumSize` sets the largest width.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).dialogStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final face = part.face(WeFace(fill: c.card, radius: part.corners.dialog));
    final room = part.padding(const EdgeInsets.symmetric(horizontal: 24));
    final words = content;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: part.look.maximumSize?.width ?? 320,
      ),
      child: WeOpening(
        animation: _DialogScope.maybeOf(context),
        face: face,
        child: RawClipRRect(
          borderRadius:
              face.corners ?? BorderRadius.circular(part.corners.dialog),
          child: RawScrollingBody(
            minChildHeight: weFieldRoom(context),
            childMayScroll: true,
            top: Semantics(
              header: true,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  room.left,
                  32,
                  room.right,
                  words == null ? 32 : 16,
                ),
                child: Container(
                  alignment: Alignment.center,
                  // Words alone take the room of two lines.
                  constraints: BoxConstraints(
                    minHeight: words == null ? 40 : 0,
                  ),
                  child: DefaultTextStyle(
                    style: part.text(type.title, part.ink(c.ink)),
                    textAlign: TextAlign.center,
                    child: title,
                  ),
                ),
              ),
            ),
            bottom: weCells(context, actions),
            child: words == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: room.copyWith(
                      bottom: room.bottom == 0 ? 32 : room.bottom,
                    ),
                    child: DefaultTextStyle(
                      style: type.body.copyWith(color: c.inkMuted),
                      textAlign: words is Text ? TextAlign.center : null,
                      child: WeGround.card(child: words),
                    ),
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
      ..add(IntProperty('actions', actions.length))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// The animation that opens the dialog around [context]; null outside of one.
Animation<double>? weDialogOpening(BuildContext context) =>
    _DialogScope.maybeOf(context);

// How open the dialog's route is.
class _DialogScope extends InheritedWidget {
  const _DialogScope({required this.animation, required super.child});

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DialogScope>()?.animation;

  @override
  bool updateShouldNotify(_DialogScope old) => animation != old.animation;
}

/// Opens the [WeDialog] that [builder] builds, and returns the value it is
/// closed with.
///
/// A press outside closes it. With [isAlert], for a question that must be
/// answered, it doesn't, unless you set [barrierDismissible].
///
/// ```dart
/// final sure = await showWeDialog<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => WeDialog(
///     title: const Text('Delete this workspace?'),
///     content: const Text('All its recorded hours go with it.'),
///     actions: [
///       WeButton(
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       WeButton.primary(
///         isDestructiveAction: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('Delete'),
///       ),
///     ],
///   ),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showWeDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = WeOverPage.themeOf(context);
  final dressed = weRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: weDialogMotion,
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        _DialogScope(
          animation: details.animation,
          child: RawAboveKeyboard(
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 24,
                  ),
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
