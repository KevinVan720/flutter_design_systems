import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'route_theme.dart';
import 'sheet.dart';

/// One choice of an [AuroraActionSheet].
///
/// {@category Overlays}
@immutable
class AuroraSheetAction {
  /// A choice that reads [label] and does [onPressed].
  const AuroraSheetAction(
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
/// Cancel on a piece of its own under it. [showAuroraActionSheet] shows one.
///
/// It is a phone's: beside a button on a wide window, take an [AuroraMenu].
///
/// {@category Overlays}
class AuroraActionSheet extends StatelessWidget {
  /// A sheet of [actions].
  const AuroraActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The choices.
  final List<AuroraSheetAction> actions;

  /// Closes it without a choice.
  final VoidCallback onCancel;

  /// What the choices are about.
  final Widget? title;

  /// More about it.
  final Widget? message;

  /// The words on Cancel; the reader's language's when null.
  final Widget? cancelLabel;

  /// Its look over [AuroraThemeData.sheetStyle]: the light under a press, the
  /// faces, the words and the corner.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).sheetStyle];
    final part = AuroraPart(context, layers, const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final face = AuroraFace(
      fill: c.float,
      hairline: 0.09,
      radius: 20,
      reach: 0,
      lift: 22,
    );
    Widget piece(List<Widget> rows) => part.surface(
      face,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    );
    return SafeArea(
      top: false,
      minimum: AuroraSheetPlace.isOnBar(context)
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
                            child: auroraWords(
                              words,
                              style: type.bodyStrong,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (message case final words?)
                          auroraWords(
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
            const SizedBox(height: _gap),
            // Its shadow falls beside the choices, not on them.
            ClipPath(
              clipper: _Under(part.face(face).radius),
              child: piece([
                _Row(
                  label:
                      cancelLabel ??
                      Text(
                        RawWidgetsLocalizations.of(context).cancelButtonLabel,
                      ),
                  strong: true,
                  onPressed: onCancel,
                  layers: layers,
                ),
              ]),
            ),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// Between the choices and Cancel.
const double _gap = 8;

// All but the piece over this one, which is as wide and has corners of [radius].
class _Under extends CustomClipper<Path> {
  const _Under(this.radius);

  final double radius;

  @override
  Path getClip(Size size) {
    final foot = Rect.fromLTRB(0, -_gap - 4000, size.width, -_gap);
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(4000))
      ..addRRect(RRect.fromRectAndRadius(foot, Radius.circular(radius)));
  }

  @override
  bool shouldReclip(_Under old) => old.radius != radius;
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
  final List<AuroraStyle?> layers;
  final bool strong;
  final bool isDestructiveAction;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    builder: (context, states, _) {
      final part = AuroraPart(context, [
        for (final layer in layers) auroraItemStyle(layer),
      ], states);
      final type = part.theme.textTheme;
      final ink = part.ink(isDestructiveAction ? part.danger : part.colors.ink);
      return AuroraPressable(
        child: part.surface(
          AuroraFace(
            fill: part.isPlain && part.isPressed
                ? part.colors.chosen
                : part.raisedOver,
            hairline: 0.05,
            radius: 15,
            opacity: part.isOver || part.isFocused ? 1 : 0,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: auroraWords(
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

/// Shows an [AuroraActionSheet] of [actions] at the window's foot, and in the
/// middle of one [dialogFrom] wide. The one chosen is done once the sheet has
/// closed.
///
/// ```dart
/// showAuroraActionSheet(
///   context: context,
///   title: const Text('Proof the studio map'),
///   actions: [
///     AuroraSheetAction('Duplicate', onPressed: duplicate),
///     AuroraSheetAction(
///       'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showAuroraActionSheet({
  required BuildContext context,
  required List<AuroraSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
  AuroraStyle? style,
}) async {
  final theme = AuroraTheme.of(context);
  final dressed = auroraRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<AuroraSheetAction>(
        RawBottomSheetRoute<AuroraSheetAction>(
          // Clear of a phone's status bar.
          useSafeArea: true,
          dialogFrom: dialogFrom,
          barrierColor: theme.colors.scrim,
          semanticLabel: semanticLabel,
          builder: (context, details) => dressed(
            AuroraSheetPlace(
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1,
                child: AuroraActionSheet(
                  title: title,
                  message: message,
                  cancelLabel: cancelLabel,
                  onCancel: details.close,
                  style: style,
                  actions: [
                    for (final action in actions)
                      AuroraSheetAction(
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
