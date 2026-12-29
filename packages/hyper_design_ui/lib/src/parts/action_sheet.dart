import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'route_theme.dart';

/// One choice of a [HyperActionSheet].
///
/// {@category Overlays}
@immutable
class HyperSheetAction {
  /// A choice that reads [label] and does [onPressed].
  const HyperSheetAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its words.
  final String label;

  /// What it does, once the sheet has closed; null turns it off.
  final VoidCallback? onPressed;

  /// An icon before its words.
  final Widget? icon;

  /// Whether it destroys something: its words are red.
  final bool isDestructiveAction;
}

/// A short list of things to do with one thing, at the window's foot: a grey
/// button for each, and Cancel under them. [showHyperActionSheet] shows one.
///
/// It is a phone's: beside a button on a wide window, take a [HyperMenu].
///
/// {@category Overlays}
class HyperActionSheet extends StatelessWidget {
  /// A sheet of [actions].
  const HyperActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The choices.
  final List<HyperSheetAction> actions;

  /// Closes it without a choice.
  final VoidCallback onCancel;

  /// What the choices are about.
  final Widget? title;

  /// More about it.
  final Widget? message;

  /// The words on Cancel; the reader's language's when null.
  final Widget? cancelLabel;

  /// Its look over [HyperThemeData.sheetStyle]: the feel, the
  /// face, the title's words, the corner and the padding.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).sheetStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final least = WidgetStatePropertyAll(
      Size(double.infinity, part.height(50)),
    );
    final feel = part.feel.asStyle();
    return SafeArea(
      top: false,
      // Round a dialog the route leaves the room.
      minimum: RawBottomSheetRoute.isDialogOf(context)
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(12, 0, 12, 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: HyperGround(
          kind: HyperGroundKind.glass,
          child: part.surface(
            HyperFace(
              fill: c.float,
              material: HyperMaterial.glass,
              radius: 36,
              smooth: HyperFace.softer,
              lift: HyperLift.modal,
            ),
            child: Padding(
              padding: part.padding(const EdgeInsets.all(24)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title case final words?)
                    Semantics(
                      header: true,
                      child: hyperWords(
                        words,
                        style: part.text(type.title, part.ink(c.ink)),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (message case final words?) ...[
                    if (title != null) const SizedBox(height: 6),
                    hyperWords(
                      words,
                      style: type.secondary,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (title != null || message != null)
                    const SizedBox(height: 20),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          for (final action in actions)
                            HyperButton(
                              onPressed: action.onPressed,
                              isDestructiveAction: action.isDestructiveAction,
                              icon: action.icon,
                              style: feel.copyWith(minimumSize: least),
                              child: Text(action.label),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  HyperButton.text(
                    onPressed: onCancel,
                    style: feel.copyWith(minimumSize: least),
                    child:
                        cancelLabel ??
                        Text(
                          RawWidgetsLocalizations.of(context).cancelButtonLabel,
                        ),
                  ),
                ],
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows a [HyperActionSheet] of [actions] at the window's foot, and in the
/// middle of one [dialogFrom] wide, as a dialog (null: at the foot there too).
/// The one chosen is done once the sheet has closed.
///
/// ```dart
/// showHyperActionSheet(
///   context: context,
///   title: const Text('Proof the studio map'),
///   actions: [
///     HyperSheetAction('Duplicate', onPressed: duplicate),
///     HyperSheetAction(
///       'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showHyperActionSheet({
  required BuildContext context,
  required List<HyperSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
  HyperStyle? style,
}) async {
  final theme = HyperTheme.of(context);
  final dressed = hyperRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<HyperSheetAction>(
        RawBottomSheetRoute<HyperSheetAction>(
          coversNavigationBar: true,
          useSafeArea: true,
          dialogFrom: dialogFrom,
          barrierColor: theme.colors.scrim,
          semanticLabel: semanticLabel,
          motion: HyperMotion.sheet,
          closeMotion: HyperMotion.sheetOut,
          builder: (context, details) => dressed(
            Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: HyperActionSheet(
                title: title,
                message: message,
                cancelLabel: cancelLabel,
                onCancel: details.close,
                style: style,
                actions: [
                  for (final action in actions)
                    HyperSheetAction(
                      action.label,
                      icon: action.icon,
                      isDestructiveAction: action.isDestructiveAction,
                      onPressed: action.onPressed == null
                          ? null
                          : () => Navigator.of(context).pop(action),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed?.call();
}
