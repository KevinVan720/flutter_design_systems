import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/change.dart';
import '../../theme.dart';

/// A small widget, such as a word or an icon, that fades when it changes.
///
/// A screen reader isn't told about the change; use a `Semantics(liveRegion:
/// true)` for that.
///
/// ```dart
/// CivicSwap<bool>(value: copied, builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'))
/// ```
class CivicSwap<T> extends StatelessWidget {
  /// The widget for [value].
  const CivicSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// The value that decides what is shown.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets are while the size changes; when null, where the old one
  /// was.
  final AlignmentGeometry? alignment;

  /// Its style, over [CivicThemeData.swapStyle].
  ///
  /// Uses only `motion`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        context.civicTheme.swapStyle?.motion ??
        context.civicTheme.motion.panel,
    transitionBuilder: (context, details, child) =>
        civicFadeThrough(details.presence, child),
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
