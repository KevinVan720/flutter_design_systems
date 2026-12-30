import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A round button over the corner of a page, for its main action.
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
  /// A round button with [icon]. With a [label] it is longer.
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

  /// A text beside the icon.
  final Widget? label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader; the [label] when null.
  final String? semanticLabel;

  /// Whether it is green, for the most important action.
  final bool accent;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.floatingActionButtonStyle]. `padding` is only
  /// for one with a [label].
  ///
  /// Doesn't use `minimumSize`.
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
