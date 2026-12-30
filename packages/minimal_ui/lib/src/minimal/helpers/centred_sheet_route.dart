import 'package:ui_core/ui_core.dart';

/// The route of a sheet that opens in the middle of a wide window.
class MinimalCentredSheetRoute<T> extends RawModalDialogRoute<T> {
  /// A route for [builder]'s sheet.
  MinimalCentredSheetRoute({
    required super.builder,
    super.barrierColor,
    super.barrierLabel,
    super.settings,
  }) : super(
         motion: const RawMotion.spring(
           dampingRatio: _damping,
           stiffness: _stiffness,
         ),
         barrierDismissible: true,
       );

  // A dialog's spring (MinimalChromeMetrics.routeDamping, dialogStiffness).
  static const double _damping = 1;
  static const double _stiffness = 2500;
}
