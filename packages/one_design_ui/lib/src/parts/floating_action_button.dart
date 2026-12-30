import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A round button for the main action of a page, beside the navigation bar of a
/// phone or in the corner of the page. It is as white as the bar; give it the
/// accent colour in its style. Toasts don't cover it.
///
/// ```dart
/// OneFloatingActionButton(
///   icon: const OneIcon(OneIcons.add),
///   semanticLabel: 'New task',
///   onPressed: addTask,
/// )
/// ```
///
/// {@category Actions}
class OneFloatingActionButton extends StatelessWidget {
  /// A round button with [icon], and with a [label] a longer one.
  const OneFloatingActionButton({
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

  /// The label beside the icon.
  final Widget? label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [OneThemeData.floatingActionButtonStyle]: the background,
  /// the text, the icon and its size, the corners, the space inside and the
  /// mouse cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).floatingActionButtonStyle];
    return RawToasterKeepClear(
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: OnePart.cursor(layers, enabled: onPressed != null),
        builder: (context, states, _) {
          final part = OnePart(context, layers, states);
          final c = part.colors;
          final ink = part.ink(c.ink);
          return OnePressable(
            child: part.surface(
              OneFace(
                fill: c.bar,
                radius: 100,
                through: OneFace.barThrough,
                lift: part.isDisabled ? OneLift.none : OneLift.low,
              ),
              sinks: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
                child: Padding(
                  padding: label == null
                      ? EdgeInsets.zero
                      : part.padding(
                          const EdgeInsetsDirectional.fromSTEB(18, 12, 23, 12),
                        ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: oneWords(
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
