import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'turned_light.dart';

/// Shows something small, such as a word or an icon, and animates the change to
/// another.
///
/// A screen reader isn't told about the change. When it must be, put a
/// `Semantics(liveRegion: true)` around it.
///
/// ```dart
/// PolariscopeSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class PolariscopeSwap<T> extends StatelessWidget {
  /// Shows what [builder] builds for [value].
  const PolariscopeSwap({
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

  /// Where the content is while its size changes; when null, where the old one
  /// was.
  final AlignmentGeometry? alignment;

  /// Its style, over [PolariscopeThemeData.swapStyle].
  ///
  /// Uses only `motion`.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion:
          style?.motion ??
          theme.swapStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.release,
            curve: Curves.easeInOut,
          ),
      transitionBuilder: (context, details, child) =>
          TurnedLight(presence: details.presence, from: .5, child: child),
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
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
