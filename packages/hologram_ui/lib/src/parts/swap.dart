import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'projected.dart';

/// A small piece that changes where it stands: a word, an icon, a line of text.
/// When [value] changes, the old piece parts into its lines of light and the
/// new one comes together between them; the width follows. Changed back half
/// way, it goes back the way it came. Under Reduce Motion the size changes at
/// once and the pieces fade for a moment.
///
/// The old piece takes no taps and no focus and isn't read; a control that held
/// the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// HologramSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class HologramSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const HologramSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// What is shown; another value is a change.
  final T value;

  /// Builds the piece for a value.
  final RawSwapBuilder<T> builder;

  /// Where the pieces stand while the size moves; null: the old one stays where
  /// it stands.
  final AlignmentGeometry? alignment;

  /// This part's style, over [HologramThemeData.swapStyle].
  ///
  /// Reads only `motion`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: style?.motion ?? theme.swapStyle?.motion ?? theme.motion.travel,
      transitionBuilder: (context, details, child) => Projected(
        presence: details.presence,
        comes: !details.isLeaving,
        pitch: theme.effects.raster == 0 ? 0 : theme.effects.pitch,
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}
