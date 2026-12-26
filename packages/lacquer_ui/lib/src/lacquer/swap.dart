import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/opening.dart';
import 'plate.dart';
import 'theme.dart';

/// A small piece that changes where it stands: a word, an icon, a line of text.
/// When [value] changes, the old piece closes to its middle from both sides, as
/// a folding screen does, and the new one opens out of it; the width follows.
/// Changed back half way, it goes back the way it came. Under Reduce Motion the
/// size changes at once and the pieces fade for a moment.
///
/// The old piece takes no taps and no focus and isn't read; a control that held
/// the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// LacquerSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class LacquerSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const LacquerSwap({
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

  /// This part's style, over [LacquerThemeData.swapStyle].
  ///
  /// Reads only `motion`.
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
      // A letter may run a little past its box.
      clipBehavior: Clip.none,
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
