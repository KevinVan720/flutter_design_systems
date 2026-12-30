import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/drawn.dart';
import 'theme.dart';

/// A small widget that changes in its place, such as an icon or a text. When [value] changes, the old one is rubbed
/// out, the new one is drawn in and the size follows. With Reduce Motion it changes at once.
///
/// A screen reader isn't told of the change; if it has to be, put it in a `Semantics(liveRegion: true)`.
///
/// ```dart
/// SketchSwap<bool>(value: copied, builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'))
/// ```
///
/// {@category Motion}
class SketchSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const SketchSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What is shown; another value starts the change.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets are while the size changes; null keeps the old one in its place.
  final AlignmentGeometry? alignment;

  /// The style; it overrides [SketchThemeData.swapStyle]. Uses only `motion`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: style?.motion ?? theme.swapStyle?.motion ?? theme.motion.panel,
      transitionBuilder: (context, details, child) =>
          SketchDrawn.swap(details, child: child),
    );
  }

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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}
