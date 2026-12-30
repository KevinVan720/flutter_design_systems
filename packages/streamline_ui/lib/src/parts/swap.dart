import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rolled.dart';

/// A small piece of content that changes in its place, as a text or an icon.
/// When [value] changes, the old one rolls out at the top and the new one in
/// from below, while the width follows. With Reduce Motion they fade.
///
/// The old one takes no input and isn't read by a screen reader; when a control
/// in it had the focus, the new one gets it. A screen reader doesn't read the
/// change by itself. Put a `Semantics(liveRegion: true)` round it when it
/// should.
///
/// ```dart
/// StreamlineSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class StreamlineSwap<T> extends StatelessWidget {
  /// Shows what [builder] builds for [value].
  const StreamlineSwap({
    super.key,
    required this.value,
    required this.builder,
    this.alignment,
    this.style,
  });

  /// The value shown. Another value starts the change.
  final T value;

  /// Builds the content for a value.
  final RawSwapBuilder<T> builder;

  /// Where the content stands while the size changes; null keeps the old one
  /// where it is.
  final AlignmentGeometry? alignment;

  /// Its style, over [StreamlineThemeData.swapStyle]. Uses only `motion`.
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    return RawSwap<T>(
      value: value,
      // A legend where the words round it are one, as in a key.
      builder: (context, value) =>
          LegendScope.piece(context, builder(context, value)),
      alignment: alignment,
      motion:
          style?.motion ??
          theme.swapStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.release,
            curve: Curves.easeInOut,
          ),
      transitionBuilder: (context, details, child) => Rolled(
        presence: details.presence,
        way: Rolling.blind,
        from: details.isLeaving ? -1 : 1,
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
