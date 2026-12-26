import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/settle.dart';
import 'theme.dart';

/// A small piece that changes where it stands: a word, an icon, a line of
/// text. When [value] changes, the old piece sinks into the page,
/// then the new one swells up in its place and settles, and the width gives
/// with it.
/// Changed back half way, it goes back the way it came. Under Reduce Motion
/// the new piece stands there at once.
///
/// The old piece takes no taps and no focus and isn't read; a control that
/// held the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// ClaySwap<bool>(value: copied, builder: (context, copied) => Text(copied ?
/// 'Copied' : 'Copy'))
/// ```
class ClaySwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const ClaySwap({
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

  /// This part's style, over [ClayThemeData.swapStyle].
  ///
  /// Reads only `motion`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        ClayTheme.of(context).swapStyle?.motion ??
        ClayTheme.of(context).motion.panel,
    // A raised piece keeps its shadow.
    clipBehavior: Clip.none,
    transitionBuilder: (context, details, child) =>
        // From where it stands: a line as wide as the page keeps its start.
        ClaySettle(
          presence: details.presence,
          alignment: alignment ?? AlignmentDirectional.centerStart,
          child: child,
        ),
  );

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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}
