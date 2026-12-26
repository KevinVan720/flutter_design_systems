import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart' show OneSeeThrough;
import 'common.dart';

/// The page's main action: a round button over the page, beside the bar at a
/// phone's foot or in the page's corner.
///
/// It is as white (in the dark look, as grey) as the bar; a style's
/// `backgroundColor` gives it the accent. Toasts stay clear of it.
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
  /// A round button with [icon], or a longer one with a [label] too.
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

  /// Words beside it.
  final Widget? label;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// What a screen reader says for it.
  final String? semanticLabel;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [OneThemeData.floatingActionButtonStyle]: the levers, the
  /// face, the words, the icon and its size, the corner, the padding and the
  /// cursor.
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
            child: OneSeeThrough(
              part: part,
              radius: 100,
              shows: !part.isDisabled,
              child: part.surface(
                OneFace(
                  fill: c.bar.withValues(alpha: part.feel.barOpacity),
                  radius: 100,
                  lift: part.isDisabled ? OneLift.none : OneLift.low,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 56,
                    minHeight: 56,
                  ),
                  child: Padding(
                    padding: label == null
                        ? EdgeInsets.zero
                        : part.padding(
                            const EdgeInsetsDirectional.fromSTEB(
                              18,
                              12,
                              23,
                              12,
                            ),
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
