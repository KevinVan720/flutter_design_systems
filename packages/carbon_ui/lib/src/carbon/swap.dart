import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/change.dart';
import 'theme.dart';

/// A small text or icon that fades to the new one when [value] changes, such as
/// "Copy" to "Copied".
///
/// A screen reader isn't told; when it should be, put a `Semantics(liveRegion:
/// true)` around it.
///
/// ```dart
/// CarbonSwap<bool>(value: copied, builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'))
/// ```
///
/// {@category Feedback}
class CarbonSwap<T> extends StatelessWidget {
  /// Shows what [builder] returns for [value].
  const CarbonSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What it shows. The content changes when this does.
  final T value;

  /// Builds the content for a value.
  final RawSwapBuilder<T> builder;

  /// How the old and the new content line up while the size changes; null keeps
  /// the place of the old one.
  final AlignmentGeometry? alignment;

  /// Its style, over [CarbonThemeData.swapStyle].
  ///
  /// Uses only `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        context.carbonTheme.swapStyle?.motion ??
        context.carbonTheme.motion.panel,
    transitionBuilder: (context, details, child) =>
        carbonFadeThrough(details.presence, child),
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
