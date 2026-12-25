import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/timed.dart';
import '../../theme.dart';

/// A small piece that changes where it stands: a word, an icon, a line of
/// text. The old piece fades out and the new one fades in
/// where it stands, and the width follows, in `durationNormal`.
/// Changed back half way, it goes back the way it came. Under Reduce Motion
/// the new piece stands there at once.
///
/// The old piece takes no taps and no focus and isn't read; a control that
/// held the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// Fluent2Swap<bool>(value: copied, builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'))
/// ```
class Fluent2Swap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const Fluent2Swap({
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

  /// This part's style, over [Fluent2ComponentThemes.swap].
  ///
  /// Reads only `motion`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        context.fluent2Theme.components.swap.motion ??
        fluent2Timed(
          context.fluent2Theme.motion.normal,
          context.fluent2Theme.motion.easyEase,
        ),
    clipBehavior: Clip.none,
    transitionBuilder: (context, details, child) =>
        fluent2FadeThrough(details.presence, child),
  );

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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
