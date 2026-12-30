import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../parts/well.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';

/// The check box as rows and cards draw it. It can't be pressed; for a control,
/// use [Fluent2Checkbox].
class Fluent2CheckIndicator extends StatelessWidget {
  /// A check box that is [checked].
  const Fluent2CheckIndicator({
    required this.checked,
    this.press = Fluent2Press.rest,
    this.style,
    super.key,
  });

  /// Whether it is checked; null for some of several.
  final bool? checked;

  /// The state it is drawn in.
  final Fluent2Press press;

  /// The width and height.
  static const double side = 16;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.checkbox].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final c = context.fluent2Theme.colors;
    final disabled = press == Fluent2Press.disabled;
    final on = checked;
    final Color fill;
    final Color stroke;
    final Color mark;
    if (disabled) {
      fill = c.transparentBackground;
      stroke = fluent2Step(context.fluent2Theme, c.neutralStrokeDisabled);
      mark = c.neutralForegroundDisabled;
    } else if (on == true) {
      fill = press.pick(
        c.compoundBrandBackground,
        c.compoundBrandBackgroundHover,
        c.compoundBrandBackgroundPressed,
      );
      stroke = fill;
      mark = c.neutralForegroundInverted;
    } else if (on == null) {
      fill = c.transparentBackground;
      stroke = press.pick(
        c.compoundBrandStroke,
        c.compoundBrandStrokeHover,
        c.compoundBrandStrokePressed,
      );
      mark = press.pick(
        c.compoundBrandForeground1,
        c.compoundBrandForeground1Hover,
        c.compoundBrandForeground1Pressed,
      );
    } else {
      fill = c.transparentBackground;
      stroke = press.pick(
        c.neutralStrokeAccessible,
        c.neutralStrokeAccessibleHover,
        c.neutralStrokeAccessiblePressed,
      );
      mark = c.transparentBackground;
    }
    return fluent2EasedColors([fill, stroke, mark], (context, inks) {
      final [fill, stroke, mark] = inks;
      return SizedBox.square(
        dimension: side,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(
              context.fluent2Theme.radiusSmall,
            ),
            border: Border.all(color: stroke),
          ),
          child: Center(
            child: on == null
                ? SizedBox.square(
                    dimension: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: mark,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  )
                : on
                ? Icon(Fluent2Icons.checkmark12, size: 12, color: mark)
                : null,
          ),
        ),
      );
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(
        EnumProperty<Fluent2Press>(
          'press',
          press,
          defaultValue: Fluent2Press.rest,
        ),
      );
  }
}
