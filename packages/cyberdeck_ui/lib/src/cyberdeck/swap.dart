import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'scan.dart';
import 'theme.dart';

/// A word, an icon or a line of text that changes to another one with an
/// animation, such as "Copy" to "Copied".
///
/// The change isn't read by a screen reader: put a `Semantics(liveRegion:
/// true)` around it if it must be.
///
/// ```dart
/// CyberdeckSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class CyberdeckSwap<T> extends StatelessWidget {
  /// What [builder] makes for [value].
  const CyberdeckSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// The value; it moves when this changes.
  final T value;

  /// Builds what is shown for a value.
  final RawSwapBuilder<T> builder;

  /// Where the old and the new one are while the size changes; null keeps the
  /// place of the old one.
  final AlignmentGeometry? alignment;

  /// Its style, over [CyberdeckThemeData.swapStyle]. Uses only `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final motion =
        style?.motion ?? theme.swapStyle?.motion ?? theme.motion.strip;
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: motion,
      sizeMotion: motion,
      transitionBuilder: (context, details, child) => CyberdeckScan(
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}
