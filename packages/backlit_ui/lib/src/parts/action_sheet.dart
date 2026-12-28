import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'float.dart';
import 'select.dart';
import 'sheet.dart';

/// One choice of a [BacklitActionSheet].
///
/// {@category Overlays}
@immutable
class BacklitSheetAction {
  /// A choice that reads [label] and does [onPressed].
  const BacklitSheetAction(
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

/// A short list of things to do with one thing, at the window's foot, with
/// Cancel on a panel of its own under it. [showBacklitActionSheet] shows one.
///
/// It is a phone's: beside a button on a wide window, take a [BacklitMenu].
///
/// {@category Overlays}
class BacklitActionSheet extends StatelessWidget {
  /// A sheet of [actions].
  const BacklitActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The choices.
  final List<BacklitSheetAction> actions;

  /// Closes it without a choice.
  final VoidCallback onCancel;

  /// What the choices are about.
  final Widget? title;

  /// More about it.
  final Widget? message;

  /// The words on Cancel; the reader's language's when null.
  final Widget? cancelLabel;

  /// Its look over [BacklitThemeData.sheetStyle]: the light, the panels,
  /// the words and the corner.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).sheetStyle];
    final part = BacklitPart(context, layers, const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    // Cancel has no lamp: its light would fall on the choices over it.
    Widget piece(List<Widget> rows, {bool lit = true}) => BacklitFloat(
      part: part,
      animation: null,
      dimmed: c.scrim,
      face: BacklitFace(
        fill: c.panel,
        radius: 26,
        touch: 0,
        lamp: part.isPlain || !lit ? null : backlitPanelLamp(part, gap: 22),
        edge: part.isPlain ? backlitPlainEdge(part) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    );
    return SafeArea(
      top: false,
      minimum: BacklitSheetPlace.isOnBar(context)
          ? const EdgeInsets.symmetric(horizontal: 14)
          // Round a dialog the route leaves the room.
          : EdgeInsets.all(RawBottomSheetRoute.isDialogOf(context) ? 0 : 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: piece([
                if (title != null || message != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: Column(
                      children: [
                        if (title case final words?)
                          Semantics(
                            header: true,
                            child: backlitWords(
                              words,
                              style: type.bodyStrong,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (message case final words?)
                          backlitWords(
                            words,
                            style: type.secondary,
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final action in actions)
                          _Row(
                            label: Text(action.label),
                            icon: action.icon,
                            isDestructiveAction: action.isDestructiveAction,
                            onPressed: action.onPressed,
                            layers: layers,
                          ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            piece([
              _Row(
                label:
                    cancelLabel ??
                    Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
                strong: true,
                onPressed: onCancel,
                layers: layers,
              ),
            ], lit: false),
          ],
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

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.onPressed,
    required this.layers,
    this.icon,
    this.strong = false,
    this.isDestructiveAction = false,
  });

  final Widget label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final List<BacklitStyle?> layers;
  final bool strong;
  final bool isDestructiveAction;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    builder: (context, states, _) {
      final part = BacklitPart(context, [
        for (final layer in layers) backlitItemStyle(layer),
      ], states);
      final type = part.theme.textTheme;
      final ink = part.ink(isDestructiveAction ? part.danger : part.colors.ink);
      return BacklitPressable(
        child: part.surface(
          BacklitFace(
            fill: part.raised,
            radius: 19,
            gap: 6,
            touch: 0.7,
            opacity: part.isOver || part.isFocused ? 1 : 0,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: backlitWords(
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon case final glyph?) ...[
                      glyph,
                      const SizedBox(width: 9),
                    ],
                    Flexible(child: label),
                  ],
                ),
                style: part.text(
                  (strong ? type.bodyStrong : type.body).copyWith(fontSize: 16),
                  ink,
                ),
                iconSize: 19,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Shows a [BacklitActionSheet] of [actions] at the window's foot, and in the
/// middle of one [dialogFrom] wide. The one chosen is done once the sheet has
/// closed.
///
/// ```dart
/// showBacklitActionSheet(
///   context: context,
///   title: const Text('Proof the studio map'),
///   actions: [
///     BacklitSheetAction('Duplicate', onPressed: duplicate),
///     BacklitSheetAction(
///       'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showBacklitActionSheet({
  required BuildContext context,
  required List<BacklitSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
  BacklitStyle? style,
}) async {
  final theme = BacklitTheme.of(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<BacklitSheetAction>(
        RawBottomSheetRoute<BacklitSheetAction>(
          // Clear of a phone's status bar.
          useSafeArea: true,
          dialogFrom: dialogFrom,
          barrierColor: theme.colors.scrim,
          semanticLabel: semanticLabel,
          builder: (context, details) => BacklitTheme(
            data: theme,
            child: BacklitSheetPlace(
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1,
                child: BacklitActionSheet(
                  title: title,
                  message: message,
                  cancelLabel: cancelLabel,
                  onCancel: details.close,
                  style: style,
                  actions: [
                    for (final action in actions)
                      BacklitSheetAction(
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
        ),
      );
  chosen?.onPressed?.call();
}
