import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'float.dart';
import 'select.dart';

/// A question or a small form over the page: a panel with a wide, soft light
/// behind it on the dimmed page.
///
/// Open it with [showBacklitDialog].
///
/// {@category Overlays}
class BacklitDialog extends StatelessWidget {
  /// A dialog named [title].
  const BacklitDialog({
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

  /// Its look over [BacklitThemeData.dialogStyle]: the light, the panel, the
  /// title's words, the corner, the padding and the largest size.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).dialogStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final widest = part.look.maximumSize?.width;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widest ?? 430),
      child: BacklitFloat(
        part: part,
        animation: _DialogScope.maybeOf(context),
        dimmed: c.scrim,
        face: BacklitFace(
          fill: c.panel,
          radius: 30,
          touch: 0,
          lamp: part.isPlain ? null : const BacklitLamp(power: 0.26, gap: 28),
          edge: part.isPlain ? backlitPlainEdge(part) : null,
        ),
        child: Padding(
          padding: part.padding(const EdgeInsets.all(28)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The words scroll where there is no room for them; the
              // buttons stay.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: DefaultTextStyle(
                          style: part.text(type.title, part.ink(c.ink)),
                          child: title,
                        ),
                      ),
                      if (content case final words?) ...[
                        const SizedBox(height: 8),
                        DefaultTextStyle(
                          style: type.body.copyWith(color: c.inkMuted),
                          child: words,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 26),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 14,
                  runSpacing: 14,
                  children: actions,
                ),
              ],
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
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// How open the dialog's route is.
class _DialogScope extends InheritedWidget {
  const _DialogScope({required this.animation, required super.child});

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DialogScope>()?.animation;

  @override
  bool updateShouldNotify(_DialogScope old) => animation != old.animation;
}

/// Opens the [BacklitDialog] that [builder] builds over a dimmed page, and
/// gives what it is closed with.
///
/// An [isAlert] dialog asks for an answer: a tap beside it does not close it
/// unless [barrierDismissible] says so.
///
/// ```dart
/// final sure = await showBacklitDialog<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => BacklitDialog(
///     title: const Text('Delete this workspace?'),
///     content: const Text('All its recorded hours go with it.'),
///     actions: [
///       BacklitButton(
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       BacklitButton.primary(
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
Future<T?> showBacklitDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = BacklitTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: backlitOpeningMotion,
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => BacklitTheme(
        data: theme,
        child: _DialogScope(
          animation: details.animation,
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
