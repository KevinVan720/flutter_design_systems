import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/landing.dart';
import 'theme.dart';

/// A small piece that changes where it stands: a word, an icon, a line of text.
/// When [value] changes, the page cuts to the new piece, which lands as if
/// stamped on the paper; what stands beside it takes its new place in the same
/// cut. Changed back half way, it goes back the way it came. Under Reduce
/// Motion the size changes at once and the pieces fade for a moment.
///
/// The old piece takes no taps and no focus and isn't read; a control that held
/// the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// ComicSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class ComicSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const ComicSwap({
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

  /// This part's style, over [ComicComponentThemes.swapStyle].
  ///
  /// Reads only `motion`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion:
          style?.motion ??
          t.components.swapStyle.motion ??
          RawMotion.timed(duration: t.motion.state, curve: Curves.linear),
      // A cut: the room is the new piece's at once.
      sizeMotion: RawMotion.none,
      transitionBuilder: (context, details, child) => ComicLanding(
        presence: details.presence,
        cutAway: details.isLeaving,
        curve: t.motion.enter,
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}
