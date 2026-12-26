import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'stepped.dart';

/// A small piece that changes where it stands: a word, an icon, a line of text.
/// When [value] changes, the new piece unrolls over the old one row by row, as
/// the look's menus do; the width follows. Changed back half way, it goes back
/// the way it came. Under Reduce Motion the size changes at once and the pieces
/// fade for a moment.
///
/// The old piece takes no taps and no focus and isn't read; a control that held
/// the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// PixelSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class PixelSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const PixelSwap({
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

  /// This part's style, over [PixelThemeData.swapStyle].
  ///
  /// Reads only `motion`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: (context, value) => pixelPiece(builder(context, value)),
      alignment: alignment,
      motion:
          style?.motion ?? theme.swapStyle?.motion ?? theme.motion.travel(5),
      transitionBuilder: (context, details, child) => Stepped(
        presence: details.presence,
        way: Stepping.unroll,
        unit: PixelGrid.of(context).unit,
        goes: details.isLeaving,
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
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}
