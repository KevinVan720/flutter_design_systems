import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'route_theme.dart';

/// One choice of an [AntActionSheet].
///
/// {@category Overlays}
@immutable
class AntAction {
  /// A choice that reads [label] and does [onPressed].
  const AntAction(
    this.label, {
    required this.onPressed,
    this.description,
    this.danger = false,
    this.chosen = false,
  });

  /// Its words.
  final String label;

  /// What it does, once the sheet has closed; null turns it off.
  final VoidCallback? onPressed;

  /// A line under its words.
  final String? description;

  /// Whether it destroys something: its words are red.
  final bool danger;

  /// Whether it is what holds now: its words are strong.
  final bool chosen;
}

/// A short list of things to do with one thing, at a phone's foot, with Cancel
/// apart under it. [showAntActionSheet] shows one.
///
/// Beside a button on a wide window take an [AntDropdown], which brings this up
/// on a phone by itself.
///
/// {@category Overlays}
class AntActionSheet extends StatelessWidget {
  /// A sheet of [actions].
  const AntActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.extra,
    this.cancelLabel,
    this.style,
  });

  /// The choices.
  final List<AntAction> actions;

  /// Closes it without a choice.
  final VoidCallback onCancel;

  /// What the choices are about, over them.
  final Widget? extra;

  /// The words on Cancel; the reader's language's when null.
  final Widget? cancelLabel;

  /// Its look over [AntThemeData.actionSheetStyle]: the sheet, the words and the
  /// corner.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).actionSheetStyle];
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    final corner = Radius.circular(part.corners.lg);
    final face = AntFace(
      fill: c.container,
      // All round in the middle of a window.
      corners: BorderRadius.vertical(
        top: corner,
        bottom: RawBottomSheetRoute.isDialogOf(context) ? corner : Radius.zero,
      ),
    );
    final about = extra;
    return part.surface(
      face,
      child: ClipRRect(
        borderRadius: part.cornersOf(face),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (about != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 18,
                ),
                child: Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: part.type.base.copyWith(
                      color: c.textTertiary,
                      height: antOwnLine,
                    ),
                    textAlign: TextAlign.center,
                    child: about,
                  ),
                ),
              ),
              AntHairline(color: c.border),
            ],
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, action) in actions.indexed) ...[
                      if (i > 0) AntHairline(color: c.border),
                      _Row(
                        label: Text(action.label),
                        description: action.description,
                        danger: action.danger,
                        strong: action.chosen,
                        onPressed: action.onPressed,
                        layers: layers,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            AntHairline(color: c.border),
            ColoredBox(color: c.fillTertiary, child: const SizedBox(height: 8)),
            _Row(
              label:
                  cancelLabel ??
                  Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
              onPressed: onCancel,
              layers: layers,
            ),
            const SafeArea(top: false, child: SizedBox.shrink()),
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
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    this.description,
    this.danger = false,
    this.strong = false,
    required this.onPressed,
    required this.layers,
  });

  final Widget label;
  final String? description;
  final bool danger, strong;
  final VoidCallback? onPressed;
  final List<AntStyle?> layers;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    selected: strong,
    semanticSelected: strong ? true : null,
    mouseCursor: AntPart.cursor(layers, enabled: onPressed != null),
    builder: (context, states, _) {
      final part = AntPart(context, [antInnerStyle(layers)], states);
      final c = part.colors;
      final more = description;
      return AntSurface(
        face: AntFace(
          fill: part.isPressed ? c.border : c.container,
          radius: 0,
          focus: part.isFocused && !part.isDisabled,
          focusGap: -3,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Opacity(
            opacity: part.isDisabled ? antOffShare : 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DefaultTextStyle(
                  style: part.text(
                    part.type.heading4.copyWith(
                      fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
                      height: antOwnLine,
                    ),
                    part.ink(danger ? c.error.base : c.text),
                  ),
                  textAlign: TextAlign.center,
                  child: label,
                ),
                if (more != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      more,
                      textAlign: TextAlign.center,
                      style: part.type.base.copyWith(
                        fontSize: part.type.base.fontSize! * 14 / 15,
                        color: c.textTertiary,
                        height: antOwnLine,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Shows an [AntActionSheet] of [actions] at a phone's foot, and in the middle of
/// a window [dialogFrom] wide (null: at the foot there too). The one chosen is
/// done once the sheet has closed.
///
/// ```dart
/// showAntActionSheet(
///   context: context,
///   extra: const Text('Proof the studio map'),
///   actions: [
///     AntAction('Duplicate', onPressed: duplicate),
///     AntAction('Delete', danger: true, onPressed: delete),
///   ],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showAntActionSheet({
  required BuildContext context,
  required List<AntAction> actions,
  Widget? extra,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
  AntStyle? style,
}) async {
  final theme = AntTheme.of(context);
  final dressed = antRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<AntAction>(
        RawBottomSheetRoute<AntAction>(
          motion: antPopupMotion,
          barrierBuilder: antPhoneMask(
            theme.colors.mask,
            motion: antPopupMotion,
          ),
          barrierColor: theme.colors.mask,
          semanticLabel: semanticLabel,
          coversNavigationBar: true,
          useSafeArea: true,
          dialogFrom: dialogFrom,
          builder: (context, details) => dressed(
            Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: AntActionSheet(
                  extra: extra,
                  cancelLabel: cancelLabel,
                  onCancel: details.close,
                  style: style,
                  actions: [
                    for (final action in actions)
                      AntAction(
                        action.label,
                        description: action.description,
                        danger: action.danger,
                        chosen: action.chosen,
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
