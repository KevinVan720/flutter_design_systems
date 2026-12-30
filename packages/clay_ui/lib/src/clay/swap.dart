import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/settle.dart';
import 'theme.dart';

/// A small widget that changes in its place, such as an icon or a text. When
/// [value] changes, the old one fades out, the new one fades in and the size
/// follows.
///
/// A screen reader isn't told of the change; if it has to be, put it in a
/// `Semantics(liveRegion: true)`.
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

  /// What is shown; another value starts the change.
  final T value;

  /// Builds the widget for a value.
  final RawSwapBuilder<T> builder;

  /// Where the widgets are while the size changes; null keeps the old one in
  /// its place.
  final AlignmentGeometry? alignment;

  /// The style; it overrides [ClayThemeData.swapStyle]. Uses only `motion`.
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
