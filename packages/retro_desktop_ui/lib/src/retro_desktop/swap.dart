import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/steps.dart';
import 'theme.dart';

/// A small widget that changes into another when [value] changes, such as a
/// label that becomes "Copied".
///
/// The old one can't be pressed while it goes. A screen reader isn't told: put
/// a live region around it if it must be read.
///
/// ```dart
/// RetroDesktopSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class RetroDesktopSwap<T> extends StatelessWidget {
  /// Shows what [builder] builds for [value].
  const RetroDesktopSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What decides which one is shown.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets are while the size changes; null keeps them where the
  /// old one was.
  final AlignmentGeometry? alignment;

  /// Its style, over [RetroDesktopThemeData.swapTheme]. Uses only `motion`.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final motion =
        style?.motion ?? t.swapTheme.motion ?? retroDesktopPace(t.motion.state);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: motion,
      sizeMotion: motion,
      sizeStep: const Size(retroDesktopBlock, 0),
      transitionBuilder: (context, details, child) => RetroDesktopDissolve(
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
