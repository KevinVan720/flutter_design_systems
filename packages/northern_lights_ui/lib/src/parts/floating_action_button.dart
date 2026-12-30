import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// The page's main action, standing over the page's corner and lit from below.
///
/// It is the page's one lit button. Toasts stay clear of it.
///
/// ```dart
/// AuroraFloatingActionButton(
///   icon: const AuroraIcon(AuroraIcons.add),
///   semanticLabel: 'New task',
///   onPressed: addTask,
/// )
/// ```
///
/// {@category Actions}
class AuroraFloatingActionButton extends StatelessWidget {
  /// A round button with [icon], or a longer one with a [label] too.
  const AuroraFloatingActionButton({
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

  /// Its look over [AuroraThemeData.floatingActionButtonStyle]: the light, the
  /// face, the words, the icon and its size, the corner, the padding and the
  /// cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).floatingActionButtonStyle];
    return RawToasterKeepClear(
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: AuroraPart.cursor(layers, enabled: onPressed != null),
        builder: (context, states, _) {
          final part = AuroraPart(context, layers, states);
          final c = part.colors;
          final ink = part.ink(
            part.isPlain && !part.isDisabled ? c.onInk : c.ink,
          );
          return AuroraPressable(
            child: part.surface(
              auroraPrimaryFace(
                part,
                auroraPrimaryFlare.copyWith(width: 0.9, height: 28),
              ).copyWith(radius: 28, lift: part.isDisabled ? 0 : 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
                child: Padding(
                  padding: label == null
                      ? EdgeInsets.zero
                      : part.padding(
                          const EdgeInsetsDirectional.fromSTEB(19, 12, 23, 12),
                        ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: auroraWords(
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
                      style: part.text(part.theme.textTheme.label, ink),
                      icon: part.iconInk(ink),
                      iconSize: part.look.iconSize ?? 22,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
