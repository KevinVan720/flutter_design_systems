import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/written.dart';
import '../../style.dart';
import '../../theme.dart';

/// Changes a small widget, such as an icon or a word, with a short animation.
///
/// A screen reader isn't told of the change: add a `Semantics(liveRegion:
/// true)` where it must be.
///
/// ```dart
/// LedgerSwap<bool>(value: copied, builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'))
/// ```
class LedgerSwap<T> extends StatelessWidget {
  /// Shows what [builder] makes of [value].
  const LedgerSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What is shown; another value starts the animation.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets are while the size changes; null keeps the place of the
  /// old one.
  final AlignmentGeometry? alignment;

  /// Its style, over [LedgerComponentThemes.swap].
  ///
  /// Uses only `motion`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        context.ledgerTheme.components.swap?.motion ??
        context.ledgerTheme.motion.slow,
    transitionBuilder: (context, details, child) => ledgerWritten(
      context,
      details.presence,
      child,
      isLeaving: details.isLeaving,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<RawSwapBuilder<T>>.has('builder', builder))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}
