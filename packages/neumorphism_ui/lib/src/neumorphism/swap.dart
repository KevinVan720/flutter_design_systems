import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'helpers/coming.dart';
import 'theme.dart';

/// A small piece that changes where it stands: a word, an icon, a line of text.
/// When [value] changes, the surface stays and what is printed on it changes:
/// the old piece fades, then the new one comes, without a slide; the width
/// follows. Changed back half way, it goes back the way it came. Under Reduce
/// Motion the size changes at once and the pieces fade for a moment.
///
/// The old piece takes no taps and no focus and isn't read; a control that held
/// the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// NeumorphicSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class NeumorphicSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const NeumorphicSwap({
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

  /// This part's style, over [NeumorphicThemeData.swapStyle].
  ///
  /// Reads only `motion`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion:
          style?.motion ??
          theme.swapStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.travel,
            curve: theme.motion.standard,
          ),
      clipBehavior: Clip.none,
      transitionBuilder: (context, details, child) =>
          NeumorphicComing(presence: details.presence, from: .5, child: child),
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
