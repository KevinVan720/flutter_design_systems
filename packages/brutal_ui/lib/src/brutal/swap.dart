import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/bar_wipe.dart';
import 'theme.dart';

/// A small thing that changes in its place, such as a word or an icon.
///
/// When [value] changes, a heavy bar passes over the old one and leaves the new
/// one behind it, and the width changes gradually. With Reduce Motion the size
/// changes at once, and the two fade.
///
/// The change isn't announced to a screen reader; if it should be, put a
/// `Semantics(liveRegion: true)` around it.
///
/// ```dart
/// BrutalSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class BrutalSwap<T> extends StatelessWidget {
  /// Shows what [builder] builds for [value].
  const BrutalSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// The value. A new one starts the change.
  final T value;

  /// Builds what is shown for a value.
  final RawSwapBuilder<T> builder;

  /// The position while the size changes; null keeps that of the old one.
  final AlignmentGeometry? alignment;

  /// Its style, over [BrutalThemeData.swapStyle].
  ///
  /// Uses only `motion`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return RawSwap<T>(
      value: value,
      builder: builder,
      alignment: alignment,
      motion: style?.motion ?? theme.swapStyle?.motion ?? theme.motion.overlay,
      transitionBuilder: (context, details, child) => BrutalBarWipe(
        presence: details.presence,
        isAhead: details.isAhead,
        covered: () => details.covered,
        room: () => details.room,
        alignment: alignment ?? AlignmentDirectional.centerStart,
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}
