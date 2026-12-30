import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/timed.dart';
import '../../theme.dart';

/// Fades from an old text or icon to a new one when [value] changes.
///
/// A screen reader isn't told about the change; put it in a
/// `Semantics(liveRegion: true)` when it should be.
///
/// ```dart
/// Fluent2Swap<bool>(value: copied, builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'))
/// ```
class Fluent2Swap<T> extends StatelessWidget {
  /// Shows what [builder] returns for [value].
  const Fluent2Swap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// The current value; a new one starts the change.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets are while the size changes; when null, where the old one
  /// was.
  final AlignmentGeometry? alignment;

  /// Its style, over [Fluent2ComponentThemes.swap].
  ///
  /// Uses only `motion`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        context.fluent2Theme.components.swap.motion ??
        fluent2Timed(
          context.fluent2Theme.motion.normal,
          context.fluent2Theme.motion.easyEase,
        ),
    transitionBuilder: (context, details, child) =>
        fluent2FadeThrough(details.presence, child),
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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
