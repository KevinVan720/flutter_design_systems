import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/opening.dart';
import 'plate.dart';
import 'theme.dart';

/// Shows something small, such as a word or an icon, and animates the change to
/// another.
///
/// A screen reader isn't told about the change; when it must be, put a
/// `Semantics(liveRegion: true)` around it.
///
/// ```dart
/// LacquerSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class LacquerSwap<T> extends StatelessWidget {
  /// Shows what [builder] builds for [value].
  const LacquerSwap({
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

  /// Its style, over [LacquerThemeData.swapStyle].
  ///
  /// Uses only `motion`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return RawSwap<T>(
      value: value,
      // In capitals where the words round it are, as in a button.
      builder: (context, value) =>
          LacquerCapsScope.piece(context, builder(context, value)),
      alignment: alignment,
      motion: style?.motion ?? theme.swapStyle?.motion ?? theme.motion.panel,
      transitionBuilder: (context, details, child) =>
          LacquerOpening(presence: details.presence, from: .5, child: child),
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
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}
