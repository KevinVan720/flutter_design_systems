import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/glide.dart';
import '../../theme.dart';

/// A small piece that changes where it stands: a word, an icon, a line of
/// text. When [value] changes, the old piece glides off toward
/// the start of the line as the new one glides in from its end and clears,
/// and the width follows.
/// Changed back half way, it goes back the way it came. Under Reduce Motion
/// the new piece stands there at once.
///
/// The old piece takes no taps and no focus and isn't read; a control that
/// held the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// FrostedSwap<bool>(value: copied, builder: (context, copied) => Text(copied ?
/// 'Copied' : 'Copy'))
/// ```
class FrostedSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const FrostedSwap({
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

  /// Where the pieces stand while the size moves; null: where the old one
  /// stood, so in a button with room to spare the word keeps its place.
  final AlignmentGeometry? alignment;

  /// This part's style, over the theme's `components.swap`.
  ///
  /// Reads only `motion`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final motion = context.frostedTheme.motion;
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion:
          style?.motion ??
          context.frostedTheme.components.swap.motion ??
          RawMotion.timed(
            duration: motion.base,
            curve: motion.curve,
            // One movement: the old piece is as far gone as the new is here.
            reverseCurve: motion.curve.flipped,
          ),
      transitionBuilder: (context, details, child) => FrostedGlide(
        presence: details.presence,
        travel: details.isAhead ? FrostedSpacing.s16 : -FrostedSpacing.s16,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<RawSwapBuilder<T>>.has('builder', builder))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
