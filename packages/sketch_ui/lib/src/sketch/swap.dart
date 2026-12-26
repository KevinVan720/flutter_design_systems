import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/drawn.dart';
import 'theme.dart';

/// A small piece that changes where it stands: a word, an icon, a line of text. When [value] changes, the old piece is
/// rubbed out from where reading starts and the new one written over its place behind the same edge; the width follows.
/// Changed back half way, it goes back the way it came. Under Reduce Motion the new piece stands there at once.
///
/// The old piece takes no taps and no focus and isn't read; a control that held the focus hands it to the new one. The
/// change isn't announced: put a `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// SketchSwap<bool>(value: copied, builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'))
/// ```
///
/// {@category Motion}
class SketchSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const SketchSwap({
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

  /// Where the pieces stand while the size moves; null: the old one stays where it stands.
  final AlignmentGeometry? alignment;

  /// This part's style, over [SketchThemeData.swapStyle].
  ///
  /// Reads only `motion`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: style?.motion ?? theme.swapStyle?.motion ?? theme.motion.panel,
      // A drawn line runs a little past its box.
      clipBehavior: Clip.none,
      transitionBuilder: (context, details, child) =>
          SketchDrawn.swap(details, child: child),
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}
