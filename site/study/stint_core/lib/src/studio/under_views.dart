import 'package:flutter/widgets.dart';

import 'studio.dart';

/// The [views] of a page, which keep their place over the one that is open: it
/// scrolls or turns under them.
///
/// It runs over the page's margins, so that a card isn't cut at its side, and
/// keeps them itself.
class UnderViews extends StatelessWidget {
  const UnderViews({super.key, required this.views, required this.child});

  final Widget views, child;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, margins = kit.margins(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        views,
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -margins.left,
                right: -margins.right,
                top: 0,
                bottom: 0,
                child: kit.under(context, child),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
