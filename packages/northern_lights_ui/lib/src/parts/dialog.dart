import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'select.dart';

/// A question or a small form over the page: a grey panel with no light of its
/// own, so that its main action is the one thing lit.
///
/// Open it with [showAuroraDialog].
///
/// {@category Overlays}
class AuroraDialog extends StatelessWidget {
  /// A dialog named [title].
  const AuroraDialog({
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

  /// Its look over [AuroraThemeData.dialogStyle]: the light, the panel, the
  /// title's words, the corner, the padding and the largest size.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).dialogStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final widest = part.look.maximumSize?.width;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widest ?? 410),
      child: AuroraOpening(
        part: part,
        animation: _DialogScope.maybeOf(context),
        face: AuroraFace(
          fill: c.float,
          hairline: 0.09,
          radius: 22,
          reach: 0,
          lift: 34,
        ),
        child: Padding(
          padding: part.padding(const EdgeInsets.all(22)),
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
                        const SizedBox(height: 5),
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
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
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

/// Opens the [AuroraDialog] that [builder] builds over a dimmed page, and
/// gives what it is closed with.
///
/// An [isAlert] dialog asks for an answer: a tap beside it does not close it
/// unless [barrierDismissible] says so.
///
/// ```dart
/// final sure = await showAuroraDialog<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => AuroraDialog(
///     title: const Text('Delete this workspace?'),
///     content: const Text('All its recorded hours go with it.'),
///     actions: [
///       AuroraButton(
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       AuroraButton.primary(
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
Future<T?> showAuroraDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = AuroraTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: auroraOpeningMotion,
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => AuroraTheme(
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
