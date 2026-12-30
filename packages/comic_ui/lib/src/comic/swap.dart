import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/landing.dart';
import 'theme.dart';

/// Shows something small, such as a word or an icon, and animates the change to
/// another.
///
/// A screen reader isn't told about the change; when it must be, put a
/// `Semantics(liveRegion: true)` around it.
///
/// ```dart
/// ComicSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class ComicSwap<T> extends StatelessWidget {
  /// Shows what [builder] builds for [value].
  const ComicSwap({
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

  /// Its style, over [ComicComponentThemes.swapStyle].
  ///
  /// Uses only `motion`.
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
