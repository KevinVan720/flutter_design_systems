import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// The page's main action: a round button in the accent over the page's
/// corner, or of glass, as the bar is, beside the one at a phone's foot.
///
/// It sinks under a finger. Toasts stay clear of it.
///
/// ```dart
/// HyperFloatingActionButton(
///   icon: const HyperIcon(HyperIcons.add),
///   semanticLabel: 'New task',
///   onPressed: addTask,
/// )
/// ```
///
/// {@category Actions}
class HyperFloatingActionButton extends StatelessWidget {
  /// A round button with [icon], or a longer one with a [label] too.
  const HyperFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(
         semanticLabel != null || label != null,
         'A button with an icon alone needs a semanticLabel.',
       );

  /// The icon.
  final Widget icon;

  /// Words beside it.
  final Widget? label;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// What a screen reader says for it.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [HyperThemeData.floatingActionButtonStyle]: the feel, the
  /// face, the words, the icon and its size, the corner, the padding and the
  /// cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).floatingActionButtonStyle];
    return RawToasterKeepClear(
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: HyperPart.cursor(layers, enabled: onPressed != null),
        builder: (context, states, _) {
          final part = HyperPart(context, layers, states);
          final c = part.colors;
          final docked =
              HyperDockScope.of(context) && part.look.backgroundColor == null;
          final ink = docked
              ? part.iconInk(c.ink)
              : part.isDisabled
              ? part.onAccent.withValues(alpha: 0.6)
              : part.look.foregroundColor ?? part.onAccent;
          return HyperPressable(
            child: part.surface(
              docked
                  ? HyperFace(
                      fill: hyperFootFill(part),
                      material: HyperMaterial.glass,
                      radius: 100,
                      lift: HyperLift.low,
                    )
                  : hyperAccentFace(part, radius: 100).copyWith(
                      lift: part.isDisabled ? HyperLift.none : HyperLift.low,
                      glow: part.look.backgroundColor ?? part.accent,
                    ),
              sink: 0.94,
              wash: docked ? null : const Color(0xFF000000),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 55, minHeight: 55),
                child: Padding(
                  padding: label == null
                      ? EdgeInsets.zero
                      : part.padding(
                          const EdgeInsetsDirectional.fromSTEB(18, 12, 23, 12),
                        ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: hyperWords(
                      label == null
                          ? icon
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                icon,
                                const SizedBox(width: 10),
                                Flexible(child: label!),
                              ],
                            ),
                      style: part
                          .text(part.theme.textTheme.label, ink)
                          .copyWith(color: ink),
                      icon: part.look.iconColor ?? ink,
                      iconSize: part.look.iconSize ?? 28,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
