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
/// OneSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
///
/// {@category Containers}
class OneSwap<T> extends StatelessWidget {
  /// What [builder] builds for [value].
  const OneSwap({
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

  /// Its style, over [OneThemeData.swapStyle]. Uses only [RawStyle.motion].
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        OneTheme.of(context).swapStyle?.motion ??
        oneChangeMotion,
    transitionBuilder: (context, details, child) => OneRise(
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
