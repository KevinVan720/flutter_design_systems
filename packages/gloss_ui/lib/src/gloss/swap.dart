import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/settle.dart';
import 'theme.dart';

/// Shows [builder]'s widget for [value], and moves from one to the next when it
/// changes: a word, an icon or a line of text. With Reduce Motion on, it only
/// fades.
///
/// The change isn't announced; put it in a `Semantics(liveRegion: true)` where
/// it should be.
///
/// ```dart
/// GlossSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class GlossSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const GlossSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What is shown; changing it plays the transition.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where both stand while the size changes; where the old one stood when
  /// null.
  final AlignmentGeometry? alignment;

  /// Its style, over [GlossThemeData.swapStyle].
  ///
  /// Uses only `motion`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final motion =
        style?.motion ?? theme.swapStyle?.motion ?? theme.motion.snap;
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: motion,
      sizeMotion: motion,
      transitionBuilder: (context, details, child) => GlossRising(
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
