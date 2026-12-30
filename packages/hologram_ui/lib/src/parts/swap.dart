import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'projected.dart';

/// Something small that changes in place, such as a word or an icon: when
/// [value] changes, the old one goes and the new one comes, and the width
/// follows.
///
/// With Reduce Motion they only fade. The old one can't be tapped or read any
/// more, and hands the focus to the new one. A screen reader doesn't say the
/// change; use a `Semantics(liveRegion: true)` for that.
///
/// ```dart
/// HologramSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class HologramSwap<T> extends StatelessWidget {
  /// Shows what [builder] builds for [value].
  const HologramSwap({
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

  /// Where the widgets are while the size changes; null leaves the old one
  /// where it is.
  final AlignmentGeometry? alignment;

  /// Its style, over [HologramThemeData.swapStyle].
  ///
  /// Uses only `motion`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: style?.motion ?? theme.swapStyle?.motion ?? theme.motion.travel,
      transitionBuilder: (context, details, child) => Projected(
        presence: details.presence,
        comes: !details.isLeaving,
        pitch: theme.effects.raster == 0 ? 0 : theme.effects.pitch,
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}
