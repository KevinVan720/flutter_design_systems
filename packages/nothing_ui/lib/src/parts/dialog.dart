import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'foot.dart';
import 'ground.dart';
import 'opening.dart';
import 'route_theme.dart';

/// A question or a small form over the page: its title, what it says, and one
/// or two buttons at the end of its foot. Buttons that are [NothingButton.expand]
/// stand under each other, and the words over them in the middle.
///
/// A field in it is a line under its words rather than a box, unless its style
/// gives it a ground or a corner.
///
/// Open it with [showNothingDialog].
///
/// {@category Overlays}
class NothingDialog extends StatelessWidget {
  /// A dialog named [title].
  const NothingDialog({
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

  /// Its look over [NothingThemeData.dialogStyle]: the panel, the
  /// title's words, the corner, the padding and the largest size.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).dialogStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final widest = part.look.maximumSize?.width;
    final stacked = nothingStacks(actions);
    final words = stacked
        ? type.title
        : NothingTextTheme.sized(type.title, part.isCompact ? 20 : 24);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widest ?? 368),
      child: NothingOpening(
        part: part,
        animation: _DialogScope.maybeOf(context),
        from: nothingDialogFrom,
        fromAtEnd: nothingDialogFromAtEnd,
        face: NothingFace(
          fill: c.panel,
          radius: stacked ? part.corners.dialog * 5 / 7 : part.corners.dialog,
        ),
        child: RawScrollingBody(
          padding: part.padding(
            stacked
                ? const EdgeInsets.fromLTRB(16, 26, 16, 20)
                : const EdgeInsets.fromLTRB(25, 22, 25, 16),
          ),
          minChildHeight: nothingFieldRoom(context),
          childMayScroll: true,
          top: Semantics(
            header: true,
            child: SizedBox(
              width: double.infinity,
              child: DefaultTextStyle(
                style: part.text(words, part.ink(stacked ? c.ink : c.main)),
                textAlign: stacked ? TextAlign.center : TextAlign.start,
                child: title,
              ),
            ),
          ),
          bottom: nothingFoot(actions),
          child: content == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: EdgeInsets.only(top: stacked ? 22 : 12),
                  child: DefaultTextStyle(
                    style: type.reading.copyWith(color: c.inkMuted),
                    textAlign: stacked && content is Text
                        ? TextAlign.center
                        : null,
                    child: NothingGround.dialog(child: content!),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// How open the dialog round [context] is; null outside one. Not exported.
Animation<double>? nothingDialogOpening(BuildContext context) =>
    _DialogScope.maybeOf(context);

/// The size a dialog starts to open at, and the one it closes to. Not exported.
const double nothingDialogFrom = 1.1, nothingDialogFromAtEnd = 1.05;

// How open the dialog's route is.
class _DialogScope extends InheritedWidget {
  const _DialogScope({required this.animation, required super.child});

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DialogScope>()?.animation;

  @override
  bool updateShouldNotify(_DialogScope old) => animation != old.animation;
}

/// Opens the [NothingDialog] that [builder] builds over a dimmed page, and
/// gives what it is closed with.
///
/// An [isAlert] dialog asks for an answer: a tap beside it does not close it
/// unless [barrierDismissible] says so.
///
/// ```dart
/// final sure = await showNothingDialog<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => NothingDialog(
///     title: const Text('Delete this workspace?'),
///     content: const Text('All its recorded hours go with it.'),
///     actions: [
///       NothingButton(
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       NothingButton.primary(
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
Future<T?> showNothingDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = NothingOverPage.themeOf(context);
  final dressed = nothingRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: nothingDialogMotion,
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
                    horizontal: 26,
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
