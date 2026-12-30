import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/glide.dart';
import '../../theme.dart';

/// A small widget that is replaced when its [value] changes, as the label of a
/// button from "Copy" to "Copied". The old one fades out while the new one
/// fades in, and the width follows. Under Reduce Motion it changes at once.
///
/// The old one can't be pressed, and the focus goes to the new one. A screen
/// reader isn't told of the change; for that put `Semantics(liveRegion: true)`
/// round it.
///
/// ```dart
/// FrostedSwap<bool>(value: copied, builder: (context, copied) => Text(copied ?
/// 'Copied' : 'Copy'))
/// ```
class FrostedSwap<T> extends StatelessWidget {
  /// Shows what [builder] makes of [value].
  const FrostedSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// The value. Another one is a change.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets are while the width changes; null keeps them where the
  /// old one was.
  final AlignmentGeometry? alignment;

  /// Its style, over [FrostedComponentThemes.swap].
  ///
  /// Uses only `motion`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final motion = context.frostedTheme.motion;
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion:
          style?.motion ??
          context.frostedTheme.components.swap.motion ??
          RawMotion.timed(
            duration: motion.base,
            curve: motion.curve,
            // One movement: the old piece is as far gone as the new is here.
            reverseCurve: motion.curve.flipped,
          ),
      transitionBuilder: (context, details, child) => FrostedGlide(
        presence: details.presence,
        travel: details.isAhead ? FrostedSpacing.s16 : -FrostedSpacing.s16,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<RawSwapBuilder<T>>.has('builder', builder))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
