import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../theme.dart';

/// The handle at the top of a sheet on a phone. For Frosted's own components.
class FrostedGrabber extends StatelessWidget {
  /// A handle.
  const FrostedGrabber({super.key});

  // The open hand over its band under a pointer: the sheet drags down by it.
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.grab,
    child: Padding(
      padding: const EdgeInsets.only(bottom: FrostedChromeMetrics.grabberGap),
      child: Center(
        child: ExcludeSemantics(
          child: Container(
            width: FrostedChromeMetrics.grabberWidth,
            height: FrostedChromeMetrics.grabberHeight,
            decoration: BoxDecoration(
              color: context.frostedTheme.glass.grabber,
              borderRadius: BorderRadius.circular(FrostedCorners.r2),
            ),
          ),
        ),
      ),
    ),
  );
}
