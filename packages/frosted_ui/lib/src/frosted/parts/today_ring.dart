import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'styled.dart';

// How strong the ring is on the chosen day, over its ink disc: half the
// disc's words, as the quiet ink is to the primary one beside it.
const double _quietOnChosen = .5;

/// The thin ring round today in a calendar and in the pickers. On a selected day it is [inset] inside the background,
/// in the colour of its text. It changes smoothly, or at once under Reduce Motion.
class FrostedTodayRing extends StatelessWidget {
  /// A ring round [child], a day.
  const FrostedTodayRing({
    required this.chosen,
    required this.radius,
    required this.onChosen,
    required this.child,
    this.shape,
    this.color,
    super.key,
  });

  /// How far the ring is inside the background of a selected day.
  static const double inset = 3;

  /// Whether the day is selected, also as an end of a range.
  final bool chosen;

  /// The corner radius of the day.
  final double radius;

  /// The shape of the day from a style; null uses [radius].
  final OutlinedBorder? shape;

  /// The colour of the ring when the day isn't selected; null uses that of quieter text.
  final Color? color;

  /// The colour of the text of a selected day, which the ring has at half its opacity.
  final Color onChosen;

  /// The day.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final quiet = color ?? t.colorScheme.textSecondary;
    final quietOnChosen = onChosen.withValues(
      alpha: onChosen.a * _quietOnChosen,
    );
    final motion = FrostedMotion.of(context);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: chosen ? 1 : 0),
              duration: motion.fast,
              curve: motion.curve,
              builder: (context, k, _) {
                final by = inset * k;
                final side = BorderSide(
                  color: Color.lerp(quiet, quietOnChosen, k)!,
                  width: FrostedStrokes.hairline,
                );
                final cut = FrostedStyleLayers.around(shape, -by);
                return Padding(
                  padding: EdgeInsets.all(by),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape:
                          cut?.copyWith(side: side) ??
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              radius - by < 0 ? 0 : radius - by,
                            ),
                            side: side,
                          ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('chosen', value: chosen, ifTrue: 'chosen'))
      ..add(DoubleProperty('radius', radius))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('onChosen', onChosen));
    properties.add(DiagnosticsProperty<OutlinedBorder>('shape', shape));
  }
}
