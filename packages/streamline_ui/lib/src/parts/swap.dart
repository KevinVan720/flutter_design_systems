import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rolled.dart';

/// A small piece that changes where it stands: a word, an icon, a line of text.
/// When [value] changes, it rolls up like the blind of a destination sign: the
/// old piece out at the top, the new one in from below; the width follows.
/// Changed back half way, it goes back the way it came. Under Reduce Motion the
/// size changes at once and the pieces fade for a moment.
///
/// The old piece takes no taps and no focus and isn't read; a control that held
/// the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// StreamlineSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
class StreamlineSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const StreamlineSwap({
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

  /// This part's style, over [StreamlineThemeData.swapStyle].
  ///
  /// Reads only `motion`.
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
