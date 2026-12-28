import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'rise.dart';

/// A small piece that changes where it stands: a word, an icon, a line of
/// text. When [value] changes, the old piece fades out as the new one fades in, and the
/// width follows. Changed back half way, it goes
/// back the way it came. Under Reduce Motion the new piece stands there at
/// once.
///
/// The old piece takes no taps and no focus and isn't read; a control that
/// held the focus hands it to the new one. The change isn't announced: put a
/// `Semantics(liveRegion: true)` round one a reader must hear at once.
///
/// ```dart
/// WeSwap<bool>(
///   value: copied,
///   builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
/// )
/// ```
///
/// {@category Containers}
class WeSwap<T> extends StatelessWidget {
  /// Shows [builder]'s piece for [value].
  const WeSwap({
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
  /// stood, in a button with room to spare as in one that hugs it.
  final AlignmentGeometry? alignment;

  /// How it moves, over [WeThemeData.swapStyle]: only [RawStyle.motion].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => RawSwap<T>(
    value: value,
    builder: builder,
    alignment: alignment,
    motion:
        style?.motion ??
        WeTheme.of(context).swapStyle?.motion ??
        weChangeMotion,
    transitionBuilder: (context, details, child) =>
        WeRise(presence: details.presence, rise: 0, child: child),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
