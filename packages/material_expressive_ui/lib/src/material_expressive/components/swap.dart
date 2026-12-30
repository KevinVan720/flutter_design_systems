import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../motion.dart';
import '../parts/change.dart';
import '../theme.dart';

/// Shows something small, such as a word or an icon, and animates the change to
/// another.
///
/// A screen reader isn't told about the change; when it must be, put a
/// `Semantics(liveRegion: true)` around it.
///
/// ```dart
/// ExpressiveSwap<bool>(value: copied, builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'))
/// ```
class ExpressiveSwap<T> extends StatelessWidget {
  /// Shows what [builder] builds for [value].
  const ExpressiveSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// The value. When it changes, the new content takes the place of the old
  /// one.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the content is while its size changes; when null, where the old one
  /// was.
  final AlignmentGeometry? alignment;

  /// Its style, over [ExpressiveThemeData.swapTheme].
  ///
  /// Uses only `motion`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        context.expressiveTheme.swapTheme.motion ??
        expressiveMotionOf(context, ExpressiveMotionKey.fastSpatial),
    transitionBuilder: (context, details, child) =>
        expressiveFadeThrough(details.presence, child),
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
