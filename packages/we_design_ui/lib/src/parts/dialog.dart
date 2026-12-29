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

/// A question or a small form over the page: its title and what it says in the
/// middle, and one or two [WeButton]s at its foot, each a cell of words with a
/// thin line round it. Where the words don't fit the cells stand under each
/// other.
///
/// Open it with [showWeDialog].
///
/// {@category Overlays}
class WeDialog extends StatelessWidget {
  /// A dialog named [title].
  const WeDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// What it asks.
  final Widget title;

  /// What it says about it, or the form.
  final Widget? content;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// Its look over [WeThemeData.dialogStyle]: the ground, the title's words, the
  /// corner, the padding round the content and the largest size.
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
        child: ClipRRect(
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

/// How open the dialog round [context] is; null outside one. Not exported.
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

/// Opens the [WeDialog] that [builder] builds over a dimmed page, and
/// gives what it is closed with.
///
/// An [isAlert] dialog asks for an answer: a tap beside it does not close it
/// unless [barrierDismissible] says so.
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
