import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'rise.dart';

/// Replaces a small widget with another one when [value] changes, such as a
/// word or an icon, with a short animation.
///
/// A screen reader doesn't read the change by itself: put a
/// `Semantics(liveRegion: true)` around it if it must.
///
/// ```dart
/// HyperSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
///
/// {@category Containers}
class HyperSwap<T> extends StatelessWidget {
  /// What [builder] builds for [value].
  const HyperSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What is shown. A new value starts the animation.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets are while the size changes; null keeps them where the
  /// old one was.
  final AlignmentGeometry? alignment;

  /// Its style, over [HyperThemeData.swapStyle]. Uses only [RawStyle.motion].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        HyperTheme.of(context).swapStyle?.motion ??
        hyperChangeMotion,
    transitionBuilder: (context, details, child) => HyperRise(
      presence: details.presence,
      rise: details.isLeaving ? 0 : 6,
      child: child,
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
