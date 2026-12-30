import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'helpers/coming.dart';
import 'theme.dart';

/// A small widget that changes in its place, such as an icon or a text. When
/// [value] changes, the old one fades out, the new one fades in and the size
/// follows.
///
/// A screen reader isn't told of the change; if it has to be, put it in a
/// `Semantics(liveRegion: true)`.
///
/// ```dart
/// NeumorphicSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class NeumorphicSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const NeumorphicSwap({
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

  /// Where the widgets are while the size changes; null keeps the old one in
  /// its place.
  final AlignmentGeometry? alignment;

  /// The style; it overrides [NeumorphicThemeData.swapStyle]. Uses only
  /// `motion`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion:
          style?.motion ??
          theme.swapStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.travel,
            curve: theme.motion.standard,
          ),
      transitionBuilder: (context, details, child) =>
          NeumorphicComing(presence: details.presence, from: .5, child: child),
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
