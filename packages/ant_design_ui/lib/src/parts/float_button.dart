import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A round button that floats over a page's corner, for what is done most; on a
/// phone it is blue and larger.
///
/// ```dart
/// AntFloatButton(
///   icon: const AntIcon(AntIcons.plusOutlined),
///   semanticLabel: 'New task',
///   onPressed: create,
/// )
/// ```
///
/// {@category Actions}
class AntFloatButton extends StatelessWidget {
  /// A button that shows [icon].
  const AntFloatButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.primary = false,
    this.square = false,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : assert(
         label != null || semanticLabel != null,
         'an icon alone needs a semanticLabel',
       );

  /// Its icon.
  final Widget icon;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Small words under the icon.
  final String? label;

  /// Whether it is blue; on a phone it always is.
  final bool primary;

  /// Whether it is a rounded square.
  final bool square;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [AntThemeData.floatButtonStyle]: the face, the icon, the
  /// words, the corner and the least size.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).floatButtonStyle];
    final words = label;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      statesController: statesController,
      semanticLabel: semanticLabel ?? label,
      excludeSemantics: true,
      mouseCursor: AntPart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = AntPart(context, layers, states);
        final c = part.colors;
        final phone = part.isMobile;
        final blue = primary || phone;
        final off = part.isDisabled;
        final side = phone ? 48.0 : part.metrics.controlHeightLarge;
        final Color fill, ink;
        if (off && !phone) {
          fill = Color.alphaBlend(c.fillTertiary, c.container);
          ink = c.textQuaternary;
        } else if (blue) {
          fill = phone ? c.primary.base : part.toneOf(c.primary);
          ink = c.onSolid;
        } else {
          fill = c.elevated;
          ink = part.pick(c.text, c.primary.hover, c.primary.active);
        }
        return AntPressable(
          child: antPale(
            part,
            part.surface(
              AntFace(
                fill: fill,
                line: blue && !off
                    ? null
                    : off
                    ? c.border
                    : part.pick(c.border, c.primary.hover, c.primary.active),
                radius: square ? part.corners.base : part.roundEnd,
                shadows: AntElevation.floating.shadows(isDark: c.isDark),
                veil: phone && part.isPressed && !off ? antVeil : null,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: part.look.minimumSize?.width ?? side,
                  maxWidth: words == null ? double.infinity : side * 1.6,
                  minHeight: part.look.minimumSize?.height ?? side,
                ),
                child: Padding(
                  padding: part.padding(const EdgeInsets.all(4)),
                  child: AntWords(
                    style: part.text(
                      part.type.small.copyWith(height: 1.1),
                      part.ink(ink),
                    ),
                    icon: part.iconInk(ink),
                    iconSize:
                        part.look.iconSize ??
                        (words != null
                            ? 14
                            : phone
                            ? 24
                            : 18),
                    textAlign: TextAlign.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 2,
                      children: [icon, if (words != null) Text(words)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('primary', value: primary, ifTrue: 'primary'))
      ..add(FlagProperty('square', value: square, ifTrue: 'square'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
