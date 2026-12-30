import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The page's main action on a round button over the page's corner.
///
/// Notes at the foot of the page stay clear of it.
///
/// ```dart
/// WeFloatingActionButton(
///   icon: const WeIcon(WeIcons.add),
///   semanticLabel: 'New task',
///   onPressed: addTask,
/// )
/// ```
///
/// {@category Actions}
class WeFloatingActionButton extends StatelessWidget {
  /// A round button with [icon], or a longer one with a [label] too.
  const WeFloatingActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.semanticLabel,
    this.accent = false,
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

  /// Whether it is green: the one thing that matters.
  final bool accent;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [WeThemeData.floatingActionButtonStyle]: the
  /// ground, the words, the icon and its size, the corner, the padding and the
  /// cursor.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).floatingActionButtonStyle];
    return RawToasterKeepClear(
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: WePart.cursor(layers, enabled: onPressed != null),
        builder: (context, states, _) {
          final part = WePart(context, layers, states);
          final c = part.colors;
          const size = 56.0;
          final ink = part.ink(accent ? c.onAccent : c.ink);
          return WePressable(
            child: part.surface(
              WeFace(
                fill: accent ? c.accent : c.raised,
                veil: accent ? part.mask : part.veil,
                radius: double.infinity,
                lift: 1,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: size,
                  minHeight: size,
                ),
                child: Padding(
                  padding: label == null
                      ? EdgeInsets.zero
                      : part.padding(
                          const EdgeInsetsDirectional.fromSTEB(20, 12, 24, 12),
                        ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: weWords(
                      label == null
                          ? icon
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                icon,
                                const SizedBox(width: 8),
                                Flexible(child: label!),
                              ],
                            ),
                      style: part.text(part.type.label, ink),
                      icon: part.iconInk(ink),
                      iconSize: part.look.iconSize ?? 24,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
