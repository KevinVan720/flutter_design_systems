import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/flap.dart';
import 'theme.dart';

/// A small widget that changes with [value], as a label or an icon: the new one
/// slides in as the old one slides out, and the width follows. With Reduce
/// Motion they only fade.
///
/// A screen reader doesn't announce the change; put it in
/// `Semantics(liveRegion: true)` when it should.
///
/// ```dart
/// ApplianceSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class ApplianceSwap<T> extends StatelessWidget {
  /// The widget of [builder] for [value].
  const ApplianceSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// The value; another one starts the change.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets stand while the size changes; null keeps the place of
  /// the old one.
  final AlignmentGeometry? alignment;

  /// Its style, over [ApplianceThemeData.swapStyle].
  ///
  /// Uses only `motion`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final motion =
        style?.motion ?? theme.swapStyle?.motion ?? theme.motion.slide;
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: motion,
      sizeMotion: motion,
      transitionBuilder: (context, details, child) => ApplianceShown(
        presence: details.presence,
        covered: details.isAhead ? null : () => details.covered,
        from: details.isAhead ? 5 : -5,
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}
