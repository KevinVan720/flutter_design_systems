import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../theme.dart';
import 'corners.dart';

/// The handle at the top of a sheet.
class LedgerGrabber extends StatelessWidget {
  /// A handle.
  const LedgerGrabber({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: LedgerChromeMetrics.gripTop),
    child: Center(
      child: ExcludeSemantics(
        child: Container(
          width: LedgerChromeMetrics.gripWidth,
          height: LedgerChromeMetrics.gripHeight,
          decoration: BoxDecoration(
            color: context.ledgerTheme.textFaint,
            borderRadius: ledgerStep(context.ledgerTheme, RawCorner.full),
          ),
        ),
      ),
    ),
  );
}
