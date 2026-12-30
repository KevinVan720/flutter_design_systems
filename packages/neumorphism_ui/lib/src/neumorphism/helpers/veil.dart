// The veil a called-up dialog, sheet or palette lays over the page: the bare wall, so the page behind fades toward the
// wall it is cast from. A grey (black at 40%) would dirty the wall in light mode and turn a sheet's light cast into a
// glow on every side; in dark mode it would barely show on the dark ground.
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The colour over the page behind a dialog or a sheet.
Color neumorphicVeil(NeumorphicColors c) => c.background.withValues(alpha: .72);

/// The colour over the page behind a dialog or a sheet, faded in with [animation].
class NeumorphicVeil extends StatelessWidget {
  /// A cover that fades in with [animation].
  const NeumorphicVeil({super.key, required this.animation});

  /// How much of it shows, from 0 to 1.
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: Curves.ease)),
    child: ColoredBox(
      color: neumorphicVeil(NeumorphicTheme.of(context).colors),
      child: const SizedBox.expand(),
    ),
  );
}
