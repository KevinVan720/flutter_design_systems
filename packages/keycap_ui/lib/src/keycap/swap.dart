import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/stroke.dart';
import 'theme.dart';

/// A small widget that changes in its place, such as an icon or a text. When
/// [value] changes, the new one takes the place of the old one, and the size
/// follows. A screen reader isn't told of the change; if it has to be, put it
/// in a `Semantics(liveRegion: true)`.
///
/// ```dart
/// KeycapSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class KeycapSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const KeycapSwap({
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

  /// The style; it overrides [KeycapThemeData.swapStyle]. Uses only `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final motion =
        style?.motion ?? theme.swapStyle?.motion ?? theme.motion.panel;
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: motion,
      sizeMotion: motion,
      transitionBuilder: (context, details, child) => KeycapStroke(
        presence: details.presence,
        covered: details.isAhead ? null : () => details.covered,
        child: child,
      ),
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}
