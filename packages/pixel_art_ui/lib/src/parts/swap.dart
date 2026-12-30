import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'stepped.dart';

/// Shows something small, such as a word or an icon, and animates the change to
/// another.
///
/// A screen reader isn't told about the change; when it must be, put a
/// `Semantics(liveRegion: true)` around it.
///
/// ```dart
/// PixelSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class PixelSwap<T> extends StatelessWidget {
  /// Shows what [builder] builds for [value].
  const PixelSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// The value. When it changes, the new content takes the place of the old
  /// one.
  final T value;

  /// Builds the content for a value.
  final RawSwapBuilder<T> builder;

  /// Where the content stands while the size changes; null keeps the old one
  /// where it is.
  final AlignmentGeometry? alignment;

  /// Its style, over [PixelThemeData.swapStyle].
  ///
  /// Uses only `motion`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: (context, value) => pixelPiece(builder(context, value)),
      alignment: alignment,
      motion:
          style?.motion ?? theme.swapStyle?.motion ?? theme.motion.travel(5),
      transitionBuilder: (context, details, child) => Stepped(
        presence: details.presence,
        way: Stepping.unroll,
        unit: PixelGrid.of(context).unit,
        goes: details.isLeaving,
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
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}
