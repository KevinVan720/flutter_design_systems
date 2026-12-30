import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/relight.dart';
import 'theme.dart';

/// A small widget that changes in its place, as an icon or a text. When [value]
/// changes, the old one fades out and the new one fades in, and the size moves
/// along. With Reduce Motion the size changes at once.
///
/// Only the new one can be pressed and read. A screen reader doesn't read the
/// change by itself; for that, put a `Semantics(liveRegion: true)` round it.
///
/// ```dart
/// StudioSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class StudioSwap<T> extends StatelessWidget {
  /// Shows what [builder] makes for [value].
  const StudioSwap({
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

  /// Where the widgets stand while the size moves; null keeps them where the
  /// old one was.
  final AlignmentGeometry? alignment;

  /// Its style, over [StudioComponentThemes.swap].
  ///
  /// Uses only `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final motion =
        style?.motion ?? theme.components.swap?.motion ?? theme.motion.lamp;
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: motion,
      sizeMotion: motion,
      transitionBuilder: (context, details, child) => StudioRelit(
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}
