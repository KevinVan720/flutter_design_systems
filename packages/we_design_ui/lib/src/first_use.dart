import 'package:flutter/widgets.dart';

import 'parts/common.dart';
import 'parts/opening.dart';
import 'surface/face.dart';

// Not exported.

/// What the web draws once ahead, unseen: a dialog on its way in over a dimmed
/// page. Without it the first menu, dialog or page would open late.
final List<WidgetBuilder> weDrawnAhead = [(_) => const _Dialog()];

class _Dialog extends StatelessWidget {
  const _Dialog();

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, const [], const {});
    return ColoredBox(
      color: part.colors.scrim,
      child: Center(
        child: WeOpening(
          animation: const AlwaysStoppedAnimation(0.5),
          face: WeFace(
            fill: part.colors.card,
            radius: part.corners.dialog,
            lift: 1,
          ),
          child: SizedBox(
            width: 320,
            height: 180,
            child: Text('A', style: part.type.headline),
          ),
        ),
      ),
    );
  }
}
